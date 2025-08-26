from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, Field

class CouponBase(BaseModel):
    code: str
    name: str
    description: Optional[str] = None
    discount_type: str = Field(..., pattern="^(percentage|fixed)$")
    discount_value: float = Field(..., gt=0)
    min_order_amount: float = 0
    max_discount_amount: Optional[float] = None
    usage_limit: Optional[int] = None
    valid_until: Optional[datetime] = None

class CouponCreate(CouponBase):
    pass

class CouponUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    discount_type: Optional[str] = Field(None, pattern="^(percentage|fixed)$")
    discount_value: Optional[float] = Field(None, gt=0)
    min_order_amount: Optional[float] = None
    max_discount_amount: Optional[float] = None
    usage_limit: Optional[int] = None
    is_active: Optional[bool] = None
    valid_until: Optional[datetime] = None

class CouponResponse(CouponBase):
    id: str
    used_count: int
    is_active: bool
    valid_from: datetime
    valid_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime

class CouponValidation(BaseModel):
    code: str
    order_amount: float

class CouponValidationResponse(BaseModel):
    is_valid: bool
    discount_amount: float
    final_amount: float
    message: str
    coupon: Optional[CouponResponse] = None

class PromotionBase(BaseModel):
    name: str
    description: Optional[str] = None
    promotion_type: str = Field(..., pattern="^(buy_x_get_y|bundle_discount|category_discount)$")
    discount_percentage: Optional[float] = Field(None, ge=0, le=100)
    min_quantity: int = 1
    free_quantity: int = 0
    category_id: Optional[str] = None
    valid_until: Optional[datetime] = None

class PromotionCreate(PromotionBase):
    pass

class PromotionUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    promotion_type: Optional[str] = Field(None, pattern="^(buy_x_get_y|bundle_discount|category_discount)$")
    discount_percentage: Optional[float] = Field(None, ge=0, le=100)
    min_quantity: Optional[int] = None
    free_quantity: Optional[int] = None
    category_id: Optional[str] = None
    is_active: Optional[bool] = None
    valid_until: Optional[datetime] = None

class PromotionResponse(PromotionBase):
    id: str
    category_name: Optional[str]
    is_active: bool
    valid_from: datetime
    valid_until: Optional[datetime]
    created_at: datetime
    updated_at: datetime

class DiscountCalculation(BaseModel):
    order_amount: float
    coupon_code: Optional[str] = None
    applied_discounts: List[dict]
    final_amount: float
    total_discount: float 