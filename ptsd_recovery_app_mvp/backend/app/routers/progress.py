from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.models.patient import Patient
from app.schemas.progress import (
    ClusterAverage,
    ProgressDashboardResponse,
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
    prefix="/progress",
    tags=["Progress Dashboard"],
)


def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


@router.get(
    "/dashboard",
    response_model=ProgressDashboardResponse,
)
def get_progress_dashboard(
    period: str = Query("weekly", pattern="^(weekly|monthly|overall)$"),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    patient = (
        db.query(Patient)
        .filter(Patient.user_id == current_user["user_id"])
        .first()
    )

    if not patient:
        raise HTTPException(
            status_code=404,
            detail="Patient profile not found for this account.",
        )

    start_date, end_date = get_period_bounds(period, offset)

    assessments = get_severity_trend(db, patient.id, start_date, end_date)
    rolling_avg = get_rolling_average(assessments)
    breakdowns_by_assessment = get_cluster_breakdowns_by_assessment(
        db, assessments
    )
    activity_count, activity_by_category = get_activity_stats(
        db, patient.id, start_date, end_date
    )

    return ProgressDashboardResponse(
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