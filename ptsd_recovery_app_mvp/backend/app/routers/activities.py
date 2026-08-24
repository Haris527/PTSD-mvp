from datetime import date, datetime, time

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.models.assigned_activity import AssignedActivity
from app.models.therapist import Therapist
from app.models.user import User
from app.schemas.patient_assigned import PatientAssignedActivityItem

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.models.content_interaction import ContentInteraction
from app.models.patient import Patient
from app.models.recovery_content import RecoveryContent
from app.schemas.activity import (
    ActivityResponse,
    CompleteActivityRequest,
    CompleteActivityResponse,
    CompletedActivityResponse,
    SkipActivityRequest,
)
from app.services.activity_service import (
    get_todays_activities,
    mark_activity_completed_and_replace,
    skip_activity,
)

router = APIRouter(
    prefix="/activities",
    tags=["Recovery Activities"],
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
    "/today",
    response_model=list[ActivityResponse],
)
def get_today_activities(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    activities = get_todays_activities(db, patient.id)

    today_start = datetime.combine(date.today(), time.min)

    completed_today_ids = {
        interaction.content_id
        for interaction in db.query(ContentInteraction)
        .filter(
            ContentInteraction.patient_id == patient.id,
            ContentInteraction.completed_at >= today_start,
        )
        .all()
    }

    return [
        ActivityResponse(
            id=activity.id,
            title=activity.title,
            category=activity.category.value,
            instructions=activity.instructions,
            extra_data=activity.extra_data,
            completed_today=activity.id in completed_today_ids,
        )
        for activity in activities
    ]
@router.get(
    "/assigned",
    response_model=list[PatientAssignedActivityItem],
)
def get_assigned_activities(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    assignments = (
        db.query(AssignedActivity)
        .filter(AssignedActivity.patient_id == patient.id)
        .order_by(AssignedActivity.assigned_at.desc())
        .all()
    )

    results = []

    for assignment in assignments:
        content = (
            db.query(RecoveryContent)
            .filter(RecoveryContent.id == assignment.content_id)
            .first()
        )

        therapist = (
            db.query(Therapist)
            .filter(Therapist.id == assignment.therapist_id)
            .first()
        )
        therapist_user = (
            db.query(User).filter(User.id == therapist.user_id).first()
        )

        completed = (
            db.query(ContentInteraction)
            .filter(
                ContentInteraction.patient_id == patient.id,
                ContentInteraction.content_id == assignment.content_id,
                ContentInteraction.completed_at >= assignment.assigned_at,
            )
            .first()
            is not None
        )

        results.append(
            PatientAssignedActivityItem(
                id=assignment.id,
                content_id=content.id,
                title=content.title,
                category=content.category.value,
                instructions=content.instructions,
                extra_data=content.extra_data,
                note=assignment.note,
                therapist_first_name=therapist_user.first_name,
                therapist_last_name=therapist_user.last_name,
                assigned_at=assignment.assigned_at,
                completed=completed,
            )
        )

    return results


@router.get(
    "/library",
    response_model=list[ActivityResponse],
)
def get_library(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    activities = db.query(RecoveryContent).all()

    return [
        ActivityResponse(
            id=activity.id,
            title=activity.title,
            category=activity.category.value,
            instructions=activity.instructions,
            extra_data=activity.extra_data,
        )
        for activity in activities
    ]


@router.post(
    "/complete",
    response_model=CompleteActivityResponse,
)
def complete_activity(
    request: CompleteActivityRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    content = (
        db.query(RecoveryContent)
        .filter(RecoveryContent.id == request.content_id)
        .first()
    )

    if not content:
        raise HTTPException(
            status_code=404,
            detail="Activity not found.",
        )

    interaction = ContentInteraction(
        patient_id=patient.id,
        content_id=content.id,
    )

    db.add(interaction)
    db.commit()

    mark_activity_completed_and_replace(db, patient.id, content.id)

    return CompleteActivityResponse(
        message="Activity marked as complete.",
    )


@router.post(
    "/skip",
    response_model=ActivityResponse,
)
def skip_activity_endpoint(
    request: SkipActivityRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    replacement = skip_activity(db, patient.id, request.content_id)

    if not replacement:
        raise HTTPException(
            status_code=404,
            detail=(
                "Could not find a replacement activity, or this activity "
                "wasn't part of today's set."
            ),
        )

    return ActivityResponse(
        id=replacement.id,
        title=replacement.title,
        category=replacement.category.value,
        instructions=replacement.instructions,
        extra_data=replacement.extra_data,
        completed_today=False,
    )


@router.get(
    "/history",
    response_model=list[CompletedActivityResponse],
)
def get_history(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    interactions = (
        db.query(ContentInteraction)
        .filter(ContentInteraction.patient_id == patient.id)
        .order_by(ContentInteraction.completed_at.desc())
        .all()
    )

    content_ids = {interaction.content_id for interaction in interactions}

    contents = (
        db.query(RecoveryContent)
        .filter(RecoveryContent.id.in_(content_ids))
        .all()
    )

    content_by_id = {content.id: content for content in contents}

    results = []

    for interaction in interactions:
        content = content_by_id.get(interaction.content_id)

        if not content:
            continue

        results.append(
            CompletedActivityResponse(
                content_id=content.id,
                title=content.title,
                category=content.category.value,
                completed_at=interaction.completed_at,
            )
        )

    return results