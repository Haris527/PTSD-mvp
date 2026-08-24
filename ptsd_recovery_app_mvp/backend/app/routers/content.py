from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.models.content_dismissal import ContentDismissal
from app.models.content_trigger_tag import ContentTriggerTag
from app.models.patient import Patient
from app.models.recovery_content import RecoveryContent
from app.models.trigger_profile import TriggerProfile
from app.schemas.content import (
    ContentRecommendationItem,
    ContentRecommendationsResponse,
    DismissContentRequest,
    MessageResponse,
)

router = APIRouter(
    prefix="/content",
    tags=["Safe Content Recommendation"],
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
    "/recommendations",
    response_model=ContentRecommendationsResponse,
)
def get_recommendations(
    category: str = Query(..., pattern="^(movie|song)$"),
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    all_content = (
        db.query(RecoveryContent)
        .filter(RecoveryContent.category == category)
        .all()
    )

    content_ids = [c.id for c in all_content]

    patient_trigger_labels = {
        trigger.label.strip().lower()
        for trigger in db.query(TriggerProfile)
        .filter(TriggerProfile.patient_id == patient.id)
        .all()
    }

    flagged_ids = set()

    if patient_trigger_labels and content_ids:
        tags = (
            db.query(ContentTriggerTag)
            .filter(ContentTriggerTag.content_id.in_(content_ids))
            .all()
        )

        flagged_ids = {
            tag.content_id
            for tag in tags
            if tag.label.strip().lower() in patient_trigger_labels
        }

    dismissed_ids = {
        dismissal.content_id
        for dismissal in db.query(ContentDismissal)
        .filter(
            ContentDismissal.patient_id == patient.id,
            ContentDismissal.content_id.in_(content_ids),
        )
        .all()
    }

    visible = [
        c for c in all_content
        if c.id not in flagged_ids and c.id not in dismissed_ids
    ]

    return ContentRecommendationsResponse(
        items=[
            ContentRecommendationItem(
                id=c.id,
                title=c.title,
                category=c.category.value,
                instructions=c.instructions,
                extra_data=c.extra_data,
            )
            for c in visible
        ],
        filtered_count=len(flagged_ids),
        dismissed_count=len(dismissed_ids),
    )


@router.post(
    "/dismiss",
    response_model=MessageResponse,
)
def dismiss_content(
    request: DismissContentRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    existing = (
        db.query(ContentDismissal)
        .filter(
            ContentDismissal.patient_id == patient.id,
            ContentDismissal.content_id == request.content_id,
        )
        .first()
    )

    if not existing:
        dismissal = ContentDismissal(
            patient_id=patient.id,
            content_id=request.content_id,
        )

        db.add(dismissal)
        db.commit()

    return MessageResponse(message="Item hidden.")