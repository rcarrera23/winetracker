from datetime import datetime
from typing import Optional
from pydantic import BaseModel

class Review(BaseModel):
    id: str
    user_id: str
    user_name: str
    wine_id: str
    wine_name: str
    rating: int
    comment: Optional[str]
    is_verified_purchase: bool
    is_approved: bool
    created_at: datetime
    updated_at: datetime

class ReviewCreate(BaseModel):
    wine_id: str
    rating: int
    comment: Optional[str] = None

class ReviewUpdate(BaseModel):
    rating: Optional[int] = None
    comment: Optional[str] = None

class ReviewResponse(BaseModel):
    id: str
    user_id: str
    user_name: str
    wine_id: str
    wine_name: str
    rating: int
    comment: Optional[str]
    is_verified_purchase: bool
    is_approved: bool
    created_at: datetime
    updated_at: datetime 