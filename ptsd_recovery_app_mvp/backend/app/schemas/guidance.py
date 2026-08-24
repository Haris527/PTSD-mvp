from typing import Optional

from pydantic import BaseModel


class NextAction(BaseModel):
    type: str
    title: str
    description: str


class DashboardGuidanceResponse(BaseModel):
    is_first_time: bool
    next_action: Optional[NextAction] = None


class DismissGuidanceRequest(BaseModel):
    action_type: str


class MessageResponse(BaseModel):
    message: str