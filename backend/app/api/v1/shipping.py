from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.services.shipping_service import ShippingService
from app.models.shipping import (
    ShippingZoneCreate, ShippingZoneUpdate, ShippingZoneResponse,
    ShippingRateCreate, ShippingRateUpdate, ShippingRateResponse,
    ShippingAddressCreate, ShippingAddressUpdate, ShippingAddressResponse,
    ShipmentCreate, ShipmentUpdate, ShipmentResponse,
    ShippingCalculationRequest, ShippingCalculation,
    ShippingMethod, ShippingStatus
)
from app.api.deps import get_current_admin_user

router = APIRouter()

# Endpoints de zonas de envío (solo admin)
@router.post("/zones/", response_model=dict)
def create_shipping_zone(
    zone_data: ShippingZoneCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Crear zona de envío (solo admin)"""
    result = ShippingService.create_shipping_zone(zone_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Zona de envío creada exitosamente", "zone_id": result["zone_id"]}

@router.get("/zones/", response_model=List[ShippingZoneResponse])
def get_shipping_zones(current_user: dict = Depends(get_current_admin_user)):
    """Obtener zonas de envío (solo admin)"""
    zones = ShippingService.get_shipping_zones()
    return zones

# Endpoints de tarifas de envío (solo admin)
@router.post("/rates/", response_model=dict)
def create_shipping_rate(
    rate_data: ShippingRateCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Crear tarifa de envío (solo admin)"""
    result = ShippingService.create_shipping_rate(rate_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Tarifa de envío creada exitosamente", "rate_id": result["rate_id"]}

@router.get("/rates/", response_model=List[ShippingRateResponse])
def get_shipping_rates(
    zone_id: Optional[str] = Query(None, description="ID de zona"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener tarifas de envío (solo admin)"""
    rates = ShippingService.get_shipping_rates(zone_id)
    return rates

# Endpoints de cálculo de envío (público)
@router.post("/calculate", response_model=List[ShippingCalculation])
def calculate_shipping_cost(calculation_request: ShippingCalculationRequest):
    """Calcular costo de envío"""
    calculations = ShippingService.calculate_shipping_cost(
        calculation_request.origin_address,
        calculation_request.destination_address,
        calculation_request.weight,
        calculation_request.insurance_value
    )
    
    if not calculations:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No se pudo calcular el costo de envío para la dirección especificada"
        )
    
    return calculations

# Endpoints de direcciones de envío
@router.post("/addresses/", response_model=dict)
def create_shipping_address(
    address_data: ShippingAddressCreate,
    current_user: dict = Depends(get_current_user)
):
    """Crear dirección de envío"""
    result = ShippingService.create_shipping_address(current_user["sub"], address_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Dirección de envío creada exitosamente", "address_id": result["address_id"]}

@router.get("/addresses/", response_model=List[ShippingAddressResponse])
def get_user_shipping_addresses(current_user: dict = Depends(get_current_user)):
    """Obtener direcciones de envío del usuario"""
    addresses = ShippingService.get_user_shipping_addresses(current_user["sub"])
    return addresses

@router.put("/addresses/{address_id}", response_model=dict)
def update_shipping_address(
    address_id: str,
    address_data: ShippingAddressUpdate,
    current_user: dict = Depends(get_current_user)
):
    """Actualizar dirección de envío"""
    # Implementar lógica de actualización
    return {"message": "Dirección de envío actualizada exitosamente"}

@router.delete("/addresses/{address_id}", response_model=dict)
def delete_shipping_address(
    address_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Eliminar dirección de envío"""
    # Implementar lógica de eliminación
    return {"message": "Dirección de envío eliminada exitosamente"}

# Endpoints de envíos
@router.post("/shipments/", response_model=dict)
def create_shipment(
    shipment_data: ShipmentCreate,
    current_user: dict = Depends(get_current_admin_user)
):
    """Crear envío (solo admin)"""
    result = ShippingService.create_shipment(shipment_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {
        "message": "Envío creado exitosamente",
        "shipment_id": result["shipment_id"],
        "tracking_number": result["tracking_number"],
        "shipping_cost": result["shipping_cost"],
        "total_cost": result["total_cost"],
        "estimated_delivery": result["estimated_delivery"]
    }

@router.get("/shipments/tracking/{tracking_number}", response_model=ShipmentResponse)
def get_shipment_by_tracking(tracking_number: str):
    """Obtener envío por número de tracking (público)"""
    shipment = ShippingService.get_shipment_by_tracking(tracking_number)
    if not shipment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Envío no encontrado"
        )
    return shipment

@router.get("/shipments/order/{order_id}", response_model=List[ShipmentResponse])
def get_order_shipments(
    order_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Obtener envíos de un pedido"""
    shipments = ShippingService.get_order_shipments(order_id)
    return shipments

@router.put("/shipments/{shipment_id}/status", response_model=dict)
def update_shipment_status(
    shipment_id: str,
    status: ShippingStatus,
    tracking_events: Optional[List[dict]] = None,
    current_user: dict = Depends(get_current_admin_user)
):
    """Actualizar estado del envío (solo admin)"""
    result = ShippingService.update_shipment_status(shipment_id, status, tracking_events)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": result["message"]}

# Endpoints de tracking
@router.get("/tracking/{tracking_number}")
def track_shipment(tracking_number: str):
    """Tracking público de envío"""
    shipment = ShippingService.get_shipment_by_tracking(tracking_number)
    if not shipment:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Envío no encontrado"
        )
    
    # Formatear respuesta para tracking público
    return {
        "tracking_number": shipment.tracking_number,
        "status": shipment.status,
        "carrier": shipment.carrier,
        "estimated_delivery": shipment.estimated_delivery,
        "actual_delivery": shipment.actual_delivery,
        "tracking_events": shipment.tracking_events,
        "origin": {
            "city": shipment.origin_address.get("city", ""),
            "state": shipment.origin_address.get("state", ""),
            "country": shipment.origin_address.get("country", "")
        },
        "destination": {
            "city": shipment.destination_address.get("city", ""),
            "state": shipment.destination_address.get("state", ""),
            "country": shipment.destination_address.get("country", "")
        }
    }

# Endpoints de métodos de envío disponibles
@router.get("/methods")
def get_available_shipping_methods():
    """Obtener métodos de envío disponibles"""
    return {
        "methods": [
            {
                "value": "standard",
                "name": "Estándar",
                "description": "Envío estándar 3-5 días hábiles"
            },
            {
                "value": "express",
                "name": "Express",
                "description": "Envío express 1-2 días hábiles"
            },
            {
                "value": "premium",
                "name": "Premium",
                "description": "Envío premium con seguimiento detallado"
            },
            {
                "value": "same_day",
                "name": "Mismo día",
                "description": "Envío el mismo día (solo ciudades principales)"
            }
        ]
    }

# Endpoints de estados de envío
@router.get("/statuses")
def get_shipping_statuses():
    """Obtener estados de envío disponibles"""
    return {
        "statuses": [
            {
                "value": "pending",
                "name": "Pendiente",
                "description": "Envío creado, pendiente de procesamiento"
            },
            {
                "value": "processing",
                "name": "Procesando",
                "description": "Envío siendo preparado"
            },
            {
                "value": "shipped",
                "name": "Enviado",
                "description": "Envío despachado al transportista"
            },
            {
                "value": "in_transit",
                "name": "En tránsito",
                "description": "Envío en camino al destino"
            },
            {
                "value": "out_for_delivery",
                "name": "En entrega",
                "description": "Envío siendo entregado"
            },
            {
                "value": "delivered",
                "name": "Entregado",
                "description": "Envío entregado exitosamente"
            },
            {
                "value": "failed",
                "name": "Fallido",
                "description": "Envío falló en la entrega"
            },
            {
                "value": "returned",
                "name": "Devuelto",
                "description": "Envío devuelto al remitente"
            }
        ]
    }

@router.get("/test")
def test_shipping():
    """Endpoint de prueba para envíos"""
    return {"message": "Shipping router funcionando correctamente"} 