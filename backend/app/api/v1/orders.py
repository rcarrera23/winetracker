from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.core.database import get_db_connection
from app.services.order_service import OrderService
from app.schemas.order import OrderCreate, OrderUpdate, OrderResponse, OrderListResponse, CartItemCreate, CartResponse, OrderUpdateStatus
from app.api.deps import get_current_admin_user

router = APIRouter()

print("🔍 Debug - Router de orders cargado correctamente")
print("🔍 Debug - Endpoints definidos:")
print("🔍 Debug - POST /checkout definido en línea 43")
print("🔍 Debug - GET / definido en línea 18")
print("🔍 Debug - GET /{order_id} definido en línea 108")

@router.get("/", response_model=OrderListResponse)
def get_user_orders(
    current_user: dict = Depends(get_current_user),
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener pedidos del usuario actual o todos los pedidos si es admin"""
    
    # Si es admin, obtener todos los pedidos
    if current_user.get("role") == "admin":
        result = OrderService.get_all_orders(page, limit)
    else:
        # Si es usuario normal, obtener solo sus pedidos
        result = OrderService.get_user_orders(current_user["sub"], page, limit)
    
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    response = OrderListResponse(
        orders=result["orders"],
        total=result["total"],
        page=result["page"],
        limit=result["limit"]
    )
    
    return response

@router.post("/checkout")
def create_order_with_details(
    order_data: dict,
    current_user: dict = Depends(get_current_user)
):
    """Crear un nuevo pedido con detalles completos (checkout)"""
    print("🚨 DEBUG - FUNCIÓN create_order_with_details INICIADA")
    try:
        print(f"🔍 create_order_with_details - Iniciando checkout para usuario: {current_user['sub']}")
        print(f"🔍 create_order_with_details - Datos recibidos: {order_data}")
        
        # Extraer datos del checkout
        shipping_address = order_data.get('shipping_address', {})
        billing_address = order_data.get('billing_address', {})
        payment_method = order_data.get('payment_method', 'credit_card')
        notes = order_data.get('notes', '')
        coupon_code = order_data.get('coupon_code')
        applied_coupon = order_data.get('applied_coupon')
        
        # Convertir direcciones dict a JSON string para PostgreSQL
        import json
        if isinstance(shipping_address, dict):
            shipping_address = json.dumps(shipping_address)
        else:
            shipping_address = str(shipping_address)
            
        if isinstance(billing_address, dict):
            billing_address = json.dumps(billing_address)
        else:
            billing_address = str(billing_address)
        
        # Obtener items del carrito
        cart_result = OrderService.get_cart_items(current_user["sub"])
        if not cart_result["success"]:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=cart_result["error"]
            )
        
        if not cart_result["items"]:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El carrito está vacío"
            )
        
        # Crear pedido usando el servicio existente
        order_create_data = OrderCreate(
            shipping_address=shipping_address,
            billing_address=billing_address,
            payment_method=payment_method,
            notes=notes or ""
        )
        
        result = OrderService.create_order(
            current_user["sub"], 
            order_create_data, 
            cart_result["items"]
        )
        
        if not result["success"]:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=result["error"]
            )
        
        print(f"✅ create_order_with_details - Pedido creado exitosamente: {result['order_id']}")
        
        return {
            "message": "Pedido creado exitosamente",
            "order_id": result["order_id"],
            "order_number": result["order_number"],
            "total_amount": result["total_amount"],
            "coupon_applied": coupon_code is not None,
            "discount_amount": applied_coupon.get('discount_amount', 0.0) if applied_coupon else 0.0
        }
        
    except HTTPException:
        # Re-lanzar HTTPExceptions
        raise
    except Exception as e:
        print(f"❌ create_order_with_details - Error interno: {e}")
        import traceback
        traceback.print_exc()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno del servidor: {str(e)}"
        )

@router.post("/checkout-test")
def checkout_test_endpoint(
    order_data: dict,
    current_user: dict = Depends(get_current_user)
):
    """Endpoint de prueba para verificar que /checkout funciona"""
    print("🚨 DEBUG - FUNCIÓN checkout_test_endpoint INICIADA")
    return {
        "message": "Endpoint de prueba funcionando",
        "user_id": current_user["sub"],
        "data_received": order_data
    }

@router.get("/test-endpoint")
def test_endpoint():
    """Endpoint de prueba para verificar que el router funciona"""
    return {"message": "Router de orders funcionando correctamente"}

@router.get("/{order_id}", response_model=OrderResponse)
def get_order(order_id: str, current_user: dict = Depends(get_current_user)):
    """Obtener pedido por ID"""
    order = OrderService.get_order_by_id(order_id)
    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Pedido no encontrado"
        )
    
    # Verificar que el pedido pertenece al usuario (a menos que sea admin)
    if order["user_id"] != current_user["sub"] and current_user["role"] != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para ver este pedido"
        )
    
    return order

@router.post("/", response_model=dict)
def create_order(
    order_data: OrderCreate,
    current_user: dict = Depends(get_current_user)
):
    """Crear un nuevo pedido"""
    # Obtener items del carrito
    cart_result = OrderService.get_cart_items(current_user["sub"])
    if not cart_result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=cart_result["error"]
        )
    
    if not cart_result["items"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El carrito está vacío"
        )
    
    # Crear pedido
    result = OrderService.create_order(current_user["sub"], order_data, cart_result["items"])
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    
    return {
        "message": "Pedido creado exitosamente",
        "order_id": result["order_id"],
        "order_number": result["order_number"],
        "total_amount": result["total_amount"]
    }

@router.put("/{order_id}/status", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def update_order_status(order_id: str, status_update: OrderUpdateStatus):
    """Actualizar estado del pedido (solo admin)"""
    result = OrderService.update_order_status(order_id, status_update.status)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Estado del pedido actualizado"}

# Endpoints del carrito
@router.get("/cart/", response_model=CartResponse)
def get_cart(current_user: dict = Depends(get_current_user)):
    """Obtener items del carrito"""
    result = OrderService.get_cart_items(current_user["sub"])
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return CartResponse(
        items=result["items"],
        total_items=result["total_items"],
        total_amount=result["total_amount"]
    )

@router.post("/cart/add", response_model=dict)
def add_to_cart(
    item_data: CartItemCreate,
    current_user: dict = Depends(get_current_user)
):
    """Agregar item al carrito"""
    result = OrderService.add_to_cart(
        current_user["sub"], 
        item_data.wine_id, 
        item_data.quantity
    )
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Item agregado al carrito"}

@router.put("/cart/{item_id}", response_model=dict)
def update_cart_item(
    item_id: str,
    quantity: int = Query(..., description="Nueva cantidad"),
    current_user: dict = Depends(get_current_user)
):
    """Actualizar cantidad de item en carrito"""
    print(f"🔍 Debug - Endpoint llamado: item_id={item_id}, quantity={quantity}, user_id={current_user['sub']}")
    result = OrderService.update_cart_item_quantity(
        current_user["sub"], 
        item_id, 
        quantity
    )
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Cantidad actualizada"}

@router.delete("/cart/{item_id}", response_model=dict)
def remove_from_cart(
    item_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Remover item del carrito"""
    result = OrderService.remove_from_cart(
        current_user["sub"], 
        item_id
    )
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Item removido del carrito"}

@router.delete("/cart/", response_model=dict)
def clear_cart(current_user: dict = Depends(get_current_user)):
    """Vaciar carrito"""
    result = OrderService.clear_cart(current_user["sub"])
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Carrito vaciado"}