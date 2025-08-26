from fastapi import APIRouter, HTTPException, Query, Depends, WebSocket, WebSocketDisconnect
from typing import List, Optional
from app.services.chat_service import ChatService
from app.services.websocket_service import WebSocketService, manager
from app.models.chat import (
    ChatSessionCreate, ChatSessionUpdate, ChatSessionListResponse,
    ChatMessageCreate, ChatMessageListResponse, ChatStatus, PriorityLevel
)
from app.api.deps import get_current_user, get_current_admin_user

router = APIRouter()

@router.post("/sessions", response_model=dict)
def create_chat_session(
    session_data: ChatSessionCreate,
    current_user: dict = Depends(get_current_user)
):
    """Crear una nueva sesión de chat"""
    # Verificar que el usuario solo puede crear sesiones para sí mismo
    if current_user.get("sub") != session_data.user_id and current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="No puedes crear sesiones para otros usuarios")
    
    result = ChatService.create_chat_session(session_data)
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {
        "message": "Sesión de chat creada exitosamente",
        "session_id": result["session_id"],
        "message_id": result["message_id"]
    }

@router.post("/messages", response_model=dict)
def send_message(
    message_data: ChatMessageCreate,
    current_user: dict = Depends(get_current_user)
):
    """Enviar un mensaje en el chat"""
    # Verificar permisos
    if message_data.sender_type == "agent" and current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Solo los agentes pueden enviar mensajes como agente")
    
    result = ChatService.send_message(message_data)
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {
        "message": "Mensaje enviado exitosamente",
        "message_id": result["message_id"]
    }

@router.get("/sessions/user/{user_id}", response_model=ChatSessionListResponse)
def get_user_sessions(
    user_id: str,
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página"),
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    current_user: dict = Depends(get_current_user)
):
    """Obtener sesiones de chat de un usuario"""
    # Verificar que el usuario solo puede ver sus propias sesiones
    if current_user.get("sub") != user_id and current_user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="No tienes permisos para ver estas sesiones")
    
    return ChatService.get_user_sessions(user_id, page, limit, status)

@router.get("/sessions/agent/{agent_id}", response_model=ChatSessionListResponse)
def get_agent_sessions(
    agent_id: str,
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página"),
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener sesiones asignadas a un agente (solo admin)"""
    return ChatService.get_agent_sessions(agent_id, page, limit, status)

@router.get("/sessions/{session_id}/messages", response_model=ChatMessageListResponse)
def get_session_messages(
    session_id: str,
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(50, ge=1, le=200, description="Elementos por página"),
    current_user: dict = Depends(get_current_user)
):
    """Obtener mensajes de una sesión de chat"""
    # Verificar permisos - el usuario debe ser parte de la sesión o admin
    # Esta verificación se hará en el servicio
    
    result = ChatService.get_session_messages(session_id, page, limit)
    if not result.session_info:
        raise HTTPException(status_code=404, detail="Sesión no encontrada")
    
    # Verificar permisos
    if (current_user.get("sub") != result.session_info.user_id and 
        current_user.get("sub") != result.session_info.agent_id and 
        current_user.get("role") != "admin"):
        raise HTTPException(status_code=403, detail="No tienes permisos para ver esta sesión")
    
    return result

@router.put("/sessions/{session_id}", response_model=dict)
def update_session(
    session_id: str,
    update_data: ChatSessionUpdate,
    current_user: dict = Depends(get_current_user)
):
    """Actualizar sesión de chat"""
    # Verificar permisos - solo el agente asignado o admin puede actualizar
    # Esta verificación se hará en el servicio
    
    result = ChatService.update_session(session_id, update_data)
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {"message": result["message"]}

@router.put("/sessions/{session_id}/read", response_model=dict)
def mark_messages_as_read(
    session_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Marcar mensajes como leídos"""
    result = ChatService.mark_messages_as_read(session_id, current_user.get("sub"))
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {"message": result["message"]}

# Endpoints de prueba para desarrollo
@router.get("/test")
def test_chat():
    """Test del router de chat"""
    return {"message": "Chat router funcionando correctamente"}

@router.post("/test-session", response_model=dict)
def test_create_session(
    user_id: str = Query(..., description="ID del usuario"),
    subject: str = Query(..., description="Asunto del chat"),
    category: str = Query(..., description="Categoría"),
    initial_message: str = Query(..., description="Mensaje inicial"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Test de creación de sesión de chat"""
    session_data = ChatSessionCreate(
        user_id=user_id,
        subject=subject,
        category=category,
        priority=PriorityLevel.MEDIUM,
        initial_message=initial_message
    )
    
    result = ChatService.create_chat_session(session_data)
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {
        "message": "Sesión de chat creada para pruebas",
        "session_id": result["session_id"]
    }

@router.post("/test-message", response_model=dict)
def test_send_message(
    session_id: str = Query(..., description="ID de la sesión"),
    sender_id: str = Query(..., description="ID del remitente"),
    sender_type: str = Query(..., description="Tipo de remitente (user/agent)"),
    content: str = Query(..., description="Contenido del mensaje"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Test de envío de mensaje"""
    message_data = ChatMessageCreate(
        session_id=session_id,
        sender_id=sender_id,
        sender_type=sender_type,
        content=content
    )
    
    result = ChatService.send_message(message_data)
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {
        "message": "Mensaje enviado para pruebas",
        "message_id": result["message_id"]
    }

@router.post("/test-agent-response", response_model=dict)
def test_agent_response(
    session_id: str = Query(..., description="ID de la sesión"),
    agent_id: str = Query(..., description="ID del agente"),
    content: str = Query(..., description="Respuesta del agente"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Test de respuesta de agente"""
    # Primero asignar agente a la sesión
    update_result = ChatService.update_session(session_id, ChatSessionUpdate(
        agent_id=agent_id,
        status=ChatStatus.IN_PROGRESS
    ))
    
    if not update_result["success"]:
        raise HTTPException(status_code=400, detail=update_result["error"])
    
    # Enviar mensaje del agente
    message_data = ChatMessageCreate(
        session_id=session_id,
        sender_id=agent_id,
        sender_type="agent",
        content=content
    )
    
    result = ChatService.send_message(message_data)
    if not result["success"]:
        raise HTTPException(status_code=400, detail=result["error"])
    
    return {
        "message": "Respuesta de agente enviada",
        "message_id": result["message_id"]
    }

# WebSocket endpoints para chat en tiempo real
@router.websocket("/ws/{session_id}")
async def websocket_chat_endpoint(
    websocket: WebSocket,
    session_id: str,
    user_id: str = Query(..., description="ID del usuario"),
    token: str = Query(..., description="Token de autenticación")
):
    """Endpoint WebSocket para chat en tiempo real"""
    try:
        # Aquí se podría validar el token JWT
        # Por ahora, asumimos que el token es válido
        
        await WebSocketService.handle_chat_websocket(websocket, user_id, session_id)
        
    except WebSocketDisconnect:
        print(f"❌ WebSocket desconectado para sesión {session_id}")
    except Exception as e:
        print(f"❌ Error en WebSocket endpoint: {e}")

@router.post("/ws/send-agent-message")
async def send_agent_message_ws(
    session_id: str = Query(..., description="ID de la sesión"),
    agent_id: str = Query(..., description="ID del agente"),
    content: str = Query(..., description="Contenido del mensaje"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Enviar mensaje de agente a través de WebSocket"""
    success = await WebSocketService.send_agent_message(session_id, agent_id, content)
    if success:
        return {"message": "Mensaje de agente enviado por WebSocket"}
    else:
        raise HTTPException(status_code=400, detail="Error enviando mensaje de agente")

@router.post("/ws/send-system-message")
async def send_system_message_ws(
    session_id: str = Query(..., description="ID de la sesión"),
    message: str = Query(..., description="Mensaje del sistema"),
    message_type: str = Query("info", description="Tipo de mensaje"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Enviar mensaje del sistema a través de WebSocket"""
    success = await WebSocketService.send_system_message(session_id, message, message_type)
    if success:
        return {"message": "Mensaje del sistema enviado por WebSocket"}
    else:
        raise HTTPException(status_code=400, detail="Error enviando mensaje del sistema")

@router.post("/ws/notify-status-change")
async def notify_status_change_ws(
    session_id: str = Query(..., description="ID de la sesión"),
    status: str = Query(..., description="Nuevo estado"),
    agent_id: Optional[str] = Query(None, description="ID del agente"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Notificar cambio de estado de sesión a través de WebSocket"""
    success = await WebSocketService.notify_session_status_change(session_id, status, agent_id)
    if success:
        return {"message": "Notificación de cambio de estado enviada por WebSocket"}
    else:
        raise HTTPException(status_code=400, detail="Error enviando notificación de estado")

@router.get("/ws/connections")
async def get_websocket_connections(
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener información de conexiones WebSocket activas (solo admin)"""
    active_connections = len(manager.active_connections)
    chat_sessions = len(manager.chat_connections)
    connected_users = list(manager.active_connections.keys())
    
    return {
        "active_connections": active_connections,
        "chat_sessions": chat_sessions,
        "connected_users": connected_users,
        "session_connections": list(manager.chat_connections.keys())
    }

@router.get("/test-session-info/{session_id}")
async def test_session_info(
    session_id: str,
    current_user: dict = Depends(get_current_admin_user)
):
    """Test para obtener información de sesión"""
    session_info = ChatService.get_session(session_id)
    return {
        "session_id": session_id,
        "session_info": session_info,
        "found": session_info is not None
    } 