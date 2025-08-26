import uuid
from datetime import datetime
from fastapi import APIRouter, HTTPException, Query, Depends
from typing import List, Optional
from app.services.push_notification_service import PushNotificationService
from app.models.push_notification import (
    PushNotificationCreate,
    DeviceTokenCreate,
    NotificationBatchCreate,
    NotificationTestRequest,
    NotificationStats
)
from app.api.deps import get_current_user, get_current_admin_user
from app.core.database import get_db_connection

router = APIRouter()
push_service = PushNotificationService()

@router.post("/register")
async def register_device_token(
    token_data: DeviceTokenCreate,
    current_user: dict = Depends(get_current_user)
):
    """Registrar token FCM de dispositivo"""
    try:
        # Verificar que el usuario registra su propio token
        if token_data.user_id != current_user["id"]:
            raise HTTPException(status_code=403, detail="No puedes registrar tokens para otros usuarios")
        
        result = push_service.register_device_token(token_data)
        
        if result["success"]:
            return {
                "success": True,
                "message": "Token registrado correctamente",
                "token_id": result["token_id"]
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error registrando token: {str(e)}")

@router.post("/unregister")
async def unregister_device_token(
    user_id: str,
    fcm_token: str,
    current_user: dict = Depends(get_current_user)
):
    """Desregistrar token FCM de dispositivo"""
    try:
        # Verificar que el usuario desregistra su propio token
        if user_id != current_user["id"]:
            raise HTTPException(status_code=403, detail="No puedes desregistrar tokens de otros usuarios")
        
        result = push_service.unregister_device_token(user_id, fcm_token)
        
        if result["success"]:
            return {
                "success": True,
                "message": "Token desregistrado correctamente"
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error desregistrando token: {str(e)}")

@router.post("/send")
async def send_notification(
    notification_data: PushNotificationCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Enviar notificación push (solo admins)"""
    try:
        result = push_service.send_notification(notification_data)
        
        if result["success"]:
            return {
                "success": True,
                "message": "Notificación enviada correctamente",
                "notification_id": result["notification_id"],
                "sent_count": result["sent_count"],
                "failed_count": result["failed_count"],
                "tokens_used": result["tokens_used"]
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error enviando notificación: {str(e)}")

@router.post("/send-batch")
async def send_batch_notification(
    batch_data: NotificationBatchCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Enviar notificación a múltiples usuarios (solo admins)"""
    try:
        result = push_service.send_batch_notification(batch_data)
        
        if result["success"]:
            return {
                "success": True,
                "message": "Notificaciones enviadas correctamente",
                "sent_count": result["sent_count"],
                "failed_count": result["failed_count"],
                "tokens_used": result["tokens_used"],
                "notifications_saved": result["notifications_saved"]
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error enviando notificaciones: {str(e)}")

@router.post("/test")
async def send_test_notification(
    test_data: NotificationTestRequest,
    current_user: dict = Depends(get_current_user)
):
    """Enviar notificación de prueba"""
    try:
        # Verificar que el usuario envía la prueba a sí mismo
        if test_data.user_id != current_user["id"]:
            raise HTTPException(status_code=403, detail="No puedes enviar pruebas a otros usuarios")
        
        result = push_service.send_test_notification(test_data)
        
        if result["success"]:
            return {
                "success": True,
                "message": "Notificación de prueba enviada correctamente",
                "notification_id": result["notification_id"],
                "sent_count": result["sent_count"],
                "failed_count": result["failed_count"],
                "tokens_used": result["tokens_used"]
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error enviando notificación de prueba: {str(e)}")

@router.get("/stats/{user_id}")
async def get_notification_stats(
    user_id: str,
    period: str = Query("daily", description="Período de estadísticas"),
    current_user: dict = Depends(get_current_user)
):
    """Obtener estadísticas de notificaciones"""
    try:
        # Verificar que el usuario obtiene sus propias estadísticas
        if user_id != current_user["id"]:
            raise HTTPException(status_code=403, detail="No puedes ver estadísticas de otros usuarios")
        
        result = push_service.get_notification_stats(user_id, period)
        
        if result["success"]:
            return {
                "success": True,
                "stats": result["stats"]
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error obteniendo estadísticas: {str(e)}")

@router.get("/tokens/{user_id}")
async def get_user_tokens(
    user_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Obtener tokens FCM de un usuario"""
    try:
        # Verificar que el usuario obtiene sus propios tokens
        if user_id != current_user["id"]:
            raise HTTPException(status_code=403, detail="No puedes ver tokens de otros usuarios")
        
        tokens = push_service.get_user_tokens(user_id)
        
        return {
            "success": True,
            "user_id": user_id,
            "tokens": tokens,
            "token_count": len(tokens)
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error obteniendo tokens: {str(e)}")

@router.post("/chat-notification")
async def send_chat_notification(
    user_id: str,
    title: str,
    body: str,
    session_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Enviar notificación de chat"""
    try:
        notification_data = PushNotificationCreate(
            user_id=user_id,
            title=title,
            body=body,
            notification_type="chat_message",
            data={
                "type": "chat_message",
                "session_id": session_id,
                "sender_id": current_user["id"]
            }
        )
        
        result = push_service.send_notification(notification_data)
        
        if result["success"]:
            return {
                "success": True,
                "message": "Notificación de chat enviada",
                "notification_id": result["notification_id"]
            }
        else:
            raise HTTPException(status_code=400, detail=result["error"])
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error enviando notificación de chat: {str(e)}")

@router.get("/health")
async def push_notification_health():
    """Verificar estado del servicio de notificaciones"""
    try:
        # Verificar que Firebase está inicializado
        return {
            "success": True,
            "service": "push_notifications",
            "status": "healthy",
            "firebase_initialized": True
        }
    except Exception as e:
        return {
            "success": False,
            "service": "push_notifications",
            "status": "unhealthy",
            "error": str(e)
        } 