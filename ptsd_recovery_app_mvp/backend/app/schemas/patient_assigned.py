from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class PatientAssignedActivityItem(BaseModel):
    id: int
    content_id: int
    title: str
    category: str
    instructions: str
    extra_data: Optional[dict] = None
    note: Optional[str] = None
    therapist_first_name: str
    therapist_last_name: str
    assigned_at: datetime
    completed: bool