from datetime import datetime, timedelta, timezone
from app.models.patient import Patient
from app.models.role import UserRole

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.config import RESET_CODE_EXPIRE_MINUTES
from app.core.database import SessionLocal
from app.core.security import (
    create_access_token,
    generate_reset_code,
    hash_password,
    hash_reset_code,
    verify_password,
    verify_reset_code,
)
from app.models.user import User
from app.schemas.auth import (
    ForgotPasswordRequest,
    ForgotPasswordResponse,
    LoginRequest,
    LoginResponse,
    RegisterRequest,
    RegisterResponse,
    ResetPasswordRequest,
    ResetPasswordResponse,
)
from app.services.email_service import send_reset_code_email

router = APIRouter(
    prefix="/auth",
    tags=["Authentication"],
)


def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


@router.post(
    "/register",
    response_model=RegisterResponse,
)
def register(
    request: RegisterRequest,
    db: Session = Depends(get_db),
):
    existing_user = (
        db.query(User)
        .filter(User.email == request.email)
        .first()
    )

    if existing_user:
        raise HTTPException(
            status_code=400,
            detail="Email already registered",
        )

    user = User(
        first_name=request.first_name,
        last_name=request.last_name,
        email=request.email,
        password_hash=hash_password(request.password),
        role=request.role,
    )

    db.add(user)
    db.commit()
    db.refresh(user)

    if user.role == UserRole.PATIENT:
        patient = Patient(user_id=user.id)
        db.add(patient)
        db.commit()

    return user


@router.post(
    "/login",
    response_model=LoginResponse,
)
def login(
    request: LoginRequest,
    db: Session = Depends(get_db),
):
    user = (
        db.query(User)
        .filter(User.email == request.email)
        .first()
    )

    if not user:
        raise HTTPException(
            status_code=401,
            detail="Invalid email or password",
        )

    if not verify_password(
        request.password,
        user.password_hash,
    ):
        raise HTTPException(
            status_code=401,
            detail="Invalid email or password",
        )

    if not user.is_active:
        raise HTTPException(
            status_code=403,
            detail="User account is inactive",
        )

    access_token = create_access_token(
        user_id=user.id,
        role=user.role.value,
    )

    return LoginResponse(
        access_token=access_token,
        token_type="bearer",
        role=user.role,
        first_name=user.first_name,
        last_name=user.last_name,
    )


@router.post(
    "/forgot-password",
    response_model=ForgotPasswordResponse,
)
def forgot_password(
    request: ForgotPasswordRequest,
    db: Session = Depends(get_db),
):
    generic_message = (
        "If this email is registered, a reset code has been sent."
    )

    user = (
        db.query(User)
        .filter(User.email == request.email)
        .first()
    )

    if user:
        code = generate_reset_code()

        user.reset_code_hash = hash_reset_code(code)
        user.reset_code_expires_at = datetime.now(
            timezone.utc
        ) + timedelta(minutes=RESET_CODE_EXPIRE_MINUTES)

        db.commit()

        send_reset_code_email(
            to_email=user.email,
            code=code,
        )

    return ForgotPasswordResponse(message=generic_message)


@router.post(
    "/reset-password",
    response_model=ResetPasswordResponse,
)
def reset_password(
    request: ResetPasswordRequest,
    db: Session = Depends(get_db),
):
    invalid_message = "Invalid or expired reset code"

    user = (
        db.query(User)
        .filter(User.email == request.email)
        .first()
    )

    if (
        not user
        or not user.reset_code_hash
        or not user.reset_code_expires_at
    ):
        raise HTTPException(
            status_code=400,
            detail=invalid_message,
        )

    if datetime.now(timezone.utc) > user.reset_code_expires_at:
        raise HTTPException(
            status_code=400,
            detail=invalid_message,
        )

    if not verify_reset_code(
        request.code,
        user.reset_code_hash,
    ):
        raise HTTPException(
            status_code=400,
            detail=invalid_message,
        )

    user.password_hash = hash_password(request.new_password)
    user.reset_code_hash = None
    user.reset_code_expires_at = None

    db.commit()

    return ResetPasswordResponse(
        message="Password has been reset successfully.",
    )