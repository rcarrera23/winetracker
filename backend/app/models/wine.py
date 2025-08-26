from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel

class Wine(BaseModel):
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
    category_id: Optional[str]
    category_name: Optional[str]
    image_url: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class WineCreate(BaseModel):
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

class WineResponse(BaseModel):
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
    category_id: Optional[str]
    category_name: Optional[str]
    image_url: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class Category(BaseModel):
    id: str
    name: str
    description: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class CategoryCreate(BaseModel):
    name: str
    description: Optional[str] = None

class CategoryResponse(BaseModel):
    id: str
    name: str
    description: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime 