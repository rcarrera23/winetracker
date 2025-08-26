from fastapi import APIRouter, HTTPException, Depends, status
from fastapi.security import HTTPBearer
from app.core.security import get_current_user, verify_token
from app.services.auth_service import AuthService
from app.schemas.auth import UserLogin, UserRegister, TokenResponse, RefreshTokenRequest, PasswordResetRequest, PasswordResetConfirm

router = APIRouter()
security = HTTPBearer()

@router.post("/register", response_model=dict)
def register_user(user_data: UserRegister):
    """Registrar un nuevo usuario"""
    result = AuthService.register_user(user_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Usuario registrado exitosamente", "user_id": result["user_id"]}

@router.post("/login", response_model=TokenResponse)
def login_user(login_data: UserLogin):
    """Iniciar sesión de usuario"""
    result = AuthService.authenticate_user(login_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=result["error"],
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    return TokenResponse(
        access_token=result["access_token"],
        refresh_token=result["refresh_token"],
        token_type=result["token_type"],
        expires_in=1800  # 30 minutos
    )

@router.post("/refresh", response_model=TokenResponse)
def refresh_token(refresh_data: RefreshTokenRequest):
    """Refrescar token de acceso"""
    payload = verify_token(refresh_data.refresh_token)
    if not payload or payload.get("type") != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token de refresco inválido"
        )
    
    # Obtener usuario y generar nuevos tokens
    user = AuthService.get_user_by_id(payload["sub"])
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Usuario no encontrado"
        )
    
    from app.core.security import create_access_token, create_refresh_token
    
    access_token = create_access_token({
        "sub": user["id"],
        "email": user["email"],
        "role": user["role"]
    })
    
    refresh_token = create_refresh_token({
        "sub": user["id"],
        "email": user["email"],
        "role": user["role"]
    })
    
    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        token_type="bearer",
        expires_in=1800
    )

@router.get("/me")
def get_current_user_info(current_user: dict = Depends(get_current_user)):
    """Obtener información del usuario actual"""
    user = AuthService.get_user_by_id(current_user["sub"])
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado"
        )
    return {"user": user}

@router.post("/password-reset-request")
def request_password_reset(reset_data: PasswordResetRequest):
    """Solicitar restablecimiento de contraseña"""
    # Aquí se implementaría la lógica para enviar email de reset
    return {"message": "Si el email existe, se enviará un enlace de restablecimiento"}

@router.post("/password-reset-confirm")
def confirm_password_reset(reset_data: PasswordResetConfirm):
    """Confirmar restablecimiento de contraseña"""
    # Aquí se implementaría la lógica para cambiar la contraseña
    return {"message": "Contraseña actualizada correctamente"}

@router.get("/test")
def test_auth():
    """Endpoint de prueba para autenticación"""
    return {"message": "Auth router funcionando correctamente"} 