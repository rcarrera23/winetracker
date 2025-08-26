from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional
from datetime import datetime, date
from app.core.security import get_current_user
from app.services.inventory_service import InventoryService

router = APIRouter()

print("🔍 Debug - Router de inventario cargado correctamente")

@router.get("/overview")
def get_inventory_overview(current_user: dict = Depends(get_current_user)):
    """Obtener vista general del inventario"""
    try:
        print(f"🔍 get_inventory_overview - Usuario: {current_user['sub']}")
        result = InventoryService.get_inventory_overview()
        
        if not result["success"]:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=result["error"]
            )
        
        return result["overview"]
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error en get_inventory_overview: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno del servidor: {str(e)}"
        )

@router.get("/stock-movements")
def get_stock_movements(
    wine_id: Optional[str] = Query(None, description="ID del vino"),
    start_date: Optional[date] = Query(None, description="Fecha de inicio"),
    end_date: Optional[date] = Query(None, description="Fecha de fin"),
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(50, ge=1, le=100, description="Elementos por página"),
    current_user: dict = Depends(get_current_user)
):
    """Obtener movimientos de stock con filtros y paginación"""
    try:
        print(f"🔍 get_stock_movements - Usuario: {current_user['sub']}")
        
        # Convertir fechas si se proporcionan
        start_datetime = None
        end_datetime = None
        
        if start_date:
            start_datetime = datetime.combine(start_date, datetime.min.time())
        if end_date:
            end_datetime = datetime.combine(end_date, datetime.max.time())
        
        result = InventoryService.get_stock_movements(
            wine_id=wine_id,
            start_date=start_datetime,
            end_date=end_datetime,
            page=page,
            limit=limit
        )
        
        if not result["success"]:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=result["error"]
            )
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error en get_stock_movements: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno del servidor: {str(e)}"
        )

@router.post("/adjust-stock")
def adjust_stock(
    wine_id: str,
    quantity_change: int,
    movement_type: str,
    reason: str,
    reference_id: Optional[str] = None,
    notes: Optional[str] = None,
    current_user: dict = Depends(get_current_user)
):
    """Ajustar stock de un producto"""
    try:
        print(f"🔍 adjust_stock - Usuario: {current_user['sub']}, Vino: {wine_id}, Cambio: {quantity_change}")
        
        # Validar tipo de movimiento
        valid_types = ['sale', 'purchase', 'adjustment', 'return', 'damage', 'transfer']
        if movement_type not in valid_types:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Tipo de movimiento inválido. Debe ser uno de: {valid_types}"
            )
        
        result = InventoryService.adjust_stock(
            wine_id=wine_id,
            quantity_change=quantity_change,
            movement_type=movement_type,
            reason=reason,
            user_id=current_user["sub"],
            reference_id=reference_id,
            notes=notes
        )
        
        if not result["success"]:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=result["error"]
            )
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error en adjust_stock: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno del servidor: {str(e)}"
        )

@router.get("/low-stock-alerts")
def get_low_stock_alerts(
    threshold: int = Query(10, ge=0, description="Umbral de stock bajo"),
    current_user: dict = Depends(get_current_user)
):
    """Obtener alertas de stock bajo"""
    try:
        print(f"🔍 get_low_stock_alerts - Usuario: {current_user['sub']}, Umbral: {threshold}")
        
        result = InventoryService.get_low_stock_alerts(threshold=threshold)
        
        if not result["success"]:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=result["error"]
            )
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error en get_low_stock_alerts: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno del servidor: {str(e)}"
        )

@router.get("/inventory-turnover")
def get_inventory_turnover(
    period_days: int = Query(30, ge=1, le=365, description="Período en días"),
    current_user: dict = Depends(get_current_user)
):
    """Calcular rotación de inventario"""
    try:
        print(f"🔍 get_inventory_turnover - Usuario: {current_user['sub']}, Período: {period_days} días")
        
        result = InventoryService.get_inventory_turnover(period_days=period_days)
        
        if not result["success"]:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=result["error"]
            )
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error en get_inventory_turnover: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error interno del servidor: {str(e)}"
        )

@router.get("/test")
def test_endpoint():
    """Endpoint de prueba para verificar que el router funciona"""
    return {"message": "Router de inventario funcionando correctamente"} 