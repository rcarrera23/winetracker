from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List, Any
from app.core.security import get_current_user
from app.services.discount_service import DiscountService
from app.schemas.discount import (
    CouponCreate, CouponUpdate, CouponResponse, CouponValidation, CouponValidationResponse,
    PromotionCreate, PromotionUpdate, PromotionResponse, DiscountCalculation
)
from app.api.deps import get_current_admin_user

router = APIRouter()

# 🚨 RUTAS DE VALIDACIÓN PRIMERO (para evitar conflictos de routing)
@router.post("/coupons/validate-public")
def validate_coupon_public(
    coupon_data: CouponValidation
):
    """Validar cupón sin autenticación (para usuarios finales en checkout)"""
    try:
        print(f"🔍 validate_coupon_public - Validando cupón: {coupon_data.code}")
        print(f"🔍 validate_coupon_public - Monto de orden: {coupon_data.order_amount} (tipo: {type(coupon_data.order_amount)})")
        
        # Convertir order_amount a float antes de pasarlo al servicio
        order_amount = float(coupon_data.order_amount)
        print(f"🔍 validate_coupon_public - order_amount convertido: {order_amount}")
        
        result = DiscountService.validate_coupon_public(
            coupon_data.code, 
            order_amount
        )
        
        print(f"🔍 validate_coupon_public - Resultado: {result}")
        return result
        
    except Exception as e:
        print(f"❌ validate_coupon_public - Error: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno: {str(e)}"
        )

@router.post("/coupons/validate")
def validate_coupon(
    coupon_data: CouponValidation,
    current_user: dict = Depends(get_current_admin_user)
):
    """Validar un cupón"""
    result = DiscountService.validate_coupon(
        coupon_data.code, 
        coupon_data.order_amount, 
        current_user["sub"]
    )
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    
    return CouponValidationResponse(
        is_valid=result["is_valid"],
        discount_amount=result["discount_amount"],
        final_amount=result["final_amount"],
        message=result["message"],
        coupon=result.get("coupon")
    )

# Endpoints generales (sin parámetros)
@router.get("/coupons/", response_model=dict)
def get_coupons(
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener lista de cupones con paginación"""
    try:
        print(f"🔍 get_coupons endpoint - Iniciando con page={page}, limit={limit}")
        print(f"🔍 get_coupons endpoint - Usuario autenticado: {current_user}")
        
        result = DiscountService.get_coupons(page=page, limit=limit)
        print(f"🔍 get_coupons endpoint - Resultado del servicio: {result}")
        
        return result
    except Exception as e:
        print(f"❌ get_coupons endpoint - Error: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno: {str(e)}"
        )

@router.post("/coupons/", response_model=dict)
def create_coupon(
    coupon_data: CouponCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Crear un nuevo cupón (solo admin)"""
    result = DiscountService.create_coupon(coupon_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Cupón creado exitosamente", "coupon_id": result["coupon_id"]}

# Endpoints específicos después (con parámetros)
@router.get("/coupons/{coupon_id}", response_model=CouponResponse)
def get_coupon(
    coupon_id: str,
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener cupón por ID (solo admin)"""
    coupon = DiscountService.get_coupon_by_id(coupon_id)
    if not coupon:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Cupón no encontrado"
        )
    return coupon

@router.put("/coupons/{coupon_id}", response_model=dict)
def update_coupon(
    coupon_id: str, 
    coupon_data: CouponUpdate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Actualizar cupón (solo admin)"""
    result = DiscountService.update_coupon(coupon_id, coupon_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return result

@router.delete("/coupons/{coupon_id}", response_model=dict)
def delete_coupon(
    coupon_id: str,
    current_user: dict = Depends(get_current_admin_user)
):
    """Eliminar cupón (solo admin)"""
    result = DiscountService.delete_coupon(coupon_id)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return result

# Endpoints de promociones
@router.get("/promotions/", response_model=List[PromotionResponse])
def get_promotions():
    """Obtener promociones activas"""
    result = DiscountService.get_active_promotions()
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    return result["promotions"]

@router.post("/promotions/", response_model=dict)
def create_promotion(
    promotion_data: PromotionCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Crear una nueva promoción (solo admin)"""
    result = DiscountService.create_promotion(promotion_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Promoción creada exitosamente", "promotion_id": result["promotion_id"]}

@router.put("/promotions/{promotion_id}", response_model=dict)
def update_promotion(
    promotion_id: str, 
    promotion_data: PromotionUpdate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Actualizar promoción (solo admin)"""
    # Implementar lógica para actualizar promoción
    return {"message": "Promoción actualizada exitosamente"}

@router.get("/promotions/{promotion_id}", response_model=PromotionResponse)
def get_promotion(promotion_id: str):
    """Obtener promoción por ID"""
    # Implementar lógica para obtener promoción
    return {}

# Endpoints de cálculo de descuentos
@router.post("/calculate", response_model=DiscountCalculation)
def calculate_discounts(
    order_items: List[dict],
    coupon_code: Optional[str] = None
):
    """Calcular descuentos para un pedido"""
    result = DiscountService.calculate_order_discounts(order_items, coupon_code)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return DiscountCalculation(
        order_amount=result["original_amount"],
        coupon_code=coupon_code,
        applied_discounts=result["applied_discounts"],
        final_amount=result["final_amount"],
        total_discount=result["total_discount"]
    )

@router.get("/test")
def test_discounts():
    """Endpoint de prueba para descuentos"""
    return {"message": "Discounts router funcionando correctamente"}

@router.get("/test-auth-simple")
def test_auth_simple():
    """Endpoint de prueba simple para autenticación"""
    return {"message": "Auth test endpoint funcionando", "timestamp": "2025-08-12"}

@router.get("/test-auth")
def test_auth():
    """Endpoint de prueba para autenticación"""
    from app.core.security import verify_token
    return {"message": "Auth test endpoint funcionando"}

@router.get("/test-token")
def test_token_validation(token: str):
    """Endpoint de prueba para validación de token"""
    print(f"🔐 test-token - Token recibido: {token[:20]}...")
    from app.core.security import verify_token
    result = verify_token(token)
    if result:
        return {"valid": True, "payload": result}
    else:
        return {"valid": False, "error": "Token inválido"} 