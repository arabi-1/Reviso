from datetime import datetime, timedelta, timezone
from uuid import uuid4

from cryptography.hazmat.primitives.asymmetric import ec
from fastapi.testclient import TestClient
import jwt
import pytest

from app.core import auth
from app.main import app

ISSUER = "https://test-project.supabase.co/auth/v1"
USER = str(uuid4())


@pytest.fixture
def signing_key(monkeypatch):
    private_key = ec.generate_private_key(ec.SECP256R1())
    public_jwk = jwt.algorithms.ECAlgorithm.to_jwk(
        private_key.public_key(), as_dict=True
    )
    public_jwk.update(kid="test-key", alg="ES256", use="sig")

    class LocalKeys(jwt.PyJWKClient):
        def fetch_data(self):
            return {"keys": [public_jwk]}

    client = LocalKeys(f"{ISSUER}/.well-known/jwks.json")
    monkeypatch.setattr(auth.settings, "supabase_url", ISSUER.removesuffix("/auth/v1"))
    monkeypatch.setattr(auth, "_keys", lambda issuer: client)
    return private_key


@pytest.fixture
def api():
    with TestClient(app) as client:
        yield client


def token(key, *, kid="test-key", **changes):
    claims = {
        "sub": USER,
        "aud": "authenticated",
        "iss": ISSUER,
        "role": "authenticated",
        "exp": datetime.now(timezone.utc) + timedelta(minutes=5),
        **changes,
    }
    return jwt.encode(claims, key, algorithm="ES256", headers={"kid": kid})


def bearer(value):
    return {"Authorization": f"Bearer {value}"}


def test_me_returns_verified_user(api, signing_key):
    response = api.get("/api/v1/me", headers=bearer(token(signing_key)))
    assert response.status_code == 200
    assert response.json() == {"id": USER}


@pytest.mark.parametrize(
    "changes",
    [
        {"iss": "https://different-project.supabase.co/auth/v1"},
        {"aud": "anon"},
        {"role": "anon"},
        {"sub": "malformed"},
        {"exp": datetime.now(timezone.utc) - timedelta(minutes=5)},
        {"kid": "missing-key"},
    ],
)
def test_me_rejects_wrong_claims_or_unknown_key(api, signing_key, changes):
    response = api.get("/api/v1/me", headers=bearer(token(signing_key, **changes)))
    assert response.status_code == 401
    assert response.headers["WWW-Authenticate"] == "Bearer"


def test_rejects_bad_signature(api, signing_key):
    other_key = ec.generate_private_key(ec.SECP256R1())
    response = api.get("/api/v1/me", headers=bearer(token(other_key)))
    assert response.status_code == 401


@pytest.mark.parametrize("headers", [{}, bearer("malformed"), {"Authorization": "Basic dGVzdA=="}])
def test_rejects_missing_or_malformed_credentials(api, signing_key, headers):
    assert api.get("/api/v1/me", headers=headers).status_code == 401


def test_key_service_failure_fails_closed(api, signing_key, monkeypatch):
    def unavailable(*_):
        raise jwt.exceptions.PyJWKClientConnectionError("unavailable")

    monkeypatch.setattr(auth, "_keys", unavailable)
    response = api.get("/api/v1/me", headers=bearer(token(signing_key)))
    assert response.status_code == 503
    assert response.json() == {"detail": "Authentication unavailable."}
