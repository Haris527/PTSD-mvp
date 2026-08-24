from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from app.models.assigned_activity import AssignedActivity
from app.models.content_category import ContentCategory
from app.models.content_interaction import ContentInteraction
from app.models.recovery_content import RecoveryContent

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.models.connection_status import ConnectionStatus
from app.models.patient import Patient
from app.models.patient_therapist import PatientTherapist
from app.models.ptsd_assessment import PTSDAssessment
from app.models.therapist import Therapist
from app.models.user import User
from app.schemas.therapist_dashboard import (
    AssessmentHistoryItem,
    AssignableActivityItem,
    AssignActivityRequest,
    AssignCustomActivityRequest,
    AssignedActivityItem,
    MessageResponse,
    PatientProgressResponse,
    TherapistPatientItem,
)
from app.schemas.progress import (
    ClusterAverage,
    RollingAveragePoint,
    SeverityPoint,
)
from app.services.progress_service import (
    get_activity_stats,
    get_cluster_breakdowns_by_assessment,
    get_period_bounds,
    get_rolling_average,
    get_severity_trend,
)

router = APIRouter(
    prefix="/therapist",
    tags=["Therapist Dashboard"],
)


def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


def _get_therapist(db: Session, user_id: int) -> Therapist:
    therapist = (
        db.query(Therapist)
        .filter(Therapist.user_id == user_id)
        .first()
    )

    if not therapist:
        raise HTTPException(
            status_code=404,
            detail="Therapist profile not found for this account.",
        )

    return therapist


def _get_accepted_connection(
    db: Session,
    therapist_id: int,
    patient_id: int,
) -> PatientTherapist:
    connection = (
        db.query(PatientTherapist)
        .filter(
            PatientTherapist.therapist_id == therapist_id,
            PatientTherapist.patient_id == patient_id,
            PatientTherapist.status == ConnectionStatus.ACCEPTED,
        )
        .first()
    )

    if not connection:
        raise HTTPException(
            status_code=403,
            detail="You are not connected to this patient.",
        )

    return connection


@router.get(
    "/patients",
    response_model=list[TherapistPatientItem],
)
def list_patients(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])

    connections = (
        db.query(PatientTherapist)
        .filter(
            PatientTherapist.therapist_id == therapist.id,
            PatientTherapist.status == ConnectionStatus.ACCEPTED,
        )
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
            TherapistPatientItem(
                patient_id=patient.id,
                first_name=user.first_name,
                last_name=user.last_name,
                connected_since=connection.created_at,
            )
        )

    return results


@router.get(
    "/patients/{patient_id}/assessments",
    response_model=list[AssessmentHistoryItem],
)
def get_patient_assessment_history(
    patient_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])
    _get_accepted_connection(db, therapist.id, patient_id)

    assessments = (
        db.query(PTSDAssessment)
        .filter(PTSDAssessment.patient_id == patient_id)
        .order_by(PTSDAssessment.completed_at.desc())
        .all()
    )

    return [
        AssessmentHistoryItem(
            id=assessment.id,
            total_score=assessment.total_score,
            max_total_score=80,
            probable_ptsd=assessment.probable_ptsd,
            completed_at=assessment.completed_at,
        )
        for assessment in assessments
    ]


@router.get(
    "/patients/{patient_id}/progress",
    response_model=PatientProgressResponse,
)
def get_patient_progress(
    patient_id: int,
    period: str = Query("weekly", pattern="^(weekly|monthly|overall)$"),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])
    _get_accepted_connection(db, therapist.id, patient_id)

    start_date, end_date = get_period_bounds(period, offset)

    assessments = get_severity_trend(db, patient_id, start_date, end_date)
    rolling_avg = get_rolling_average(assessments)
    breakdowns_by_assessment = get_cluster_breakdowns_by_assessment(
        db, assessments
    )
    activity_count, activity_by_category = get_activity_stats(
        db, patient_id, start_date, end_date
    )

    return PatientProgressResponse(
        period=period,
        start_date=start_date,
        end_date=end_date,
        severity_trend=[
            SeverityPoint(
                date=assessment.completed_at,
                total_score=assessment.total_score,
                max_total_score=80,
                cluster_scores=[
                    ClusterAverage(**cluster)
                    for cluster in breakdowns_by_assessment.get(
                        assessment.id, []
                    )
                ],
            )
            for assessment in assessments
        ],
        rolling_average=[
            RollingAveragePoint(**point) for point in rolling_avg
        ],
        activity_completion_count=activity_count,
        activity_completion_by_category=activity_by_category,
    )
@router.get(
    "/activities",
    response_model=list[AssignableActivityItem],
)
def list_assignable_activities(
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    _get_therapist(db, current_user["user_id"])

    activities = (
        db.query(RecoveryContent)
        .filter(
            RecoveryContent.category.notin_(
                [
                    ContentCategory.MOVIE,
                    ContentCategory.SONG,
                    ContentCategory.CUSTOM,
                ]
            )
        )
        .all()
    )

    return [
        AssignableActivityItem(
            id=activity.id,
            title=activity.title,
            category=activity.category.value,
            instructions=activity.instructions,
        )
        for activity in activities
    ]


@router.post(
    "/patients/{patient_id}/assign",
    response_model=MessageResponse,
)
def assign_activity(
    patient_id: int,
    request: AssignActivityRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])
    _get_accepted_connection(db, therapist.id, patient_id)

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

    assignment = AssignedActivity(
        therapist_id=therapist.id,
        patient_id=patient_id,
        content_id=content.id,
        note=request.note,
    )

    db.add(assignment)
    db.commit()

    return MessageResponse(message="Activity assigned.")


@router.get(
    "/patients/{patient_id}/assigned",
    response_model=list[AssignedActivityItem],
)
def list_assigned_activities(
    patient_id: int,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])
    _get_accepted_connection(db, therapist.id, patient_id)

    assignments = (
        db.query(AssignedActivity)
        .filter(
            AssignedActivity.patient_id == patient_id,
            AssignedActivity.therapist_id == therapist.id,
        )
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

        completed = (
            db.query(ContentInteraction)
            .filter(
                ContentInteraction.patient_id == patient_id,
                ContentInteraction.content_id == assignment.content_id,
                ContentInteraction.completed_at >= assignment.assigned_at,
            )
            .first()
            is not None
        )

        results.append(
            AssignedActivityItem(
                id=assignment.id,
                content_id=content.id,
                title=content.title,
                category=content.category.value,
                note=assignment.note,
                assigned_at=assignment.assigned_at,
                completed=completed,
            )
        )

    return results

@router.post(
    "/patients/{patient_id}/assign-custom",
    response_model=MessageResponse,
)
def assign_custom_activity(
    patient_id: int,
    request: AssignCustomActivityRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("therapist")),
):
    therapist = _get_therapist(db, current_user["user_id"])
    _get_accepted_connection(db, therapist.id, patient_id)

    content = RecoveryContent(
        title=request.title,
        category=ContentCategory.CUSTOM,
        instructions=request.instructions,
        extra_data=None,
    )

    db.add(content)
    db.commit()
    db.refresh(content)

    assignment = AssignedActivity(
        therapist_id=therapist.id,
        patient_id=patient_id,
        content_id=content.id,
        note=request.note,
    )

    db.add(assignment)
    db.commit()

    return MessageResponse(message="Custom activity assigned.")