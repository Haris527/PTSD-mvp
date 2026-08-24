from datetime import datetime
from typing import Optional

from pydantic import BaseModel, EmailStr


class TherapistListItem(BaseModel):
    id: int
    first_name: str
    last_name: str
    specialty: Optional[str] = None
    bio: Optional[str] = None
    connection_status: Optional[str] = None


class TherapistConnectionRequest(BaseModel):
    therapist_id: int


class TherapistConnectionResponse(BaseModel):
    id: int
    therapist_id: int
    therapist_first_name: str
    therapist_last_name: str
    status: str
    created_at: datetime


class TherapistRequestItem(BaseModel):
    id: int
    patient_first_name: str
    patient_last_name: str
    status: str
    created_at: datetime


class RespondToRequestRequest(BaseModel):
    accept: bool


class GenerateInviteRequest(BaseModel):
    email: EmailStr


class GenerateInviteResponse(BaseModel):
    code: str
    expires_at: datetime
    email_sent: bool


class AttendantConnectionItem(BaseModel):
    id: int
    attendant_first_name: str
    attendant_last_name: str
    created_at: datetime


class JoinAsAttendantRequest(BaseModel):
    code: str
    first_name: str
    last_name: str
    email: EmailStr
    password: str


class RedeemInviteRequest(BaseModel):
    code: str


class MessageResponse(BaseModel):
    message: str

class ConnectedPatientItem(BaseModel):
    id: int
    first_name: str
    last_name: str
    connected_since: datetime