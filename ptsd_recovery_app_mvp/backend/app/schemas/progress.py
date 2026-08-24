from datetime import date, datetime
from typing import Dict, List

from pydantic import BaseModel


class ClusterAverage(BaseModel):
    code: str
    name: str
    score: int
    max_score: int


class SeverityPoint(BaseModel):
    date: datetime
    total_score: int
    max_total_score: int
    cluster_scores: List[ClusterAverage]


class RollingAveragePoint(BaseModel):
    date: datetime
    average_score: float


class ProgressDashboardResponse(BaseModel):
    period: str
    start_date: date
    end_date: date
    severity_trend: List[SeverityPoint]
    rolling_average: List[RollingAveragePoint]
    activity_completion_count: int
    activity_completion_by_category: Dict[str, int]