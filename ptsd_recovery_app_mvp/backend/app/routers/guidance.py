from datetime import date, datetime, time, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.models.content_interaction import ContentInteraction
from app.models.guidance_dismissal import GuidanceDismissal
from app.models.patient import Patient
from app.models.patient_attendant import PatientAttendant
from app.models.ptsd_assessment import PTSDAssessment
from app.models.trigger_profile import TriggerProfile
from app.schemas.guidance import (
    DashboardGuidanceResponse,
    DismissGuidanceRequest,
    MessageResponse,
    NextAction,
)

router = APIRouter(
    prefix="/guidance",
    tags=["Dashboard Guidance"],
)

DISMISS_COOLDOWN_HOURS = 24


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


def _get_recently_dismissed_types(db: Session, patient_id: int) -> set:
    cutoff = datetime.now(timezone.utc) - timedelta(
        hours=DISMISS_COOLDOWN_HOURS
    )

    dismissals = (
        db.query(GuidanceDismissal)
        .filter(
            GuidanceDismissal.patient_id == patient_id,
            GuidanceDismissal.dismissed_at >= cutoff,
        )
        .all()
    )

    return {dismissal.action_type for dismissal in dismissals}


@router.get(
    "/next-step",
    response_model=DashboardGuidanceResponse,
)
def get_next_step(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    assessment_count = (
        db.query(PTSDAssessment)
        .filter(PTSDAssessment.patient_id == patient.id)
        .count()
    )

    trigger_count = (
        db.query(TriggerProfile)
        .filter(TriggerProfile.patient_id == patient.id)
        .count()
    )

    activity_count_ever = (
        db.query(ContentInteraction)
        .filter(ContentInteraction.patient_id == patient.id)
        .count()
    )

    is_first_time = (
        assessment_count == 0
        and trigger_count == 0
        and activity_count_ever == 0
    )

    today_start = datetime.combine(date.today(), time.min)

    completed_today = (
        db.query(ContentInteraction)
        .filter(
            ContentInteraction.patient_id == patient.id,
            ContentInteraction.completed_at >= today_start,
        )
        .count()
    )

    latest_assessment = (
        db.query(PTSDAssessment)
        .filter(PTSDAssessment.patient_id == patient.id)
        .order_by(PTSDAssessment.completed_at.desc())
        .first()
    )

    attendant_count = (
        db.query(PatientAttendant)
        .filter(PatientAttendant.patient_id == patient.id)
        .count()
    )

    candidates = []

    if assessment_count == 0:
        candidates.append(
            NextAction(
                type="take_assessment",
                title="Start with your PTSD Assessment",
                description=(
                    "This short questionnaire (about 5 minutes) helps us "
                    "understand your symptoms so the rest of the app - "
                    "activities, recommendations, and your progress "
                    "tracking - can be personalized to you. You can skip "
                    "it and come back later if you're not ready."
                ),
            )
        )

    if trigger_count == 0:
        candidates.append(
            NextAction(
                type="set_triggers",
                title="Set up your Trigger Profile",
                description=(
                    "Let us know what tends to affect you, so we can be "
                    "mindful of it in movies, songs, and content we "
                    "recommend."
                ),
            )
        )

    if completed_today == 0:
        candidates.append(
            NextAction(
                type="complete_activities",
                title="Complete today's activities",
                description=(
                    "A small set of activities picked for you today - "
                    "each one takes just a few minutes."
                ),
            )
        )

    if (
        latest_assessment
        and latest_assessment.probable_ptsd
        and attendant_count == 0
    ):
        candidates.append(
            NextAction(
                type="add_attendant",
                title="Consider adding an attendant",
                description=(
                    "Your recent results suggest extra support could "
                    "help. An attendant is someone you trust who can "
                    "check in on you and see how you're doing with your "
                    "activities."
                ),
            )
        )

    dismissed_types = _get_recently_dismissed_types(db, patient.id)

    next_action = None

    for candidate in candidates:
        if candidate.type not in dismissed_types:
            next_action = candidate
            break

    return DashboardGuidanceResponse(
        is_first_time=is_first_time,
        next_action=next_action,
    )


@router.post(
    "/dismiss",
    response_model=MessageResponse,
)
def dismiss_guidance(
    request: DismissGuidanceRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = _get_patient(db, current_user["user_id"])

    dismissal = GuidanceDismissal(
        patient_id=patient.id,
        action_type=request.action_type,
    )

    db.add(dismissal)
    db.commit()

    return MessageResponse(message="Dismissed.")