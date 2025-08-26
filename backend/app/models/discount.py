from datetime import datetime
from typing import Optional
from pydantic import BaseModel

class Coupon(BaseModel):
    id: str
    code: str
    name: str
    description: Optional[str]
    discount_type: str
    discount_value: float
    min_order_amount: float
    max_discount_amount: Optional[float]
    usage_limit: Optional[int]
    used_count: int
    is_active: bool
    valid_from: datetime
    valid_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime

class CouponCreate(BaseModel):
    code: str
    name: str
    description: Optional[str] = None
    discount_type: str
    discount_value: float
    min_order_amount: float = 0
    max_discount_amount: Optional[float] = None
    usage_limit: Optional[int] = None
    valid_until: Optional[datetime] = None

class CouponUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    discount_type: Optional[str] = None
    discount_value: Optional[float] = None
    min_order_amount: Optional[float] = None
    max_discount_amount: Optional[float] = None
    usage_limit: Optional[int] = None
    is_active: Optional[bool] = None
    valid_until: Optional[datetime] = None

class CouponResponse(BaseModel):
    id: str
    code: str
    name: str
    description: Optional[str]
    discount_type: str
    discount_value: float
    min_order_amount: float
    max_discount_amount: Optional[float]
    usage_limit: Optional[int]
    used_count: int
    is_active: bool
    valid_from: datetime
    valid_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime

class Promotion(BaseModel):
    id: str
    name: str
    description: Optional[str]
    promotion_type: str
    discount_percentage: Optional[float]
    min_quantity: int
    free_quantity: int
    category_id: Optional[str]
    category_name: Optional[str]
    is_active: bool
    valid_from: datetime
    valid_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime

class PromotionCreate(BaseModel):
    name: str
    description: Optional[str] = None
    promotion_type: str
    discount_percentage: Optional[float] = None
    min_quantity: int = 1
    free_quantity: int = 0
    category_id: Optional[str] = None
    valid_until: Optional[datetime] = None

class PromotionUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    promotion_type: Optional[str] = None
    discount_percentage: Optional[float] = None
    min_quantity: Optional[int] = None
    free_quantity: Optional[int] = None
    category_id: Optional[str] = None
    is_active: Optional[bool] = None
    valid_until: Optional[datetime] = None

class PromotionResponse(BaseModel):
    id: str
    name: str
    description: Optional[str]
    promotion_type: str
    discount_percentage: Optional[float]
    min_quantity: int
    free_quantity: int
    category_id: Optional[str]
    category_name: Optional[str]
    is_active: bool
    valid_from: datetime
    valid_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime 