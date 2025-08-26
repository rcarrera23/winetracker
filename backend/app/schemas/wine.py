from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel

class WineBase(BaseModel):
    name: str
    description: Optional[str] = None
    vintage: Optional[int] = None
    country: Optional[str] = None
    region: Optional[str] = None
    winery: Optional[str] = None
    grape_variety: Optional[str] = None
    alcohol_content: Optional[float] = None
    price: float
    stock_quantity: int = 0
    category_id: Optional[str] = None
    image_url: Optional[str] = None

class WineCreate(WineBase):
    pass

class WineUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    vintage: Optional[int] = None
    country: Optional[str] = None
    region: Optional[str] = None
    winery: Optional[str] = None
    grape_variety: Optional[str] = None
    alcohol_content: Optional[float] = None
    price: Optional[float] = None
    stock_quantity: Optional[int] = None
    category_id: Optional[str] = None
    image_url: Optional[str] = None
    is_active: Optional[bool] = None

class WineResponse(WineBase):
    id: str
    category_name: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class WineListResponse(BaseModel):
    wines: List[WineResponse]
    total: int
    page: int
    limit: int

class WineSearchParams(BaseModel):
    search: Optional[str] = None
    category_id: Optional[str] = None
    min_price: Optional[float] = None
    max_price: Optional[float] = None
    country: Optional[str] = None
    region: Optional[str] = None
    grape_variety: Optional[str] = None
    vintage: Optional[int] = None
    in_stock: Optional[bool] = None
    page: int = 1
    limit: int = 20

class CategoryBase(BaseModel):
    name: str
    description: Optional[str] = None

class CategoryCreate(CategoryBase):
    pass

class CategoryUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    is_active: Optional[bool] = None

class CategoryResponse(CategoryBase):
    id: str
    is_active: bool
    created_at: datetime
    updated_at: datetime 