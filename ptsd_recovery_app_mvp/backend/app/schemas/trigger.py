from datetime import datetime
from typing import Optional
from typing import List

from pydantic import BaseModel, Field


class TriggerCreateRequest(BaseModel):
    label: str = Field(min_length=1, max_length=100)
    note: Optional[str] = Field(default=None, max_length=500)


class TriggerUpdateRequest(BaseModel):
    label: str = Field(min_length=1, max_length=100)
    note: Optional[str] = Field(default=None, max_length=500)


class TriggerResponse(BaseModel):
    id: int
    label: str
    note: Optional[str] = None
    created_at: datetime


class MessageResponse(BaseModel):
    message: str

class TriggerSuggestionItem(BaseModel):
    label: str
    already_added: bool


class BasedOnCluster(BaseModel):
    code: str
    name: str


class TriggerSuggestionsResponse(BaseModel):
    based_on_clusters: List[BasedOnCluster]
    suggestions: List[TriggerSuggestionItem]