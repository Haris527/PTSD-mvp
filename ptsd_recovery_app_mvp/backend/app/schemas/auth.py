from pydantic import BaseModel, EmailStr, Field

from app.models.role import UserRole


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=6)
    role: UserRole


class RegisterResponse(BaseModel):
    id: int
    email: EmailStr
    role: UserRole

class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class LoginResponse(BaseModel):
    access_token: str
    token_type: str
    role: UserRole