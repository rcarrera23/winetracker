from datetime import datetime
from typing import Optional, List, Dict, Any
from pydantic import BaseModel
from enum import Enum

class MessageType(str, Enum):
    """Tipos de mensaje en el chat"""
    TEXT = "text"
    IMAGE = "image"
    FILE = "file"
    SYSTEM = "system"

class ChatStatus(str, Enum):
    """Estados del chat"""
    OPEN = "open"
    WAITING = "waiting"
    IN_PROGRESS = "in_progress"
    RESOLVED = "resolved"
    CLOSED = "closed"

class PriorityLevel(str, Enum):
    """Niveles de prioridad"""
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    URGENT = "urgent"

class ChatSession(BaseModel):
    """Sesión de chat"""
    id: str
    user_id: str
    agent_id: Optional[str] = None
    status: ChatStatus
    priority: PriorityLevel = PriorityLevel.MEDIUM
    subject: str
    category: str
    created_at: datetime
    updated_at: datetime
    resolved_at: Optional[datetime] = None
    rating: Optional[int] = None
    notes: Optional[str] = None

class ChatMessage(BaseModel):
    """Mensaje del chat"""
    id: str
    session_id: str
    sender_id: str
    sender_type: str  # "user", "agent", "system"
    message_type: MessageType
    content: str
    metadata: Optional[Dict[str, Any]] = None
    created_at: datetime
    read_at: Optional[datetime] = None

class ChatSessionCreate(BaseModel):
    """Crear sesión de chat"""
    user_id: str
    subject: str
    category: str
    priority: PriorityLevel = PriorityLevel.MEDIUM
    initial_message: str

class ChatMessageCreate(BaseModel):
    """Crear mensaje de chat"""
    session_id: str
    sender_id: str
    sender_type: str
    message_type: MessageType = MessageType.TEXT
    content: str
    metadata: Optional[Dict[str, Any]] = None

class ChatSessionUpdate(BaseModel):
    """Actualizar sesión de chat"""
    status: Optional[ChatStatus] = None
    agent_id: Optional[str] = None
    priority: Optional[PriorityLevel] = None
    notes: Optional[str] = None
    rating: Optional[int] = None

class ChatSessionResponse(BaseModel):
    """Respuesta de sesión de chat"""
    id: str
    user_id: str
    agent_id: Optional[str]
    status: ChatStatus
    priority: PriorityLevel
    subject: str
    category: str
    created_at: datetime
    updated_at: datetime
    resolved_at: Optional[datetime]
    rating: Optional[int]
    notes: Optional[str]
    message_count: int
    unread_count: int

class ChatMessageResponse(BaseModel):
    """Respuesta de mensaje de chat"""
    id: str
    session_id: str
    sender_id: str
    sender_type: str
    message_type: MessageType
    content: str
    metadata: Optional[Dict[str, Any]]
    created_at: datetime
    read_at: Optional[datetime]

class ChatSessionListResponse(BaseModel):
    """Lista de sesiones de chat"""
    sessions: List[ChatSessionResponse]
    total_count: int
    open_count: int
    waiting_count: int

class ChatMessageListResponse(BaseModel):
    """Lista de mensajes de chat"""
    messages: List[ChatMessageResponse]
    total_count: int
    session_info: ChatSessionResponse 