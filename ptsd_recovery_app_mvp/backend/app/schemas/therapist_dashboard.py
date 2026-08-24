from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel

from app.schemas.progress import ProgressDashboardResponse



class TherapistPatientItem(BaseModel):
    patient_id: int
    first_name: str
    last_name: str
    connected_since: datetime


class AssessmentHistoryItem(BaseModel):
    id: int
    total_score: int
    max_total_score: int
    probable_ptsd: bool
    completed_at: datetime


class PatientProgressResponse(ProgressDashboardResponse):
    pass

class AssignActivityRequest(BaseModel):
    content_id: int
    note: Optional[str] = None


class AssignableActivityItem(BaseModel):
    id: int
    title: str
    category: str
    instructions: str


class AssignedActivityItem(BaseModel):
    id: int
    content_id: int
    title: str
    category: str
    note: Optional[str] = None
    assigned_at: datetime
    completed: bool


class MessageResponse(BaseModel):
    message: str

class AssignCustomActivityRequest(BaseModel):
    title: str
    instructions: str
    note: Optional[str] = None