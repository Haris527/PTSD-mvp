import random
from datetime import date, datetime, timedelta, timezone

from sqlalchemy.orm import Session

from app.models.cluster_severity_score import ClusterSeverityScore
from app.models.content_category import ContentCategory
from app.models.content_cluster_target import ContentClusterTarget
from app.models.content_interaction import ContentInteraction
from app.models.daily_activity_selection import DailyActivitySelection
from app.models.ptsd_assessment import PTSDAssessment
from app.models.ptsd_cluster import PTSDCluster
from app.models.recovery_content import RecoveryContent
from app.services.assessment_service import CLUSTER_ITEM_NUMBERS

TOP_CLUSTER_COUNT = 2
RECENT_COMPLETION_EXCLUSION_DAYS = 3
DAILY_ACTIVITY_COUNT = 5


def _get_prioritized_cluster_codes(
    db: Session,
    patient_id: int,
) -> set:
    latest_assessment = (
        db.query(PTSDAssessment)
        .filter(PTSDAssessment.patient_id == patient_id)
        .order_by(PTSDAssessment.completed_at.desc())
        .first()
    )

    if not latest_assessment:
        return set()

    cluster_scores = (
        db.query(ClusterSeverityScore)
        .filter(ClusterSeverityScore.assessment_id == latest_assessment.id)
        .all()
    )

    clusters = db.query(PTSDCluster).all()
    cluster_by_id = {cluster.id: cluster for cluster in clusters}

    ratios = []

    for cluster_score in cluster_scores:
        cluster = cluster_by_id.get(cluster_score.cluster_id)

        if not cluster:
            continue

        max_score = len(CLUSTER_ITEM_NUMBERS[cluster.code]) * 4
        ratio = cluster_score.score / max_score if max_score else 0

        ratios.append((cluster.code, ratio))

    ratios.sort(key=lambda item: item[1], reverse=True)

    return {code for code, _ in ratios[:TOP_CLUSTER_COUNT]}


def get_personalized_content(
    db: Session,
    patient_id: int,
) -> list:
    all_content = (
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

    prioritized_cluster_codes = _get_prioritized_cluster_codes(
        db, patient_id
    )

    if not prioritized_cluster_codes:
        return all_content

    targets = (
        db.query(ContentClusterTarget)
        .join(
            PTSDCluster,
            ContentClusterTarget.cluster_id == PTSDCluster.id,
        )
        .filter(PTSDCluster.code.in_(prioritized_cluster_codes))
        .all()
    )

    prioritized_ids = {target.content_id for target in targets}

    prioritized = [c for c in all_content if c.id in prioritized_ids]
    others = [c for c in all_content if c.id not in prioritized_ids]

    return prioritized + others


def _get_recently_completed_ids(
    db: Session,
    patient_id: int,
) -> set:
    cutoff = datetime.now(timezone.utc) - timedelta(
        days=RECENT_COMPLETION_EXCLUSION_DAYS
    )

    interactions = (
        db.query(ContentInteraction)
        .filter(
            ContentInteraction.patient_id == patient_id,
            ContentInteraction.completed_at >= cutoff,
        )
        .all()
    )

    return {interaction.content_id for interaction in interactions}


def _get_active_selection(db: Session, patient_id: int, today: date):
    return (
        db.query(DailyActivitySelection)
        .filter(
            DailyActivitySelection.patient_id == patient_id,
            DailyActivitySelection.selected_date == today,
            DailyActivitySelection.skipped == False,  # noqa: E712
            DailyActivitySelection.completed == False,  # noqa: E712
        )
        .all()
    )


def _get_skipped_selection(db: Session, patient_id: int, today: date):
    return (
        db.query(DailyActivitySelection)
        .filter(
            DailyActivitySelection.patient_id == patient_id,
            DailyActivitySelection.selected_date == today,
            DailyActivitySelection.skipped == True,  # noqa: E712
        )
        .all()
    )


def _pick_new_content(
    db: Session,
    patient_id: int,
    exclude_active_ids: set,
    exclude_skipped_ids: set,
    exclude_completed_ids: set,
):
    pool = get_personalized_content(db, patient_id)

    tier1 = [
        c for c in pool
        if c.id not in exclude_active_ids
        and c.id not in exclude_skipped_ids
        and c.id not in exclude_completed_ids
    ]

    if tier1:
        return random.choice(tier1)

    tier2 = [
        c for c in pool
        if c.id not in exclude_active_ids
        and c.id not in exclude_completed_ids
    ]

    if tier2:
        return random.choice(tier2)

    tier3 = [c for c in pool if c.id not in exclude_active_ids]

    if tier3:
        return random.choice(tier3)

    return None


def get_todays_activities(db: Session, patient_id: int) -> list:
    today = date.today()

    active_rows = _get_active_selection(db, patient_id, today)

    if len(active_rows) >= DAILY_ACTIVITY_COUNT:
        content_ids = [row.content_id for row in active_rows[:DAILY_ACTIVITY_COUNT]]

        return (
            db.query(RecoveryContent)
            .filter(RecoveryContent.id.in_(content_ids))
            .all()
        )

    recently_completed_ids = _get_recently_completed_ids(db, patient_id)
    active_ids = {row.content_id for row in active_rows}

    skipped_rows = _get_skipped_selection(db, patient_id, today)
    skipped_ids = {row.content_id for row in skipped_rows}

    needed = DAILY_ACTIVITY_COUNT - len(active_rows)

    for _ in range(needed):
        new_content = _pick_new_content(
            db,
            patient_id,
            exclude_active_ids=active_ids,
            exclude_skipped_ids=skipped_ids,
            exclude_completed_ids=recently_completed_ids,
        )

        if not new_content:
            break

        selection = DailyActivitySelection(
            patient_id=patient_id,
            content_id=new_content.id,
            selected_date=today,
            skipped=False,
            completed=False,
        )

        db.add(selection)
        active_ids.add(new_content.id)

    db.commit()

    final_rows = _get_active_selection(db, patient_id, today)
    content_ids = [row.content_id for row in final_rows]

    return (
        db.query(RecoveryContent)
        .filter(RecoveryContent.id.in_(content_ids))
        .all()
    )


def _mark_selection_and_replace(
    db: Session,
    patient_id: int,
    content_id: int,
    today: date,
    mark_completed: bool,
):
    row = (
        db.query(DailyActivitySelection)
        .filter(
            DailyActivitySelection.patient_id == patient_id,
            DailyActivitySelection.content_id == content_id,
            DailyActivitySelection.selected_date == today,
            DailyActivitySelection.skipped == False,  # noqa: E712
            DailyActivitySelection.completed == False,  # noqa: E712
        )
        .first()
    )

    if not row:
        return None

    if mark_completed:
        row.completed = True
    else:
        row.skipped = True

    db.commit()

    recently_completed_ids = _get_recently_completed_ids(db, patient_id)
    active_rows = _get_active_selection(db, patient_id, today)
    active_ids = {r.content_id for r in active_rows}
    skipped_rows = _get_skipped_selection(db, patient_id, today)
    skipped_ids = {r.content_id for r in skipped_rows}

    replacement = _pick_new_content(
        db,
        patient_id,
        exclude_active_ids=active_ids,
        exclude_skipped_ids=skipped_ids,
        exclude_completed_ids=recently_completed_ids,
    )

    if not replacement:
        return None

    new_selection = DailyActivitySelection(
        patient_id=patient_id,
        content_id=replacement.id,
        selected_date=today,
        skipped=False,
        completed=False,
    )

    db.add(new_selection)
    db.commit()

    return replacement


def skip_activity(db: Session, patient_id: int, content_id: int):
    return _mark_selection_and_replace(
        db, patient_id, content_id, date.today(), mark_completed=False
    )


def mark_activity_completed_and_replace(
    db: Session, patient_id: int, content_id: int
):
    return _mark_selection_and_replace(
        db, patient_id, content_id, date.today(), mark_completed=True
    )