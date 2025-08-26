from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel

class SimilarWine(BaseModel):
    id: str
    name: str
    description: Optional[str]
    vintage: Optional[int]
    country: Optional[str]
    region: Optional[str]
    winery: Optional[str]
    grape_variety: Optional[str]
    alcohol_content: Optional[float]
    price: float
    stock_quantity: int
    category_name: Optional[str]
    image_url: Optional[str]
    average_rating: Optional[float]
    reviews_count: int
    created_at: datetime
    updated_at: datetime

class RecommendationResponse(BaseModel):
    wine_id: str
    similar_wines: List[SimilarWine]