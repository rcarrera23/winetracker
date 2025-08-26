from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.services.notification_service import NotificationService
from app.schemas.notification import (
    NotificationResponse, NotificationListResponse, NotificationUpdate,
    EmailTemplateCreate, EmailTemplateUpdate, EmailTemplateResponse, EmailLogListResponse
)
from app.api.deps import get_current_admin_user

router = APIRouter()

@router.get("/", response_model=NotificationListResponse)
def get_user_notifications(
    current_user: dict = Depends(get_current_user),
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener notificaciones del usuario actual"""
    result = NotificationService.get_user_notifications(current_user["sub"], page, limit)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return NotificationListResponse(
        notifications=result["notifications"],
        total=result["total"],
        unread_count=result["unread_count"],
        page=result["page"],
        limit=result["limit"]
    )

@router.put("/{notification_id}/read", response_model=dict)
def mark_notification_as_read(
    notification_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Marcar notificación como leída"""
    result = NotificationService.mark_notification_as_read(notification_id, current_user["sub"])
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Notificación marcada como leída"}

@router.put("/read-all", response_model=dict)
def mark_all_notifications_as_read(current_user: dict = Depends(get_current_user)):
    """Marcar todas las notificaciones como leídas"""
    result = NotificationService.mark_all_notifications_as_read(current_user["sub"])
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    return {"message": f"{result['updated_count']} notificaciones marcadas como leídas"}

@router.get("/unread-count", response_model=dict)
def get_unread_count(current_user: dict = Depends(get_current_user)):
    """Obtener cantidad de notificaciones no leídas"""
    result = NotificationService.get_user_notifications(current_user["sub"], 1, 1)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    return {"unread_count": result["unread_count"]}

# Endpoints de plantillas de email (solo admin)
@router.post("/email-templates/", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def create_email_template(template_data: EmailTemplateCreate):
    """Crear una nueva plantilla de email (solo admin)"""
    result = NotificationService.create_email_template(template_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Plantilla creada exitosamente", "template_id": result["template_id"]}

@router.get("/email-templates/", response_model=List[EmailTemplateResponse], dependencies=[Depends(get_current_admin_user)])
def get_email_templates():
    """Obtener plantillas de email (solo admin)"""
    # Implementar lógica para obtener plantillas
    return []

@router.put("/email-templates/{template_id}", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def update_email_template(template_id: str, template_data: EmailTemplateUpdate):
    """Actualizar plantilla de email (solo admin)"""
    # Implementar lógica para actualizar plantilla
    return {"message": "Plantilla actualizada exitosamente"}

# Endpoints de logs de email (solo admin)
@router.get("/email-logs/", response_model=EmailLogListResponse, dependencies=[Depends(get_current_admin_user)])
def get_email_logs(
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener logs de emails (solo admin)"""
    result = NotificationService.get_email_logs(page, limit)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return EmailLogListResponse(
        email_logs=result["email_logs"],
        total=result["total"],
        page=result["page"],
        limit=result["limit"]
    )

@router.get("/test")
def test_notifications():
    """Endpoint de prueba para notificaciones"""
    return {"message": "Notifications router funcionando correctamente"} 