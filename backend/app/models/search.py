from datetime import datetime
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, Field
from enum import Enum

class SortOrder(str, Enum):
    """Orden de clasificación"""
    ASC = "asc"
    DESC = "desc"

class SortField(str, Enum):
    """Campos para ordenar"""
    NAME = "name"
    PRICE = "price"
    RATING = "rating"
    VINTAGE = "vintage"
    CREATED_AT = "created_at"
    REVIEWS_COUNT = "reviews_count"

class SearchFilter(BaseModel):
    """Filtros de búsqueda"""
    query: Optional[str] = None
    category_id: Optional[str] = None
    min_price: Optional[float] = Field(None, ge=0)
    max_price: Optional[float] = Field(None, ge=0)
    min_rating: Optional[float] = Field(None, ge=0, le=5)
    max_rating: Optional[float] = Field(None, ge=0, le=5)
    min_vintage: Optional[int] = Field(None, ge=1900)
    max_vintage: Optional[int] = Field(None, ge=1900)
    countries: Optional[List[str]] = None
    regions: Optional[List[str]] = None
    wineries: Optional[List[str]] = None
    grape_varieties: Optional[List[str]] = None
    alcohol_content_min: Optional[float] = Field(None, ge=0)
    alcohol_content_max: Optional[float] = Field(None, ge=0)
    in_stock: Optional[bool] = None
    has_reviews: Optional[bool] = None
    verified_purchases_only: Optional[bool] = None
    min_reviews_count: Optional[int] = Field(None, ge=0)
    max_reviews_count: Optional[int] = Field(None, ge=0)

class SearchSort(BaseModel):
    """Configuración de ordenamiento"""
    field: SortField = SortField.NAME
    order: SortOrder = SortOrder.ASC

class SearchPagination(BaseModel):
    """Configuración de paginación"""
    page: int = Field(1, ge=1)
    limit: int = Field(20, ge=1, le=100)

class SearchRequest(BaseModel):
    """Solicitud de búsqueda"""
    filters: Optional[SearchFilter] = None
    sort: Optional[SearchSort] = None
    pagination: Optional[SearchPagination] = None

class SearchResult(BaseModel):
    """Resultado de búsqueda individual"""
    id: str
    name: str
    description: Optional[str]
    vintage: Optional[int]
    country: Optional[str]
    region: Optional[str]
    winery: Optional[str]
    grape_variety: Optional[str]
    alcohol_content: Optional[float]
    price: float
    stock_quantity: int
    category_name: Optional[str]
    image_url: Optional[str]
    average_rating: Optional[float]
    reviews_count: int
    is_favorite: bool = False
    created_at: datetime
    updated_at: datetime

class SearchResponse(BaseModel):
    """Respuesta de búsqueda"""
    results: List[SearchResult]
    total_count: int
    page: int
    limit: int
    total_pages: int
    has_next: bool
    has_previous: bool
    filters_applied: Dict[str, Any]
    sort_applied: Dict[str, Any]

class SearchSuggestion(BaseModel):
    """Sugerencia de búsqueda"""
    term: str
    type: str  # wine, category, region, winery
    count: int

class SearchSuggestionsResponse(BaseModel):
    """Respuesta de sugerencias"""
    suggestions: List[SearchSuggestion]
    popular_searches: List[str]
    trending_wines: List[str]

class SearchAnalytics(BaseModel):
    """Analytics de búsqueda"""
    total_searches: int
    popular_filters: Dict[str, int]
    popular_queries: List[Dict[str, Any]]
    search_conversion_rate: float
    average_search_time: float

class AdvancedSearchFilter(BaseModel):
    """Filtros avanzados"""
    # Filtros de texto
    name_contains: Optional[str] = None
    description_contains: Optional[str] = None
    winery_contains: Optional[str] = None
    
    # Filtros de precio
    price_range: Optional[List[float]] = None  # [min, max]
    
    # Filtros de rating
    rating_range: Optional[List[float]] = None  # [min, max]
    min_reviews: Optional[int] = Field(None, ge=0)
    
    # Filtros de características
    vintage_range: Optional[List[int]] = None  # [min, max]
    alcohol_range: Optional[List[float]] = None  # [min, max]
    
    # Filtros de ubicación
    countries: Optional[List[str]] = None
    regions: Optional[List[str]] = None
    
    # Filtros de disponibilidad
    in_stock_only: Optional[bool] = None
    low_stock_only: Optional[bool] = None  # stock < 10
    
    # Filtros de popularidad
    trending_only: Optional[bool] = None  # vinos con más ventas
    new_arrivals: Optional[bool] = None  # vinos agregados en los últimos 30 días
    
    # Filtros de reseñas
    has_verified_reviews: Optional[bool] = None
    min_verified_reviews: Optional[int] = Field(None, ge=0)

class SearchFacets(BaseModel):
    """Facetas de búsqueda"""
    categories: List[Dict[str, Any]]
    price_ranges: List[Dict[str, Any]]
    rating_ranges: List[Dict[str, Any]]
    countries: List[Dict[str, Any]]
    regions: List[Dict[str, Any]]
    wineries: List[Dict[str, Any]]
    grape_varieties: List[Dict[str, Any]]
    vintages: List[Dict[str, Any]]

class SearchWithFacetsResponse(BaseModel):
    """Respuesta de búsqueda con facetas"""
    results: List[SearchResult]
    facets: SearchFacets
    total_count: int
    page: int
    limit: int
    total_pages: int
    has_next: bool
    has_previous: bool 