from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, Field
from enum import Enum

class OrderStatus(str, Enum):
    pending = "pending"
    processing = "processing"
    shipped = "shipped"
    delivered = "delivered"
    cancelled = "cancelled"

class PaymentStatus(str, Enum):
    pending = "pending"
    paid = "paid"
    failed = "failed"
    refunded = "refunded"

class PaymentMethod(str, Enum):
    credit_card = "credit_card"
    debit_card = "debit_card"
    bank_transfer = "bank_transfer"
    cash = "cash"

class OrderItemBase(BaseModel):
    wine_id: str
    quantity: int

class OrderItemCreate(OrderItemBase):
    pass

class OrderItemResponse(BaseModel):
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
    user_id: str
    status: str
    total_amount: float
    shipping_address: Optional[str] = None
    billing_address: Optional[str] = None
    payment_method: str
    payment_status: str
    notes: Optional[str] = None
    items: Optional[List[OrderItemResponse]] = None
    created_at: datetime
    updated_at: datetime
    customer_name: Optional[str] = None
    customer_email: Optional[str] = None

class OrderListResponse(BaseModel):
    orders: List[OrderResponse]
    total: int
    page: int
    limit: int

class OrderCreate(BaseModel):
    shipping_address: str = Field(..., description="Dirección de envío (JSON string)")
    billing_address: Optional[str] = Field(None, description="Dirección de facturación (JSON string)")
    payment_method: PaymentMethod = Field(..., description="Método de pago")
    shipping_method: Optional[str] = Field(None, description="Método de envío")
    notes: Optional[str] = Field(None, description="Notas adicionales")
    items: Optional[List[dict]] = Field(None, description="Items del pedido")

class OrderUpdate(BaseModel):
    shipping_address: Optional[str] = None
    billing_address: Optional[str] = None
    payment_method: Optional[PaymentMethod] = None
    notes: Optional[str] = None

class OrderUpdateStatus(BaseModel):
    status: OrderStatus = Field(..., description="Nuevo estado del pedido")

class CartItemBase(BaseModel):
    wine_id: str
    quantity: int = 1

class CartItemCreate(BaseModel):
    wine_id: str = Field(..., description="ID del vino")
    quantity: int = Field(..., gt=0, description="Cantidad")

class CartItemUpdate(BaseModel):
    quantity: int

class CartItemResponse(BaseModel):
    id: str
    wine_id: str
    wine_name: str
    wine_price: float
    quantity: int
    total_price: float
    created_at: datetime
    updated_at: datetime

class CartResponse(BaseModel):
    items: List[CartItemResponse]
    total_items: int
    total_amount: float 