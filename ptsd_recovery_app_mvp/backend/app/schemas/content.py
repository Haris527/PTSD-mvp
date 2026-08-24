from typing import List, Optional

from pydantic import BaseModel


class ContentRecommendationItem(BaseModel):
    id: int
    title: str
    category: str
    instructions: str
    extra_data: Optional[dict] = None


class ContentRecommendationsResponse(BaseModel):
    items: List[ContentRecommendationItem]
    filtered_count: int
    dismissed_count: int


class DismissContentRequest(BaseModel):
    content_id: int


class MessageResponse(BaseModel):
    message: str