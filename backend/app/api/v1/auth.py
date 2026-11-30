from fastapi import APIRouter, Request
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError

from agrioptima_ml.i18n import tr

from ...core.errors import Conflict, Unauthorized
from ...core.security import create_token, hash_password, verify_password
from ...models import User
from ...schemas.users import LoginRequest, RegisterRequest, TokenResponse, UserOut
from ..deps import CurrentUser, Db

router = APIRouter(prefix="/auth", tags=["auth"])
# A real hash to compare against, so unknown usernames take as long as wrong passwords.
_DUMMY_HASH = hash_password("not-a-real-password")


def _token(request: Request, user: User) -> TokenResponse:
    minutes = request.app.state.settings.jwt_expire_minutes
    return TokenResponse(access_token=create_token(user.id, request.app.state.jwt_secret, minutes),
                         expires_in_minutes=minutes, user=UserOut.model_validate(user))


@router.post("/register", response_model=TokenResponse, status_code=201, summary="Create an account")
def register(body: RegisterRequest, request: Request, db: Db):
    username = body.username.lower()
    if db.scalar(select(User.id).where(User.username == username)) is not None:
        raise Conflict(tr("auth.username_taken"))
    user = User(username=username, password_hash=hash_password(body.password),
                display_name=body.display_name or body.username)
    db.add(user)
    try:
        db.commit()
    except IntegrityError as exc:  # two sign-ups at the same moment
        db.rollback()
        raise Conflict(tr("auth.username_taken")) from exc
    return _token(request, user)


@router.post("/login", response_model=TokenResponse, summary="Get a JWT")
def login(body: LoginRequest, request: Request, db: Db):
    user = db.scalar(select(User).where(User.username == body.username.lower()))
    ok = verify_password(body.password, user.password_hash if user else _DUMMY_HASH)
    if user is None or not ok:
        raise Unauthorized(tr("auth.bad_credentials"))
    return _token(request, user)


@router.get("/me", response_model=UserOut, summary="The logged-in user")
def me(user: CurrentUser):
    return user
