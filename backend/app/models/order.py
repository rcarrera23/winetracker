from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel

class Order(BaseModel):
    id: str
    user_id: str
    order_number: str
    status: str
    total_amount: float
    shipping_address: Optional[str]
    billing_address: Optional[str]
    payment_method: Optional[str]
    payment_status: str
    notes: Optional[str]
    created_at: datetime
    updated_at: datetime

class OrderCreate(BaseModel):
    shipping_address: str
    billing_address: Optional[str] = None
    payment_method: str = "credit_card"
    notes: Optional[str] = None

class OrderUpdate(BaseModel):
    status: Optional[str] = None
    payment_status: Optional[str] = None
    shipping_address: Optional[str] = None
    billing_address: Optional[str] = None
    notes: Optional[str] = None

class OrderItem(BaseModel):
    id: str
    order_id: str
    wine_id: str
    wine_name: str
    quantity: int
    unit_price: float
    total_price: float
    created_at: datetime

class OrderResponse(BaseModel):
    id: str
    order_number: str
    status: str
    total_amount: float
    shipping_address: Optional[str]
    billing_address: Optional[str]
    payment_method: Optional[str]
    payment_status: str
    notes: Optional[str]
    items: List[OrderItem]
    created_at: datetime
    updated_at: datetime

class CartItem(BaseModel):
    id: str
    wine_id: str
    wine_name: str
    wine_price: float
    quantity: int
    total_price: float
    created_at: datetime
    updated_at: datetime

class CartItemCreate(BaseModel):
    wine_id: str
    quantity: int = 1

class CartItemUpdate(BaseModel):
    quantity: int 