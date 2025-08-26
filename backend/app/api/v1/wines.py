from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.services.wine_service import WineService
from app.schemas.wine import WineCreate, WineUpdate, WineResponse, WineListResponse, WineSearchParams, CategoryCreate, CategoryResponse
from app.api.deps import get_current_admin_user

router = APIRouter()

@router.get("/", response_model=WineListResponse)
def get_wines(
    search: Optional[str] = Query(None, description="Buscar por nombre o descripción"),
    category_id: Optional[str] = Query(None, description="Filtrar por categoría"),
    min_price: Optional[float] = Query(None, description="Precio mínimo"),
    max_price: Optional[float] = Query(None, description="Precio máximo"),
    country: Optional[str] = Query(None, description="Filtrar por país"),
    region: Optional[str] = Query(None, description="Filtrar por región"),
    grape_variety: Optional[str] = Query(None, description="Filtrar por variedad de uva"),
    vintage: Optional[int] = Query(None, description="Filtrar por añada"),
    in_stock: Optional[bool] = Query(None, description="Solo vinos en stock"),
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener lista de vinos con filtros"""
    filters = {
        "search": search,
        "category_id": category_id,
        "min_price": min_price,
        "max_price": max_price,
        "country": country,
        "region": region,
        "grape_variety": grape_variety,
        "vintage": vintage,
        "in_stock": in_stock
    }
    
    # Remover filtros None
    filters = {k: v for k, v in filters.items() if v is not None}
    
    result = WineService.get_wines(filters, page, limit)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return WineListResponse(
        wines=result["wines"],
        total=result["total"],
        page=result["page"],
        limit=result["limit"]
    )

@router.get("/test")
def test_wines():
    """Endpoint de prueba para vinos"""
    return {"message": "Wines router funcionando correctamente"}

@router.get("/categories/", response_model=List[CategoryResponse])
def get_categories():
    """Obtener todas las categorías"""
    # Implementar lógica para obtener categorías
    return []

@router.post("/categories/", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def create_category(category_data: CategoryCreate):
    """Crear nueva categoría (solo admin)"""
    # Implementar lógica para crear categoría
    return {"message": "Categoría creada exitosamente"}

@router.get("/{wine_id}", response_model=WineResponse)
def get_wine(wine_id: str):
    """Obtener vino por ID"""
    wine = WineService.get_wine_by_id(wine_id)
    if not wine:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vino no encontrado"
        )
    return wine

@router.post("/", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def create_wine(wine_data: WineCreate):
    """Crear un nuevo vino (solo admin)"""
    result = WineService.create_wine(wine_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Vino creado exitosamente", "wine_id": result["wine_id"]}

@router.put("/{wine_id}", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def update_wine(wine_id: str, wine_data: WineUpdate):
    """Actualizar vino (solo admin)"""
    result = WineService.update_wine(wine_id, wine_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Vino actualizado exitosamente"}

@router.delete("/{wine_id}", response_model=dict, dependencies=[Depends(get_current_admin_user)])
def delete_wine(wine_id: str):
    """Eliminar vino (solo admin)"""
    result = WineService.delete_wine(wine_id)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Vino eliminado exitosamente"} 