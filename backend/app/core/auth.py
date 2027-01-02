"""Verify Supabase user access tokens at the API boundary."""

from functools import lru_cache
from typing import Annotated
from urllib.parse import urlsplit
from uuid import UUID

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
import jwt
from jwt.exceptions import PyJWKClientConnectionError

from app.core.config import settings
from app.schemas.account import AccountResponse

_bearer = HTTPBearer(auto_error=False)
_algorithms = frozenset({"ES256", "RS256"})


def _unauthorized() -> HTTPException:
    return HTTPException(
        status_code=401,
        detail="Valid authentication required.",
        headers={"WWW-Authenticate": "Bearer"},
    )


@lru_cache(maxsize=4)
def _keys(issuer: str) -> jwt.PyJWKClient:
    return jwt.PyJWKClient(f"{issuer}/.well-known/jwks.json", timeout=4)


def _issuer() -> str:
    origin = settings.supabase_url.rstrip("/")
    parts = urlsplit(origin)
    if (
        parts.scheme != "https"
        or not parts.hostname
        or parts.username
        or parts.password
        or parts.path
        or parts.query
        or parts.fragment
    ):
        raise HTTPException(status_code=503, detail="Authentication unavailable.")
    return f"{origin}/auth/v1"


def require_account(
    authorization: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> AccountResponse:
    if authorization is None:
        raise _unauthorized()
    token = authorization.credentials
    if len(token) > 8192:
        raise _unauthorized()

    issuer = _issuer()
    try:
        header = jwt.get_unverified_header(token)
        algorithm = header.get("alg")
        if algorithm not in _algorithms or not isinstance(header.get("kid"), str):
            raise _unauthorized()
        key = _keys(issuer).get_signing_key_from_jwt(token)
        if key.algorithm_name != algorithm:
            raise _unauthorized()
        claims = jwt.decode(
            token,
            key.key,
            algorithms=[key.algorithm_name],
            issuer=issuer,
            audience="authenticated",
            options={"require": ["sub", "exp", "iss", "aud"]},
        )
        if claims.get("role") != "authenticated":
            raise _unauthorized()
        subject = UUID(claims["sub"])
    except PyJWKClientConnectionError:
        raise HTTPException(
            status_code=503, detail="Authentication unavailable."
        ) from None
    except (jwt.PyJWTError, TypeError, ValueError):
        raise _unauthorized() from None
    return AccountResponse(id=subject)
