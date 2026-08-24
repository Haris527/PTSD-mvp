from collections import defaultdict
from datetime import date, datetime, time, timedelta, timezone

from sqlalchemy.orm import Session

from app.models.cluster_severity_score import ClusterSeverityScore
from app.models.content_interaction import ContentInteraction
from app.models.ptsd_assessment import PTSDAssessment
from app.models.ptsd_cluster import PTSDCluster
from app.models.recovery_content import RecoveryContent
from app.services.assessment_service import CLUSTER_ITEM_NUMBERS

MOVING_AVERAGE_WINDOW = 3


def get_period_bounds(period: str, offset: int):
    today = date.today()

    if period == "weekly":
        length = timedelta(days=7)
        end_date = today - (length * offset)
        start_date = end_date - length + timedelta(days=1)
    elif period == "monthly":
        length = timedelta(days=30)
        end_date = today - (length * offset)
        start_date = end_date - length + timedelta(days=1)
    else:
        start_date = date(2000, 1, 1)
        end_date = today

    return start_date, end_date


def _to_range_datetimes(start_date: date, end_date: date):
    start_dt = datetime.combine(start_date, time.min, tzinfo=timezone.utc)
    end_dt = datetime.combine(end_date, time.max, tzinfo=timezone.utc)

    return start_dt, end_dt


def get_severity_trend(
    db: Session,
    patient_id: int,
    start_date: date,
    end_date: date,
):
    start_dt, end_dt = _to_range_datetimes(start_date, end_date)

    return (
        db.query(PTSDAssessment)
        .filter(
            PTSDAssessment.patient_id == patient_id,
            PTSDAssessment.completed_at >= start_dt,
            PTSDAssessment.completed_at <= end_dt,
        )
        .order_by(PTSDAssessment.completed_at.asc())
        .all()
    )


def get_rolling_average(assessments: list) -> list:
    points = []

    for i in range(len(assessments)):
        window_start = max(0, i - MOVING_AVERAGE_WINDOW + 1)
        window = assessments[window_start : i + 1]
        avg = sum(a.total_score for a in window) / len(window)

        points.append(
            {
                "date": assessments[i].completed_at,
                "average_score": round(avg, 1),
            }
        )

    return points


def get_cluster_breakdowns_by_assessment(
    db: Session,
    assessments: list,
) -> dict:
    assessment_ids = [assessment.id for assessment in assessments]

    if not assessment_ids:
        return {}

    cluster_scores = (
        db.query(ClusterSeverityScore)
        .filter(ClusterSeverityScore.assessment_id.in_(assessment_ids))
        .all()
    )

    clusters = db.query(PTSDCluster).all()
    cluster_by_id = {cluster.id: cluster for cluster in clusters}

    grouped = defaultdict(list)

    for cluster_score in cluster_scores:
        cluster = cluster_by_id.get(cluster_score.cluster_id)

        if not cluster:
            continue

        max_score = len(CLUSTER_ITEM_NUMBERS[cluster.code]) * 4

        grouped[cluster_score.assessment_id].append(
            {
                "code": cluster.code,
                "name": cluster.name,
                "score": cluster_score.score,
                "max_score": max_score,
            }
        )

    return grouped


def get_activity_stats(
    db: Session,
    patient_id: int,
    start_date: date,
    end_date: date,
):
    start_dt, end_dt = _to_range_datetimes(start_date, end_date)

    interactions = (
        db.query(ContentInteraction)
        .filter(
            ContentInteraction.patient_id == patient_id,
            ContentInteraction.completed_at >= start_dt,
            ContentInteraction.completed_at <= end_dt,
        )
        .all()
    )

    content_ids = {interaction.content_id for interaction in interactions}

    contents = (
        db.query(RecoveryContent)
        .filter(RecoveryContent.id.in_(content_ids))
        .all()
    )

    content_by_id = {content.id: content for content in contents}

    by_category = defaultdict(int)

    for interaction in interactions:
        content = content_by_id.get(interaction.content_id)

        if content:
            by_category[content.category.value] += 1

    return len(interactions), dict(by_category)