from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.dependencies import require_role
from app.data.pcl5_questions import PCL5_QUESTIONS
from app.models.assessment_input import AssessmentInput
from app.models.cluster_severity_score import ClusterSeverityScore
from app.models.patient import Patient
from app.models.ptsd_assessment import PTSDAssessment
from app.models.ptsd_cluster import PTSDCluster
from app.schemas.assessment import (
    ClusterScoreResponse,
    QuestionResponse,
    SubmitAssessmentRequest,
    SubmitAssessmentResponse,
)
from app.services.assessment_service import (
    CLUSTER_ITEM_NUMBERS,
    calculate_cluster_scores,
    calculate_total_score,
    is_probable_ptsd,
    validate_answers,
)

router = APIRouter(
    prefix="/assessment",
    tags=["PTSD Assessment"],
)


def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


@router.get(
    "/questions",
    response_model=list[QuestionResponse],
)
def get_questions():
    return [
        QuestionResponse(
            item_number=question["item_number"],
            text=question["text"],
        )
        for question in PCL5_QUESTIONS
    ]


@router.post(
    "/submit",
    response_model=SubmitAssessmentResponse,
)
def submit_assessment(
    request: SubmitAssessmentRequest,
    db: Session = Depends(get_db),
    current_user: dict = Depends(require_role("patient")),
):
    try:
        validate_answers(request.answers)
    except ValueError as e:
        raise HTTPException(
            status_code=400,
            detail=str(e),
        )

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

    total_score = calculate_total_score(request.answers)
    cluster_totals = calculate_cluster_scores(request.answers)
    probable_ptsd = is_probable_ptsd(total_score)

    assessment = PTSDAssessment(
        patient_id=patient.id,
        total_score=total_score,
        probable_ptsd=probable_ptsd,
    )

    db.add(assessment)
    db.commit()
    db.refresh(assessment)

    assessment_input = AssessmentInput(
        assessment_id=assessment.id,
        answers=request.answers,
    )

    db.add(assessment_input)

    clusters = db.query(PTSDCluster).all()
    cluster_by_code = {cluster.code: cluster for cluster in clusters}

    cluster_score_responses = []

    for cluster_code, score in cluster_totals.items():
        cluster = cluster_by_code.get(cluster_code)

        if not cluster:
            raise HTTPException(
                status_code=500,
                detail=(
                    f"Cluster '{cluster_code}' not found. "
                    "Did you run seed_ptsd_clusters.py?"
                ),
            )

        cluster_severity = ClusterSeverityScore(
            assessment_id=assessment.id,
            cluster_id=cluster.id,
            score=score,
        )

        db.add(cluster_severity)

        max_score = len(CLUSTER_ITEM_NUMBERS[cluster_code]) * 4

        cluster_score_responses.append(
            ClusterScoreResponse(
                code=cluster.code,
                name=cluster.name,
                description=cluster.description,
                score=score,
                max_score=max_score,
            )
        )

    db.commit()

    return SubmitAssessmentResponse(
        assessment_id=assessment.id,
        total_score=total_score,
        max_total_score=80,
        probable_ptsd=probable_ptsd,
        cluster_scores=cluster_score_responses,
    )


@router.get(
    "/latest",
    response_model=Optional[SubmitAssessmentResponse],
)
def get_latest_assessment(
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

    assessment = (
        db.query(PTSDAssessment)
        .filter(PTSDAssessment.patient_id == patient.id)
        .order_by(PTSDAssessment.completed_at.desc())
        .first()
    )

    if not assessment:
        return None

    cluster_scores = (
        db.query(ClusterSeverityScore)
        .filter(ClusterSeverityScore.assessment_id == assessment.id)
        .all()
    )

    clusters = db.query(PTSDCluster).all()
    cluster_by_id = {cluster.id: cluster for cluster in clusters}

    cluster_score_responses = []

    for cluster_score in cluster_scores:
        cluster = cluster_by_id.get(cluster_score.cluster_id)

        if not cluster:
            continue

        max_score = len(CLUSTER_ITEM_NUMBERS[cluster.code]) * 4

        cluster_score_responses.append(
            ClusterScoreResponse(
                code=cluster.code,
                name=cluster.name,
                description=cluster.description,
                score=cluster_score.score,
                max_score=max_score,
            )
        )

    return SubmitAssessmentResponse(
        assessment_id=assessment.id,
        total_score=assessment.total_score,
        max_total_score=80,
        probable_ptsd=assessment.probable_ptsd,
        cluster_scores=cluster_score_responses,
    )