from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class ActivityResponse(BaseModel):
    id: int
    title: str
    category: str
    instructions: str
    extra_data: Optional[dict] = None
    completed_today: bool = False


class CompleteActivityRequest(BaseModel):
    content_id: int


class CompleteActivityResponse(BaseModel):
    message: str


class SkipActivityRequest(BaseModel):
    content_id: int


class CompletedActivityResponse(BaseModel):
    content_id: int
    title: str
    category: str
    completed_at: datetime