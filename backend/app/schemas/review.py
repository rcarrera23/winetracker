from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, Field

class ReviewBase(BaseModel):
    wine_id: str
    rating: int = Field(..., ge=1, le=5)
    comment: Optional[str] = None

class ReviewCreate(ReviewBase):
    pass

class ReviewUpdate(BaseModel):
    rating: Optional[int] = Field(None, ge=1, le=5)
    comment: Optional[str] = None

class ReviewResponse(ReviewBase):
    id: str
    user_id: str
    user_name: str
    wine_name: str
    is_verified_purchase: bool
    is_approved: bool
    created_at: datetime
    updated_at: datetime

class ReviewListResponse(BaseModel):
    reviews: List[ReviewResponse]
    total: int
    page: int
    limit: int
    average_rating: float
    rating_distribution: dict

class ReviewStats(BaseModel):
    total_reviews: int
    average_rating: float
    rating_distribution: dict
    verified_purchases: int
    pending_approval: int

class ReviewSearchParams(BaseModel):
    wine_id: Optional[str] = None
    user_id: Optional[str] = None
    rating: Optional[int] = Field(None, ge=1, le=5)
    is_verified_purchase: Optional[bool] = None
    is_approved: Optional[bool] = None
    page: int = 1
    limit: int = 20 