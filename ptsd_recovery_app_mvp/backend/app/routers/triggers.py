from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.services.trigger_service import get_trigger_suggestions

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.models.patient import Patient
from app.models.trigger_profile import TriggerProfile
from app.schemas.trigger import (
    BasedOnCluster,
    MessageResponse,
    TriggerCreateRequest,
    TriggerResponse,
    TriggerSuggestionItem,
    TriggerSuggestionsResponse,
    TriggerUpdateRequest,
)

router = APIRouter(
    prefix="/triggers",
    tags=["Trigger Profile"],
)


def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


def _get_patient(db: Session, user_id: int) -> Patient:
    patient = (
        db.query(Patient)
        .filter(Patient.user_id == user_id)
        .first()
    )

    if not patient:
        raise HTTPException(
            status_code=404,
            detail="Patient profile not found for this account.",
        )

    return patient


@router.get(
    "",
    response_model=list[TriggerResponse],
)
def list_triggers(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    return (
        db.query(TriggerProfile)
        .filter(TriggerProfile.patient_id == patient.id)
        .order_by(TriggerProfile.created_at.desc())
        .all()
    )

@router.get(
    "/suggestions",
    response_model=TriggerSuggestionsResponse,
)
def get_suggestions(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    based_on_clusters, suggested_labels = get_trigger_suggestions(
        db, patient.id
    )

    existing_labels = {
        trigger.label.strip().lower()
        for trigger in db.query(TriggerProfile)
        .filter(TriggerProfile.patient_id == patient.id)
        .all()
    }

    return TriggerSuggestionsResponse(
        based_on_clusters=[
            BasedOnCluster(code=cluster.code, name=cluster.name)
            for cluster in based_on_clusters
        ],
        suggestions=[
            TriggerSuggestionItem(
                label=label,
                already_added=label.strip().lower() in existing_labels,
            )
            for label in suggested_labels
        ],
    )

@router.post(
    "",
    response_model=TriggerResponse,
)
def create_trigger(
    request: TriggerCreateRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    trigger = TriggerProfile(
        patient_id=patient.id,
        label=request.label,
        note=request.note,
    )

    db.add(trigger)
    db.commit()
    db.refresh(trigger)

    return trigger


@router.put(
    "/{trigger_id}",
    response_model=TriggerResponse,
)
def update_trigger(
    trigger_id: int,
    request: TriggerUpdateRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    trigger = (
        db.query(TriggerProfile)
        .filter(
            TriggerProfile.id == trigger_id,
            TriggerProfile.patient_id == patient.id,
        )
        .first()
    )

    if not trigger:
        raise HTTPException(
            status_code=404,
            detail="Trigger not found.",
        )

    trigger.label = request.label
    trigger.note = request.note

    db.commit()
    db.refresh(trigger)

    return trigger


@router.delete(
    "/{trigger_id}",
    response_model=MessageResponse,
)
def delete_trigger(
    trigger_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    trigger = (
        db.query(TriggerProfile)
        .filter(
            TriggerProfile.id == trigger_id,
            TriggerProfile.patient_id == patient.id,
        )
        .first()
    )

    if not trigger:
        raise HTTPException(
            status_code=404,
            detail="Trigger not found.",
        )

    db.delete(trigger)
    db.commit()

    return MessageResponse(message="Trigger deleted.")