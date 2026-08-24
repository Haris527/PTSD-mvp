import secrets
from datetime import datetime, timedelta, timezone
from app.services.email_service import send_attendant_invite_email

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.core.security import hash_password
from app.models.attendant import Attendant
from app.models.attendant_invite import AttendantInvite
from app.models.connection_status import ConnectionStatus
from app.models.patient import Patient
from app.models.patient_attendant import PatientAttendant
from app.models.patient_therapist import PatientTherapist
from app.models.role import UserRole
from app.models.therapist import Therapist
from app.models.user import User
from app.schemas.connections import (
    AttendantConnectionItem,
    ConnectedPatientItem,
    GenerateInviteRequest,
    GenerateInviteResponse,
    JoinAsAttendantRequest,
    MessageResponse,
    RedeemInviteRequest,
    RespondToRequestRequest,
    TherapistConnectionRequest,
    TherapistConnectionResponse,
    TherapistListItem,
    TherapistRequestItem,
)

router = APIRouter(
    prefix="/connections",
    tags=["Consent Management"],
)


def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


def _get_patient(db: Session, user_id: int) -> Patient:
    patient = db.query(Patient).filter(Patient.user_id == user_id).first()

    if not patient:
        raise HTTPException(
            status_code=404,
            detail="Patient profile not found for this account.",
        )

    return patient


def _get_therapist(db: Session, user_id: int) -> Therapist:
    therapist = db.query(Therapist).filter(Therapist.user_id == user_id).first()

    if not therapist:
        raise HTTPException(
            status_code=404,
            detail="Therapist profile not found for this account.",
        )

    return therapist


def _get_attendant(db: Session, user_id: int) -> Attendant:
    attendant = db.query(Attendant).filter(Attendant.user_id == user_id).first()

    if not attendant:
        raise HTTPException(
            status_code=404,
            detail="Attendant profile not found for this account.",
        )

    return attendant


# ---------- Therapist browsing & requests (patient side) ----------


@router.get(
    "/therapists",
    response_model=list[TherapistListItem],
)
def list_therapists(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    therapists = db.query(Therapist).all()

    existing = (
        db.query(PatientTherapist)
        .filter(PatientTherapist.patient_id == patient.id)
        .all()
    )
    status_by_therapist = {
        connection.therapist_id: connection.status.value
        for connection in existing
    }

    results = []

    for therapist in therapists:
        user = db.query(User).filter(User.id == therapist.user_id).first()

        results.append(
            TherapistListItem(
                id=therapist.id,
                first_name=user.first_name,
                last_name=user.last_name,
                specialty=therapist.specialty,
                bio=therapist.bio,
                connection_status=status_by_therapist.get(therapist.id),
            )
        )

    return results


@router.post(
    "/therapists/request",
    response_model=MessageResponse,
)
def request_therapist_connection(
    request: TherapistConnectionRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    therapist = (
        db.query(Therapist)
        .filter(Therapist.id == request.therapist_id)
        .first()
    )

    if not therapist:
        raise HTTPException(
            status_code=404,
            detail="Therapist not found.",
        )

    existing = (
        db.query(PatientTherapist)
        .filter(
            PatientTherapist.patient_id == patient.id,
            PatientTherapist.therapist_id == therapist.id,
        )
        .first()
    )

    if existing:
        raise HTTPException(
            status_code=400,
            detail="A connection request already exists with this therapist.",
        )

    connection = PatientTherapist(
        patient_id=patient.id,
        therapist_id=therapist.id,
        status=ConnectionStatus.PENDING,
    )

    db.add(connection)
    db.commit()

    return MessageResponse(message="Connection request sent.")


@router.get(
    "/therapists/my",
    response_model=list[TherapistConnectionResponse],
)
def my_therapist_connections(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    connections = (
        db.query(PatientTherapist)
        .filter(PatientTherapist.patient_id == patient.id)
        .all()
    )

    results = []

    for connection in connections:
        therapist = (
            db.query(Therapist)
            .filter(Therapist.id == connection.therapist_id)
            .first()
        )
        user = db.query(User).filter(User.id == therapist.user_id).first()

        results.append(
            TherapistConnectionResponse(
                id=connection.id,
                therapist_id=therapist.id,
                therapist_first_name=user.first_name,
                therapist_last_name=user.last_name,
                status=connection.status.value,
                created_at=connection.created_at,
            )
        )

    return results


@router.delete(
    "/therapists/{connection_id}",
    response_model=MessageResponse,
)
def remove_therapist_connection(
    connection_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    connection = (
        db.query(PatientTherapist)
        .filter(
            PatientTherapist.id == connection_id,
            PatientTherapist.patient_id == patient.id,
        )
        .first()
    )

    if not connection:
        raise HTTPException(
            status_code=404,
            detail="Connection not found.",
        )

    db.delete(connection)
    db.commit()

    return MessageResponse(message="Connection removed.")


# ---------- Therapist side: view & respond to requests ----------


@router.get(
    "/therapists/requests",
    response_model=list[TherapistRequestItem],
)
def list_therapist_requests(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])

    connections = (
        db.query(PatientTherapist)
        .filter(PatientTherapist.therapist_id == therapist.id)
        .all()
    )

    results = []

    for connection in connections:
        patient = (
            db.query(Patient)
            .filter(Patient.id == connection.patient_id)
            .first()
        )
        user = db.query(User).filter(User.id == patient.user_id).first()

        results.append(
            TherapistRequestItem(
                id=connection.id,
                patient_first_name=user.first_name,
                patient_last_name=user.last_name,
                status=connection.status.value,
                created_at=connection.created_at,
            )
        )

    return results


@router.post(
    "/therapists/requests/{connection_id}/respond",
    response_model=MessageResponse,
)
def respond_to_request(
    connection_id: int,
    request: RespondToRequestRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])

    connection = (
        db.query(PatientTherapist)
        .filter(
            PatientTherapist.id == connection_id,
            PatientTherapist.therapist_id == therapist.id,
        )
        .first()
    )

    if not connection:
        raise HTTPException(
            status_code=404,
            detail="Request not found.",
        )

    connection.status = (
        ConnectionStatus.ACCEPTED if request.accept else ConnectionStatus.REJECTED
    )
    db.commit()

    return MessageResponse(
        message="Request accepted." if request.accept else "Request declined."
    )


# ---------- Attendant invite (patient side) ----------


@router.post(
    "/attendants/invite",
    response_model=GenerateInviteResponse,
)
def generate_attendant_invite(
    request: GenerateInviteRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])
    patient_user = db.query(User).filter(User.id == patient.user_id).first()

    code = secrets.token_urlsafe(6)[:8].upper()
    expires_at = datetime.now(timezone.utc) + timedelta(days=7)

    invite = AttendantInvite(
        patient_id=patient.id,
        code=code,
        expires_at=expires_at,
    )

    db.add(invite)
    db.commit()

    email_sent = True

    try:
        send_attendant_invite_email(
            to_email=request.email,
            code=code,
            patient_name=f"{patient_user.first_name} {patient_user.last_name}",
        )
    except Exception:
        email_sent = False

    return GenerateInviteResponse(
        code=code,
        expires_at=expires_at,
        email_sent=email_sent,
    )


@router.get(
    "/attendants/my",
    response_model=list[AttendantConnectionItem],
)
def my_attendant_connections(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    connections = (
        db.query(PatientAttendant)
        .filter(PatientAttendant.patient_id == patient.id)
        .all()
    )

    results = []

    for connection in connections:
        attendant = (
            db.query(Attendant)
            .filter(Attendant.id == connection.attendant_id)
            .first()
        )
        user = db.query(User).filter(User.id == attendant.user_id).first()

        results.append(
            AttendantConnectionItem(
                id=connection.id,
                attendant_first_name=user.first_name,
                attendant_last_name=user.last_name,
                created_at=connection.created_at,
            )
        )

    return results


@router.delete(
    "/attendants/{connection_id}",
    response_model=MessageResponse,
)
def remove_attendant_connection(
    connection_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    connection = (
        db.query(PatientAttendant)
        .filter(
            PatientAttendant.id == connection_id,
            PatientAttendant.patient_id == patient.id,
        )
        .first()
    )

    if not connection:
        raise HTTPException(
            status_code=404,
            detail="Connection not found.",
        )

    db.delete(connection)
    db.commit()

    return MessageResponse(message="Attendant removed.")


# ---------- Attendant join / redeem ----------


def _validate_invite(db: Session, code: str) -> AttendantInvite:
    invite = (
        db.query(AttendantInvite)
        .filter(AttendantInvite.code == code.upper())
        .first()
    )

    if not invite:
        raise HTTPException(
            status_code=404,
            detail="Invalid invite code.",
        )

    if invite.used_at is not None:
        raise HTTPException(
            status_code=400,
            detail="This invite code has already been used.",
        )

    if invite.expires_at < datetime.now(timezone.utc):
        raise HTTPException(
            status_code=400,
            detail="This invite code has expired.",
        )

    return invite


@router.post(
    "/attendants/join",
    response_model=MessageResponse,
)
def join_as_attendant(
    request: JoinAsAttendantRequest,
    db: Session = Depends(get_db),
):
    invite = _validate_invite(db, request.code)

    existing_user = (
        db.query(User)
        .filter(User.email == request.email)
        .first()
    )

    if existing_user:
        raise HTTPException(
            status_code=400,
            detail="Email already registered.",
        )

    user = User(
        first_name=request.first_name,
        last_name=request.last_name,
        email=request.email,
        password_hash=hash_password(request.password),
        role=UserRole.ATTENDANT,
    )

    db.add(user)
    db.commit()
    db.refresh(user)

    attendant = Attendant(user_id=user.id)

    db.add(attendant)
    db.commit()
    db.refresh(attendant)

    connection = PatientAttendant(
        patient_id=invite.patient_id,
        attendant_id=attendant.id,
    )

    db.add(connection)

    invite.used_at = datetime.now(timezone.utc)

    db.commit()

    return MessageResponse(message="Account created and connected successfully.")


@router.post(
    "/attendants/redeem",
    response_model=MessageResponse,
)
def redeem_attendant_invite(
    request: RedeemInviteRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("attendant")),
):
    attendant = _get_attendant(db, current_user["user_id"])

    invite = _validate_invite(db, request.code)

    existing_connection = (
        db.query(PatientAttendant)
        .filter(
            PatientAttendant.patient_id == invite.patient_id,
            PatientAttendant.attendant_id == attendant.id,
        )
        .first()
    )

    if existing_connection:
        raise HTTPException(
            status_code=400,
            detail="You are already connected to this patient.",
        )

    connection = PatientAttendant(
        patient_id=invite.patient_id,
        attendant_id=attendant.id,
    )

    db.add(connection)

    invite.used_at = datetime.now(timezone.utc)

    db.commit()

    return MessageResponse(message="Connected successfully.")

@router.get(
    "/attendants/patients",
    response_model=list[ConnectedPatientItem],
)
def list_connected_patients(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("attendant")),
):
    attendant = _get_attendant(db, current_user["user_id"])

    connections = (
        db.query(PatientAttendant)
        .filter(PatientAttendant.attendant_id == attendant.id)
        .all()
    )

    results = []

    for connection in connections:
        patient = (
            db.query(Patient)
            .filter(Patient.id == connection.patient_id)
            .first()
        )
        user = db.query(User).filter(User.id == patient.user_id).first()

        results.append(
            ConnectedPatientItem(
                id=patient.id,
                first_name=user.first_name,
                last_name=user.last_name,
                connected_since=connection.created_at,
            )
        )

    return results