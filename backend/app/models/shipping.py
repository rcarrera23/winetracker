from datetime import datetime, date
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, Field
from enum import Enum

class ShippingStatus(str, Enum):
    """Estados de envío"""
    PENDING = "pending"
    PROCESSING = "processing"
    SHIPPED = "shipped"
    IN_TRANSIT = "in_transit"
    OUT_FOR_DELIVERY = "out_for_delivery"
    DELIVERED = "delivered"
    FAILED = "failed"
    RETURNED = "returned"

class ShippingMethod(str, Enum):
    """Métodos de envío"""
    STANDARD = "standard"
    EXPRESS = "express"
    PREMIUM = "premium"
    SAME_DAY = "same_day"

class ShippingZone(BaseModel):
    """Zona de envío"""
    id: str
    name: str
    description: Optional[str] = None
    countries: List[str]
    states: List[str]
    cities: List[str]
    postal_codes: List[str]
    is_active: bool = True
    created_at: datetime
    updated_at: datetime

class ShippingZoneCreate(BaseModel):
    """Crear zona de envío"""
    name: str
    description: Optional[str] = None
    countries: List[str] = []
    states: List[str] = []
    cities: List[str] = []
    postal_codes: List[str] = []
    is_active: bool = True

class ShippingZoneUpdate(BaseModel):
    """Actualizar zona de envío"""
    name: Optional[str] = None
    description: Optional[str] = None
    countries: Optional[List[str]] = None
    states: Optional[List[str]] = None
    cities: Optional[List[str]] = None
    postal_codes: Optional[List[str]] = None
    is_active: Optional[bool] = None

class ShippingZoneResponse(BaseModel):
    """Respuesta de zona de envío"""
    id: str
    name: str
    description: Optional[str]
    countries: List[str]
    states: List[str]
    cities: List[str]
    postal_codes: List[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class ShippingRate(BaseModel):
    """Tarifa de envío"""
    id: str
    zone_id: str
    method: ShippingMethod
    min_weight: float
    max_weight: float
    base_rate: float
    per_kg_rate: float
    min_delivery_days: int
    max_delivery_days: int
    is_active: bool = True
    created_at: datetime
    updated_at: datetime

class ShippingRateCreate(BaseModel):
    """Crear tarifa de envío"""
    zone_id: str
    method: ShippingMethod
    min_weight: float = Field(..., gt=0)
    max_weight: float = Field(..., gt=0)
    base_rate: float = Field(..., ge=0)
    per_kg_rate: float = Field(..., ge=0)
    min_delivery_days: int = Field(..., ge=1)
    max_delivery_days: int = Field(..., ge=1)
    is_active: bool = True

class ShippingRateUpdate(BaseModel):
    """Actualizar tarifa de envío"""
    method: Optional[ShippingMethod] = None
    min_weight: Optional[float] = Field(None, gt=0)
    max_weight: Optional[float] = Field(None, gt=0)
    base_rate: Optional[float] = Field(None, ge=0)
    per_kg_rate: Optional[float] = Field(None, ge=0)
    min_delivery_days: Optional[int] = Field(None, ge=1)
    max_delivery_days: Optional[int] = Field(None, ge=1)
    is_active: Optional[bool] = None

class ShippingRateResponse(BaseModel):
    """Respuesta de tarifa de envío"""
    id: str
    zone_id: str
    zone_name: str
    method: ShippingMethod
    min_weight: float
    max_weight: float
    base_rate: float
    per_kg_rate: float
    min_delivery_days: int
    max_delivery_days: int
    is_active: bool
    created_at: datetime
    updated_at: datetime

class ShippingAddress(BaseModel):
    """Dirección de envío"""
    id: str
    user_id: str
    first_name: str
    last_name: str
    company: Optional[str] = None
    address_line1: str
    address_line2: Optional[str] = None
    city: str
    state: str
    postal_code: str
    country: str
    phone: str
    is_default: bool = False
    created_at: datetime
    updated_at: datetime

class ShippingAddressCreate(BaseModel):
    """Crear dirección de envío"""
    first_name: str
    last_name: str
    company: Optional[str] = None
    address_line1: str
    address_line2: Optional[str] = None
    city: str
    state: str
    postal_code: str
    country: str
    phone: str
    is_default: bool = False

class ShippingAddressUpdate(BaseModel):
    """Actualizar dirección de envío"""
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    company: Optional[str] = None
    address_line1: Optional[str] = None
    address_line2: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    postal_code: Optional[str] = None
    country: Optional[str] = None
    phone: Optional[str] = None
    is_default: Optional[bool] = None

class ShippingAddressResponse(BaseModel):
    """Respuesta de dirección de envío"""
    id: str
    user_id: str
    first_name: str
    last_name: str
    company: Optional[str]
    address_line1: str
    address_line2: Optional[str]
    city: str
    state: str
    postal_code: str
    country: str
    phone: str
    is_default: bool
    created_at: datetime
    updated_at: datetime

class Shipment(BaseModel):
    """Envío"""
    id: str
    order_id: str
    tracking_number: str
    carrier: str
    method: ShippingMethod
    status: ShippingStatus
    origin_address: Dict[str, Any]
    destination_address: Dict[str, Any]
    weight: float
    dimensions: Dict[str, float]
    shipping_cost: float
    insurance_cost: float
    total_cost: float
    estimated_delivery: date
    actual_delivery: Optional[date] = None
    tracking_events: List[Dict[str, Any]]
    notes: Optional[str] = None
    created_at: datetime
    updated_at: datetime

class ShipmentCreate(BaseModel):
    """Crear envío"""
    order_id: str
    carrier: str
    method: ShippingMethod
    origin_address: Dict[str, Any]
    destination_address: Dict[str, Any]
    weight: float = Field(..., gt=0)
    dimensions: Dict[str, float]
    insurance_cost: float = Field(0, ge=0)
    notes: Optional[str] = None

class ShipmentUpdate(BaseModel):
    """Actualizar envío"""
    tracking_number: Optional[str] = None
    status: Optional[ShippingStatus] = None
    actual_delivery: Optional[date] = None
    tracking_events: Optional[List[Dict[str, Any]]] = None
    notes: Optional[str] = None

class ShipmentResponse(BaseModel):
    """Respuesta de envío"""
    id: str
    order_id: str
    order_number: str
    tracking_number: str
    carrier: str
    method: ShippingMethod
    status: ShippingStatus
    origin_address: Dict[str, Any]
    destination_address: Dict[str, Any]
    weight: float
    dimensions: Dict[str, float]
    shipping_cost: float
    insurance_cost: float
    total_cost: float
    estimated_delivery: date
    actual_delivery: Optional[date]
    tracking_events: List[Dict[str, Any]]
    notes: Optional[str]
    created_at: datetime
    updated_at: datetime

class TrackingEvent(BaseModel):
    """Evento de tracking"""
    timestamp: datetime
    status: str
    location: str
    description: str
    details: Optional[Dict[str, Any]] = None

class ShippingCalculation(BaseModel):
    """Cálculo de envío"""
    zone_id: str
    method: ShippingMethod
    weight: float
    distance: Optional[float] = None
    base_rate: float
    weight_rate: float
    distance_rate: Optional[float] = None
    insurance_rate: float
    total_cost: float
    estimated_days: int
    available_methods: List[ShippingMethod]

class ShippingCalculationRequest(BaseModel):
    """Solicitud de cálculo de envío"""
    origin_address: Dict[str, Any]
    destination_address: Dict[str, Any]
    weight: float = Field(..., gt=0)
    insurance_value: Optional[float] = Field(None, ge=0)
    preferred_method: Optional[ShippingMethod] = None 