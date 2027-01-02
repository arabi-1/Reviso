from typing import Annotated

from fastapi import APIRouter, Depends

from app.core.auth import require_account
from app.schemas.account import AccountResponse

router = APIRouter(tags=["account"])


@router.get("/me", response_model=AccountResponse)
def me(account: Annotated[AccountResponse, Depends(require_account)]) -> AccountResponse:
    return account
