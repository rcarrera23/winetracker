from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.services.search_service import SearchService
from app.models.search import (
    SearchRequest, SearchResponse, SearchSuggestionsResponse,
    SearchWithFacetsResponse, SearchFilter, SearchSort, SearchPagination,
    SortField, SortOrder
)

router = APIRouter()

@router.post("/wines", response_model=SearchResponse)
def search_wines(
    search_request: SearchRequest,
    current_user: Optional[dict] = Depends(get_current_user)
):
    """Búsqueda avanzada de vinos"""
    user_id = current_user["sub"] if current_user else None
    return SearchService.search_wines(search_request, user_id)

@router.get("/wines", response_model=SearchResponse)
def search_wines_simple(
    query: Optional[str] = Query(None, description="Término de búsqueda"),
    category_id: Optional[str] = Query(None, description="ID de categoría"),
    min_price: Optional[float] = Query(None, ge=0, description="Precio mínimo"),
    max_price: Optional[float] = Query(None, ge=0, description="Precio máximo"),
    min_rating: Optional[float] = Query(None, ge=0, le=5, description="Rating mínimo"),
    max_rating: Optional[float] = Query(None, ge=0, le=5, description="Rating máximo"),
    min_vintage: Optional[int] = Query(None, ge=1900, description="Vintage mínimo"),
    max_vintage: Optional[int] = Query(None, ge=1900, description="Vintage máximo"),
    countries: Optional[str] = Query(None, description="Países separados por coma"),
    regions: Optional[str] = Query(None, description="Regiones separadas por coma"),
    wineries: Optional[str] = Query(None, description="Bodegas separadas por coma"),
    grape_varieties: Optional[str] = Query(None, description="Variedades separadas por coma"),
    alcohol_content_min: Optional[float] = Query(None, ge=0, description="Alcohol mínimo"),
    alcohol_content_max: Optional[float] = Query(None, ge=0, description="Alcohol máximo"),
    in_stock: Optional[bool] = Query(None, description="Solo en stock"),
    has_reviews: Optional[bool] = Query(None, description="Solo con reseñas"),
    verified_purchases_only: Optional[bool] = Query(None, description="Solo reseñas verificadas"),
    min_reviews_count: Optional[int] = Query(None, ge=0, description="Mínimo de reseñas"),
    max_reviews_count: Optional[int] = Query(None, ge=0, description="Máximo de reseñas"),
    sort_field: Optional[SortField] = Query(SortField.NAME, description="Campo para ordenar"),
    sort_order: Optional[SortOrder] = Query(SortOrder.ASC, description="Orden de clasificación"),
    page: Optional[int] = Query(1, ge=1, description="Número de página"),
    limit: Optional[int] = Query(20, ge=1, le=100, description="Elementos por página"),
    current_user: Optional[dict] = None
):
    """Búsqueda simple de vinos con parámetros de query (pública)"""
    
    # Procesar listas de strings
    countries_list = None
    if countries:
        countries_list = [c.strip() for c in countries.split(",")]
    
    regions_list = None
    if regions:
        regions_list = [r.strip() for r in regions.split(",")]
    
    wineries_list = None
    if wineries:
        wineries_list = [w.strip() for w in wineries.split(",")]
    
    grape_varieties_list = None
    if grape_varieties:
        grape_varieties_list = [g.strip() for g in grape_varieties.split(",")]
    
    # Crear objeto de filtros
    filters = SearchFilter(
        query=query,
        category_id=category_id,
        min_price=min_price,
        max_price=max_price,
        min_rating=min_rating,
        max_rating=max_rating,
        min_vintage=min_vintage,
        max_vintage=max_vintage,
        countries=countries_list,
        regions=regions_list,
        wineries=wineries_list,
        grape_varieties=grape_varieties_list,
        alcohol_content_min=alcohol_content_min,
        alcohol_content_max=alcohol_content_max,
        in_stock=in_stock,
        has_reviews=has_reviews,
        verified_purchases_only=verified_purchases_only,
        min_reviews_count=min_reviews_count,
        max_reviews_count=max_reviews_count
    )
    
    # Crear objeto de ordenamiento
    sort = SearchSort(
        field=sort_field,
        order=sort_order
    )
    
    # Crear objeto de paginación
    pagination = SearchPagination(
        page=page,
        limit=limit
    )
    
    # Crear solicitud de búsqueda
    search_request = SearchRequest(
        filters=filters,
        sort=sort,
        pagination=pagination
    )
    
    user_id = current_user["sub"] if current_user else None
    return SearchService.search_wines(search_request, user_id)

@router.get("/suggestions", response_model=SearchSuggestionsResponse)
def get_search_suggestions(
    query: str = Query(..., description="Término de búsqueda para sugerencias")
):
    """Obtener sugerencias de búsqueda"""
    return SearchService.get_search_suggestions(query)

@router.get("/facets", response_model=SearchWithFacetsResponse)
def search_with_facets(
    query: Optional[str] = Query(None, description="Término de búsqueda"),
    category_id: Optional[str] = Query(None, description="ID de categoría"),
    min_price: Optional[float] = Query(None, ge=0, description="Precio mínimo"),
    max_price: Optional[float] = Query(None, ge=0, description="Precio máximo"),
    min_rating: Optional[float] = Query(None, ge=0, le=5, description="Rating mínimo"),
    max_rating: Optional[float] = Query(None, ge=0, le=5, description="Rating máximo"),
    min_vintage: Optional[int] = Query(None, ge=1900, description="Vintage mínimo"),
    max_vintage: Optional[int] = Query(None, ge=1900, description="Vintage máximo"),
    countries: Optional[str] = Query(None, description="Países separados por coma"),
    regions: Optional[str] = Query(None, description="Regiones separadas por coma"),
    wineries: Optional[str] = Query(None, description="Bodegas separadas por coma"),
    grape_varieties: Optional[str] = Query(None, description="Variedades separadas por coma"),
    alcohol_content_min: Optional[float] = Query(None, ge=0, description="Alcohol mínimo"),
    alcohol_content_max: Optional[float] = Query(None, ge=0, description="Alcohol máximo"),
    in_stock: Optional[bool] = Query(None, description="Solo en stock"),
    has_reviews: Optional[bool] = Query(None, description="Solo con reseñas"),
    verified_purchases_only: Optional[bool] = Query(None, description="Solo reseñas verificadas"),
    min_reviews_count: Optional[int] = Query(None, ge=0, description="Mínimo de reseñas"),
    max_reviews_count: Optional[int] = Query(None, ge=0, description="Máximo de reseñas"),
    sort_field: Optional[SortField] = Query(SortField.NAME, description="Campo para ordenar"),
    sort_order: Optional[SortOrder] = Query(SortOrder.ASC, description="Orden de clasificación"),
    page: Optional[int] = Query(1, ge=1, description="Número de página"),
    limit: Optional[int] = Query(20, ge=1, le=100, description="Elementos por página"),
    current_user: Optional[dict] = None
):
    """Búsqueda con facetas (pública)"""
    
    # Procesar listas de strings
    countries_list = None
    if countries:
        countries_list = [c.strip() for c in countries.split(",")]
    
    regions_list = None
    if regions:
        regions_list = [r.strip() for r in regions.split(",")]
    
    wineries_list = None
    if wineries:
        wineries_list = [w.strip() for w in wineries.split(",")]
    
    grape_varieties_list = None
    if grape_varieties:
        grape_varieties_list = [g.strip() for g in grape_varieties.split(",")]
    
    # Crear objeto de filtros
    filters = SearchFilter(
        query=query,
        category_id=category_id,
        min_price=min_price,
        max_price=max_price,
        min_rating=min_rating,
        max_rating=max_rating,
        min_vintage=min_vintage,
        max_vintage=max_vintage,
        countries=countries_list,
        regions=regions_list,
        wineries=wineries_list,
        grape_varieties=grape_varieties_list,
        alcohol_content_min=alcohol_content_min,
        alcohol_content_max=alcohol_content_max,
        in_stock=in_stock,
        has_reviews=has_reviews,
        verified_purchases_only=verified_purchases_only,
        min_reviews_count=min_reviews_count,
        max_reviews_count=max_reviews_count
    )
    
    # Crear objeto de ordenamiento
    sort = SearchSort(
        field=sort_field,
        order=sort_order
    )
    
    # Crear objeto de paginación
    pagination = SearchPagination(
        page=page,
        limit=limit
    )
    
    # Crear solicitud de búsqueda
    search_request = SearchRequest(
        filters=filters,
        sort=sort,
        pagination=pagination
    )
    
    user_id = current_user["sub"] if current_user else None
    return SearchService.search_with_facets(search_request, user_id)

@router.get("/trending")
def get_trending_wines(
    limit: int = Query(10, ge=1, le=50, description="Número de vinos trending")
):
    """Obtener vinos trending (más reseñas)"""
    trending_wines = SearchService.get_trending_wines(limit)
    return {"trending_wines": trending_wines}

@router.get("/popular")
def get_popular_searches():
    """Obtener búsquedas populares"""
    return {
        "popular_searches": [
            "Cabernet Sauvignon",
            "Malbec",
            "Chardonnay",
            "Pinot Noir",
            "Argentina",
            "Mendoza",
            "Chile",
            "Bodega Catena",
            "Viña Concha y Toro",
            "Tintos"
        ]
    }

@router.get("/filters")
def get_available_filters():
    """Obtener filtros disponibles"""
    return {
        "sort_fields": [
            {"value": "name", "label": "Nombre"},
            {"value": "price", "label": "Precio"},
            {"value": "rating", "label": "Rating"},
            {"value": "vintage", "label": "Vintage"},
            {"value": "created_at", "label": "Fecha de creación"},
            {"value": "reviews_count", "label": "Cantidad de reseñas"}
        ],
        "sort_orders": [
            {"value": "asc", "label": "Ascendente"},
            {"value": "desc", "label": "Descendente"}
        ],
        "price_ranges": [
            {"min": 0, "max": 20, "label": "Menos de $20"},
            {"min": 20, "max": 50, "label": "$20 - $50"},
            {"min": 50, "max": 100, "label": "$50 - $100"},
            {"min": 100, "max": None, "label": "Más de $100"}
        ],
        "rating_ranges": [
            {"min": 4.5, "max": 5.0, "label": "4.5+ estrellas"},
            {"min": 4.0, "max": 4.4, "label": "4.0 - 4.4 estrellas"},
            {"min": 3.5, "max": 3.9, "label": "3.5 - 3.9 estrellas"},
            {"min": 3.0, "max": 3.4, "label": "3.0 - 3.4 estrellas"},
            {"min": 0, "max": 2.9, "label": "Menos de 3.0 estrellas"}
        ]
    }

@router.get("/test")
def test_search():
    """Endpoint de prueba para búsqueda"""
    return {"message": "Search router funcionando correctamente"} 