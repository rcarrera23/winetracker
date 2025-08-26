from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from app.core.security import get_current_user, verify_token
from app.services.auth_service import AuthService
from typing import Optional

security = HTTPBearer()

def get_current_user_dependency(credentials: HTTPAuthorizationCredentials = Depends(security)):
    """Dependencia para obtener usuario actual"""
    return get_current_user(credentials)

def get_current_admin_user(current_user: dict = Depends(get_current_user)):
    """Dependencia para verificar que el usuario es admin"""
    print(f"🔐 get_current_admin_user - Usuario recibido: {current_user}")
    if current_user.get("role") != "admin":
        print(f"❌ get_current_admin_user - Usuario no es admin: {current_user.get('role')}")
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Acceso denegado. Se requieren permisos de administrador."
        )
    print(f"✅ get_current_admin_user - Usuario es admin: {current_user.get('role')}")
    return current_user

def get_current_active_user(current_user: dict = Depends(get_current_user)):
    """Dependencia para verificar que el usuario está activo"""
    if not current_user.get("is_active", True):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Usuario inactivo"
        )
    return current_user

def verify_token_dependency(token: str):
    """Dependencia para verificar token"""
    payload = verify_token(token)
    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token inválido",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return payload

def get_user_by_id(user_id: str):
    """Dependencia para obtener usuario por ID"""
    user = AuthService.get_user_by_id(user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    return user 