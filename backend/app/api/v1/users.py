from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.services.auth_service import AuthService
from app.schemas.user import UserUpdate, UserResponse, UserListResponse, PasswordChange
from app.api.deps import get_current_admin_user

router = APIRouter()

@router.get("/me", response_model=UserResponse)
def get_current_user_profile(current_user: dict = Depends(get_current_user)):
    """Obtener perfil del usuario actual"""
    user = AuthService.get_user_by_id(current_user["sub"])
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    return user

@router.put("/me", response_model=dict)
def update_current_user_profile(
    user_data: UserUpdate,
    current_user: dict = Depends(get_current_user)
):
    """Actualizar perfil del usuario actual"""
    # Implementar lógica para actualizar perfil
    return {"message": "Perfil actualizado exitosamente"}

@router.post("/me/change-password", response_model=dict)
def change_password(
    password_data: PasswordChange,
    current_user: dict = Depends(get_current_user)
):
    """Cambiar contraseña del usuario actual"""
    # Implementar lógica para cambiar contraseña
    return {"message": "Contraseña cambiada exitosamente"}

# Endpoints de administración (solo admin)
@router.get("/", response_model=UserListResponse, dependencies=[Depends(get_current_admin_user)])
def get_users(
    search: Optional[str] = Query(None, description="Buscar por nombre o email"),
    role: Optional[str] = Query(None, description="Filtrar por rol"),
    is_active: Optional[bool] = Query(None, description="Filtrar por estado activo"),
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener lista de usuarios (solo admin)"""
    # Implementar lógica para obtener usuarios con filtros
    return UserListResponse(users=[], total=0, page=page, limit=limit)

@router.get("/{user_id}", response_model=UserResponse, dependencies=[Depends(get_current_admin_user)])
def get_user(user_id: str):
    """Obtener usuario por ID (solo admin)"""
    user = AuthService.get_user_by_id(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    return user

@router.put("/{user_id}", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def update_user(user_id: str, user_data: UserUpdate):
    """Actualizar usuario (solo admin)"""
    # Implementar lógica para actualizar usuario
    return {"message": "Usuario actualizado exitosamente"}

@router.delete("/{user_id}", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def deactivate_user(user_id: str):
    """Desactivar usuario (solo admin)"""
    # Implementar lógica para desactivar usuario
    return {"message": "Usuario desactivado exitosamente"}

@router.get("/test")
def test_users():
    """Endpoint de prueba para usuarios"""
    return {"message": "Users router funcionando correctamente"} 