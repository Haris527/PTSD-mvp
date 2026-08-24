from typing import Dict, List

from pydantic import BaseModel, Field


class QuestionResponse(BaseModel):
    item_number: int
    text: str


class ClusterScoreResponse(BaseModel):
    code: str
    name: str
    description: str
    score: int
    max_score: int


class SubmitAssessmentRequest(BaseModel):
    answers: Dict[str, int] = Field(
        ...,
        description="Mapping of item number (as a string, e.g. '1') to a score 0-4",
    )


class SubmitAssessmentResponse(BaseModel):
    assessment_id: int
    total_score: int
    max_total_score: int
    probable_ptsd: bool
    cluster_scores: List[ClusterScoreResponse]