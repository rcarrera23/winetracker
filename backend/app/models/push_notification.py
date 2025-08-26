from datetime import datetime
from typing import Optional, Dict, Any, List
from pydantic import BaseModel, Field
from enum import Enum

class NotificationType(str, Enum):
    """Tipos de notificación"""
    ORDER_CREATED = "order_created"
    ORDER_STATUS_CHANGED = "order_status_changed"
    NEW_REVIEW = "new_review"
    SPECIAL_OFFER = "special_offer"
    LOW_STOCK = "low_stock"
    SHIPPING_UPDATE = "shipping_update"
    SYSTEM_ALERT = "system_alert"
    CHAT_MESSAGE = "chat_message"

class PushNotification(BaseModel):
    """Notificación push"""
    id: str
    user_id: str
    title: str
    body: str
    notification_type: NotificationType
    data: Optional[Dict[str, Any]] = None
    is_read: bool = False
    created_at: datetime
    sent_at: Optional[datetime] = None

class PushNotificationCreate(BaseModel):
    """Modelo para crear una notificación push"""
    user_id: str = Field(..., description="ID del usuario")
    title: str = Field(..., description="Título de la notificación")
    body: str = Field(..., description="Cuerpo de la notificación")
    notification_type: NotificationType = Field(..., description="Tipo de notificación")
    data: Optional[Dict[str, Any]] = Field(None, description="Datos adicionales")
    image_url: Optional[str] = Field(None, description="URL de imagen")
    sound: Optional[str] = Field(None, description="Sonido de la notificación")
    badge: Optional[int] = Field(None, description="Número de badge")
    priority: str = Field("high", description="Prioridad de la notificación")
    ttl: Optional[int] = Field(None, description="Tiempo de vida en segundos")

class PushNotificationUpdate(BaseModel):
    """Actualizar notificación push"""
    is_read: Optional[bool] = None
    sent_at: Optional[datetime] = None

class PushNotificationResponse(BaseModel):
    """Modelo de respuesta para notificaciones push"""
    id: str
    user_id: str
    title: str
    body: str
    notification_type: NotificationType
    data: Optional[Dict[str, Any]]
    image_url: Optional[str]
    sound: Optional[str]
    badge: Optional[int]
    priority: str
    ttl: Optional[int]
    sent_at: Optional[datetime]
    delivered_at: Optional[datetime]
    read_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime

class PushNotificationListResponse(BaseModel):
    """Lista de notificaciones push"""
    notifications: List[PushNotificationResponse]
    total_count: int
    unread_count: int

class BulkNotificationCreate(BaseModel):
    """Crear notificaciones en lote"""
    user_ids: List[str]
    title: str
    body: str
    notification_type: str 

class DeviceTokenCreate(BaseModel):
    """Modelo para registrar un token de dispositivo"""
    user_id: str = Field(..., description="ID del usuario")
    fcm_token: str = Field(..., description="Token FCM del dispositivo")
    platform: str = Field(..., description="Plataforma (ios/android)")
    device_id: Optional[str] = Field(None, description="ID único del dispositivo")
    app_version: Optional[str] = Field(None, description="Versión de la app")
    os_version: Optional[str] = Field(None, description="Versión del sistema operativo")
    is_active: bool = Field(True, description="Si el token está activo")

class DeviceTokenResponse(BaseModel):
    """Modelo de respuesta para tokens de dispositivo"""
    id: str
    user_id: str
    fcm_token: str
    platform: str
    device_id: Optional[str]
    app_version: Optional[str]
    os_version: Optional[str]
    is_active: bool
    created_at: datetime
    updated_at: datetime

class NotificationBatchCreate(BaseModel):
    """Modelo para enviar notificaciones en lote"""
    user_ids: list[str] = Field(..., description="Lista de IDs de usuarios")
    title: str = Field(..., description="Título de la notificación")
    body: str = Field(..., description="Cuerpo de la notificación")
    notification_type: NotificationType = Field(..., description="Tipo de notificación")
    data: Optional[Dict[str, Any]] = Field(None, description="Datos adicionales")
    image_url: Optional[str] = Field(None, description="URL de imagen")
    sound: Optional[str] = Field(None, description="Sonido de la notificación")
    badge: Optional[int] = Field(None, description="Número de badge")
    priority: str = Field("high", description="Prioridad de la notificación")
    ttl: Optional[int] = Field(None, description="Tiempo de vida en segundos")

class TopicSubscriptionCreate(BaseModel):
    """Modelo para suscribirse a temas"""
    user_id: str = Field(..., description="ID del usuario")
    topic: str = Field(..., description="Nombre del tema")
    fcm_token: str = Field(..., description="Token FCM del dispositivo")

class NotificationStats(BaseModel):
    """Modelo para estadísticas de notificaciones"""
    total_sent: int
    total_delivered: int
    total_failed: int
    delivery_rate: float
    failure_rate: float
    last_sent_at: Optional[datetime]
    period: str  # daily, weekly, monthly

class NotificationTestRequest(BaseModel):
    """Modelo para probar notificaciones"""
    user_id: str = Field(..., description="ID del usuario")
    title: str = Field(..., description="Título de la notificación")
    body: str = Field(..., description="Cuerpo de la notificación")
    data: Optional[Dict[str, Any]] = Field(None, description="Datos adicionales") 