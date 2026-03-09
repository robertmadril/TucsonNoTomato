from datetime import datetime

from pydantic import BaseModel


class SandwichCreate(BaseModel):
    title: str
    description: str | None = None
    ingredients: list[str]
    location_name: str | None = None
    latitude: float | None = None
    longitude: float | None = None


class PhotoResponse(BaseModel):
    id: int
    url: str
    sort_order: int


class SandwichResponse(BaseModel):
    id: int
    title: str
    description: str | None
    ingredients: list[str]
    location_name: str | None
    latitude: float | None
    longitude: float | None
    created_at: datetime
    user_id: int
    username: str
    photos: list[PhotoResponse]
    like_count: int
    liked_by_me: bool

    model_config = {"from_attributes": True}


class FeedResponse(BaseModel):
    items: list[SandwichResponse]
    next_cursor: str | None = None
