from sqlalchemy.orm import Session

from app.models.cluster_severity_score import ClusterSeverityScore
from app.models.ptsd_assessment import PTSDAssessment
from app.models.ptsd_cluster import PTSDCluster
from app.services.assessment_service import CLUSTER_ITEM_NUMBERS

TOP_CLUSTER_COUNT = 2

CLUSTER_TRIGGER_SUGGESTIONS = {
    "B": [
        "Specific places",
        "Anniversary of the event",
        "News or media about violence",
        "Sudden movements",
    ],
    "E": [
        "Loud noises",
        "Crowded places",
        "Sirens",
        "Fireworks",
        "Being alone in the dark",
    ],
}


def get_trigger_suggestions(db: Session, patient_id: int):
    latest_assessment = (
        db.query(PTSDAssessment)
        .filter(PTSDAssessment.patient_id == patient_id)
        .order_by(PTSDAssessment.completed_at.desc())
        .first()
    )

    if not latest_assessment:
        return [], []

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

        ratios.append((cluster, ratio))

    ratios.sort(key=lambda item: item[1], reverse=True)

    top_clusters = [cluster for cluster, _ in ratios[:TOP_CLUSTER_COUNT]]

    based_on = []
    suggested_labels = []

    for cluster in top_clusters:
        mapped = CLUSTER_TRIGGER_SUGGESTIONS.get(cluster.code)

        if not mapped:
            continue

        based_on.append(cluster)

        for label in mapped:
            if label not in suggested_labels:
                suggested_labels.append(label)

    return based_on, suggested_labels