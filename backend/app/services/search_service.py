import uuid
from datetime import datetime, timedelta
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.search import (
    SearchFilter, SearchSort, SearchPagination, SearchRequest,
    SearchResult, SearchResponse, SearchSuggestion, SearchSuggestionsResponse,
    SearchAnalytics, AdvancedSearchFilter, SearchFacets, SearchWithFacetsResponse,
    SortField, SortOrder
)

class SearchService:
    """Servicio para búsqueda avanzada de vinos"""

    @staticmethod
    def search_wines(
        search_request: SearchRequest,
        user_id: Optional[str] = None
    ) -> SearchResponse:
        """Búsqueda avanzada de vinos"""
        try:
            conn = get_db_connection()
            if not conn:
                return SearchResponse(
                    results=[], total_count=0, page=1, limit=20,
                    total_pages=0, has_next=False, has_previous=False,
                    filters_applied={}, sort_applied={}
                )
            
            cursor = conn.cursor()
            
            # Construir consulta base
            base_query = """
                SELECT DISTINCT
                    w.id, w.name, w.description, w.vintage, w.country, w.region,
                    w.winery, w.grape_variety, w.alcohol_content, w.price,
                    w.stock_quantity, w.image_url, w.created_at, w.updated_at,
                    c.name as category_name,
                    COALESCE(AVG(r.rating), 0) as average_rating,
                    COUNT(r.id) as reviews_count,
                    CASE WHEN f.id IS NOT NULL THEN TRUE ELSE FALSE END as is_favorite
                FROM wines w
                LEFT JOIN categories c ON w.category_id = c.id
                LEFT JOIN reviews r ON w.id = r.wine_id AND r.is_approved = TRUE
                LEFT JOIN favorites f ON w.id = f.wine_id AND f.user_id = %s
                WHERE w.is_active = TRUE
            """
            
            params = [user_id] if user_id else [None]
            conditions = []
            
            # Aplicar filtros
            if search_request.filters:
                filters = search_request.filters
                
                # Filtro de texto
                if filters.query:
                    conditions.append("""
                        (LOWER(w.name) LIKE LOWER(%s) OR 
                         LOWER(w.description) LIKE LOWER(%s) OR
                         LOWER(w.winery) LIKE LOWER(%s) OR
                         LOWER(w.grape_variety) LIKE LOWER(%s))
                    """)
                    search_term = f"%{filters.query}%"
                    params.extend([search_term, search_term, search_term, search_term])
                
                # Filtro de categoría
                if filters.category_id:
                    conditions.append("w.category_id = %s")
                    params.append(filters.category_id)
                
                # Filtros de precio
                if filters.min_price is not None:
                    conditions.append("w.price >= %s")
                    params.append(filters.min_price)
                
                if filters.max_price is not None:
                    conditions.append("w.price <= %s")
                    params.append(filters.max_price)
                
                # Filtros de rating
                if filters.min_rating is not None:
                    conditions.append("COALESCE(AVG(r.rating), 0) >= %s")
                    params.append(filters.min_rating)
                
                if filters.max_rating is not None:
                    conditions.append("COALESCE(AVG(r.rating), 0) <= %s")
                    params.append(filters.max_rating)
                
                # Filtros de vintage
                if filters.min_vintage is not None:
                    conditions.append("w.vintage >= %s")
                    params.append(filters.min_vintage)
                
                if filters.max_vintage is not None:
                    conditions.append("w.vintage <= %s")
                    params.append(filters.max_vintage)
                
                # Filtros de países
                if filters.countries:
                    placeholders = ','.join(['%s'] * len(filters.countries))
                    conditions.append(f"w.country IN ({placeholders})")
                    params.extend(filters.countries)
                
                # Filtros de regiones
                if filters.regions:
                    placeholders = ','.join(['%s'] * len(filters.regions))
                    conditions.append(f"w.region IN ({placeholders})")
                    params.extend(filters.regions)
                
                # Filtros de bodegas
                if filters.wineries:
                    placeholders = ','.join(['%s'] * len(filters.wineries))
                    conditions.append(f"w.winery IN ({placeholders})")
                    params.extend(filters.wineries)
                
                # Filtros de variedades de uva
                if filters.grape_varieties:
                    placeholders = ','.join(['%s'] * len(filters.grape_varieties))
                    conditions.append(f"w.grape_variety IN ({placeholders})")
                    params.extend(filters.grape_varieties)
                
                # Filtros de alcohol
                if filters.alcohol_content_min is not None:
                    conditions.append("w.alcohol_content >= %s")
                    params.append(filters.alcohol_content_min)
                
                if filters.alcohol_content_max is not None:
                    conditions.append("w.alcohol_content <= %s")
                    params.append(filters.alcohol_content_max)
                
                # Filtro de stock
                if filters.in_stock is not None:
                    if filters.in_stock:
                        conditions.append("w.stock_quantity > 0")
                    else:
                        conditions.append("w.stock_quantity = 0")
                
                # Filtro de reseñas
                if filters.has_reviews is not None:
                    if filters.has_reviews:
                        conditions.append("COUNT(r.id) > 0")
                    else:
                        conditions.append("COUNT(r.id) = 0")
                
                # Filtro de reseñas verificadas
                if filters.verified_purchases_only:
                    conditions.append("r.is_verified_purchase = TRUE")
                
                # Filtros de cantidad de reseñas
                if filters.min_reviews_count is not None:
                    conditions.append("COUNT(r.id) >= %s")
                    params.append(filters.min_reviews_count)
                
                if filters.max_reviews_count is not None:
                    conditions.append("COUNT(r.id) <= %s")
                    params.append(filters.max_reviews_count)
            
            # Agregar condiciones a la consulta
            if conditions:
                base_query += " AND " + " AND ".join(conditions)
            
            # Agrupar por vino
            base_query += " GROUP BY w.id, c.name, f.id"
            
            # Aplicar ordenamiento
            sort_field = "w.name"
            sort_order = "ASC"
            
            if search_request.sort:
                sort = search_request.sort
                if sort.field == SortField.NAME:
                    sort_field = "w.name"
                elif sort.field == SortField.PRICE:
                    sort_field = "w.price"
                elif sort.field == SortField.RATING:
                    sort_field = "average_rating"
                elif sort.field == SortField.VINTAGE:
                    sort_field = "w.vintage"
                elif sort.field == SortField.CREATED_AT:
                    sort_field = "w.created_at"
                elif sort.field == SortField.REVIEWS_COUNT:
                    sort_field = "reviews_count"
                
                sort_order = sort.order.value.upper()
            
            base_query += f" ORDER BY {sort_field} {sort_order}"
            
            # Aplicar paginación
            page = 1
            limit = 20
            
            if search_request.pagination:
                page = search_request.pagination.page
                limit = search_request.pagination.limit
            
            offset = (page - 1) * limit
            base_query += f" LIMIT {limit} OFFSET {offset}"
            
            # Ejecutar consulta
            cursor.execute(base_query, params)
            
            results = []
            for row in cursor.fetchall():
                results.append(SearchResult(
                    id=row[0],
                    name=row[1],
                    description=row[2],
                    vintage=row[3],
                    country=row[4],
                    region=row[5],
                    winery=row[6],
                    grape_variety=row[7],
                    alcohol_content=row[8],
                    price=float(row[9]),
                    stock_quantity=row[10],
                    image_url=row[11],
                    category_name=row[14],
                    average_rating=float(row[15]) if row[15] else None,
                    reviews_count=row[16],
                    is_favorite=row[17],
                    created_at=row[12],
                    updated_at=row[13]
                ))
            
            # Obtener total de resultados
            count_query = """
                SELECT COUNT(DISTINCT w.id)
                FROM wines w
                LEFT JOIN categories c ON w.category_id = c.id
                LEFT JOIN reviews r ON w.id = r.wine_id AND r.is_approved = TRUE
                LEFT JOIN favorites f ON w.id = f.wine_id AND f.user_id = %s
                WHERE w.is_active = TRUE
            """
            
            count_params = [user_id] if user_id else [None]
            if conditions:
                count_query += " AND " + " AND ".join(conditions)
            
            cursor.execute(count_query, count_params)
            total_count = cursor.fetchone()[0]
            
            # Calcular información de paginación
            total_pages = (total_count + limit - 1) // limit
            has_next = page < total_pages
            has_previous = page > 1
            
            cursor.close()
            conn.close()
            
            # Preparar filtros aplicados
            filters_applied = {}
            if search_request.filters:
                filters_dict = search_request.filters.dict()
                filters_applied = {k: v for k, v in filters_dict.items() if v is not None}
            
            # Preparar ordenamiento aplicado
            sort_applied = {}
            if search_request.sort:
                sort_applied = search_request.sort.dict()
            
            return SearchResponse(
                results=results,
                total_count=total_count,
                page=page,
                limit=limit,
                total_pages=total_pages,
                has_next=has_next,
                has_previous=has_previous,
                filters_applied=filters_applied,
                sort_applied=sort_applied
            )
            
        except Exception as e:
            print(f"❌ Error en búsqueda de vinos: {e}")
            return SearchResponse(
                results=[], total_count=0, page=1, limit=20,
                total_pages=0, has_next=False, has_previous=False,
                filters_applied={}, sort_applied={}
            )

    @staticmethod
    def get_search_suggestions(query: str) -> SearchSuggestionsResponse:
        """Obtener sugerencias de búsqueda"""
        try:
            conn = get_db_connection()
            if not conn:
                return SearchSuggestionsResponse(suggestions=[], popular_searches=[], trending_wines=[])
            
            cursor = conn.cursor()
            
            # Buscar sugerencias de vinos
            cursor.execute("""
                SELECT name, COUNT(*) as count
                FROM wines
                WHERE LOWER(name) LIKE LOWER(%s) AND is_active = TRUE
                GROUP BY name
                ORDER BY count DESC
                LIMIT 5
            """, [f"%{query}%"])
            
            wine_suggestions = []
            for row in cursor.fetchall():
                wine_suggestions.append(SearchSuggestion(
                    term=row[0],
                    type="wine",
                    count=row[1]
                ))
            
            # Buscar sugerencias de bodegas
            cursor.execute("""
                SELECT winery, COUNT(*) as count
                FROM wines
                WHERE LOWER(winery) LIKE LOWER(%s) AND is_active = TRUE
                GROUP BY winery
                ORDER BY count DESC
                LIMIT 3
            """, [f"%{query}%"])
            
            winery_suggestions = []
            for row in cursor.fetchall():
                winery_suggestions.append(SearchSuggestion(
                    term=row[0],
                    type="winery",
                    count=row[1]
                ))
            
            # Buscar sugerencias de regiones
            cursor.execute("""
                SELECT region, COUNT(*) as count
                FROM wines
                WHERE LOWER(region) LIKE LOWER(%s) AND is_active = TRUE
                GROUP BY region
                ORDER BY count DESC
                LIMIT 3
            """, [f"%{query}%"])
            
            region_suggestions = []
            for row in cursor.fetchall():
                region_suggestions.append(SearchSuggestion(
                    term=row[0],
                    type="region",
                    count=row[1]
                ))
            
            # Combinar todas las sugerencias
            suggestions = wine_suggestions + winery_suggestions + region_suggestions
            
            # Obtener búsquedas populares (simulado)
            popular_searches = [
                "Cabernet Sauvignon",
                "Malbec",
                "Chardonnay",
                "Pinot Noir",
                "Argentina"
            ]
            
            # Obtener vinos trending
            cursor.execute("""
                SELECT w.name
                FROM wines w
                LEFT JOIN reviews r ON w.id = r.wine_id
                WHERE w.is_active = TRUE
                GROUP BY w.id, w.name
                ORDER BY COUNT(r.id) DESC, w.created_at DESC
                LIMIT 5
            """)
            
            trending_wines = [row[0] for row in cursor.fetchall()]
            
            cursor.close()
            conn.close()
            
            return SearchSuggestionsResponse(
                suggestions=suggestions,
                popular_searches=popular_searches,
                trending_wines=trending_wines
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo sugerencias: {e}")
            return SearchSuggestionsResponse(suggestions=[], popular_searches=[], trending_wines=[])

    @staticmethod
    def get_search_facets() -> SearchFacets:
        """Obtener facetas de búsqueda"""
        try:
            conn = get_db_connection()
            if not conn:
                return SearchFacets(
                    categories=[], price_ranges=[], rating_ranges=[],
                    countries=[], regions=[], wineries=[], grape_varieties=[], vintages=[]
                )
            
            cursor = conn.cursor()
            
            # Categorías
            cursor.execute("""
                SELECT c.name, COUNT(w.id) as count
                FROM categories c
                LEFT JOIN wines w ON c.id = w.category_id AND w.is_active = TRUE
                WHERE c.is_active = TRUE
                GROUP BY c.id, c.name
                ORDER BY count DESC
            """)
            
            categories = []
            for row in cursor.fetchall():
                categories.append({
                    "name": row[0],
                    "count": row[1]
                })
            
            # Rangos de precio
            cursor.execute("""
                SELECT 
                    CASE 
                        WHEN price < 20 THEN 'Menos de $20'
                        WHEN price < 50 THEN '$20 - $50'
                        WHEN price < 100 THEN '$50 - $100'
                        ELSE 'Más de $100'
                    END as range,
                    COUNT(*) as count
                FROM wines
                WHERE is_active = TRUE
                GROUP BY range
                ORDER BY MIN(price)
            """)
            
            price_ranges = []
            for row in cursor.fetchall():
                price_ranges.append({
                    "range": row[0],
                    "count": row[1]
                })
            
            # Rangos de rating
            cursor.execute("""
                SELECT 
                    CASE 
                        WHEN avg_rating >= 4.5 THEN '4.5+ estrellas'
                        WHEN avg_rating >= 4.0 THEN '4.0 - 4.4 estrellas'
                        WHEN avg_rating >= 3.5 THEN '3.5 - 3.9 estrellas'
                        WHEN avg_rating >= 3.0 THEN '3.0 - 3.4 estrellas'
                        ELSE 'Menos de 3.0 estrellas'
                    END as range,
                    COUNT(*) as count
                FROM (
                    SELECT w.id, COALESCE(AVG(r.rating), 0) as avg_rating
                    FROM wines w
                    LEFT JOIN reviews r ON w.id = r.wine_id AND r.is_approved = TRUE
                    WHERE w.is_active = TRUE
                    GROUP BY w.id
                ) as wine_ratings
                GROUP BY range
                ORDER BY MIN(avg_rating) DESC
            """)
            
            rating_ranges = []
            for row in cursor.fetchall():
                rating_ranges.append({
                    "range": row[0],
                    "count": row[1]
                })
            
            # Países
            cursor.execute("""
                SELECT country, COUNT(*) as count
                FROM wines
                WHERE is_active = TRUE AND country IS NOT NULL
                GROUP BY country
                ORDER BY count DESC
                LIMIT 10
            """)
            
            countries = []
            for row in cursor.fetchall():
                countries.append({
                    "name": row[0],
                    "count": row[1]
                })
            
            # Regiones
            cursor.execute("""
                SELECT region, COUNT(*) as count
                FROM wines
                WHERE is_active = TRUE AND region IS NOT NULL
                GROUP BY region
                ORDER BY count DESC
                LIMIT 10
            """)
            
            regions = []
            for row in cursor.fetchall():
                regions.append({
                    "name": row[0],
                    "count": row[1]
                })
            
            # Bodegas
            cursor.execute("""
                SELECT winery, COUNT(*) as count
                FROM wines
                WHERE is_active = TRUE AND winery IS NOT NULL
                GROUP BY winery
                ORDER BY count DESC
                LIMIT 10
            """)
            
            wineries = []
            for row in cursor.fetchall():
                wineries.append({
                    "name": row[0],
                    "count": row[1]
                })
            
            # Variedades de uva
            cursor.execute("""
                SELECT grape_variety, COUNT(*) as count
                FROM wines
                WHERE is_active = TRUE AND grape_variety IS NOT NULL
                GROUP BY grape_variety
                ORDER BY count DESC
                LIMIT 10
            """)
            
            grape_varieties = []
            for row in cursor.fetchall():
                grape_varieties.append({
                    "name": row[0],
                    "count": row[1]
                })
            
            # Vintages
            cursor.execute("""
                SELECT vintage, COUNT(*) as count
                FROM wines
                WHERE is_active = TRUE AND vintage IS NOT NULL
                GROUP BY vintage
                ORDER BY vintage DESC
                LIMIT 10
            """)
            
            vintages = []
            for row in cursor.fetchall():
                vintages.append({
                    "year": row[0],
                    "count": row[1]
                })
            
            cursor.close()
            conn.close()
            
            return SearchFacets(
                categories=categories,
                price_ranges=price_ranges,
                rating_ranges=rating_ranges,
                countries=countries,
                regions=regions,
                wineries=wineries,
                grape_varieties=grape_varieties,
                vintages=vintages
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo facetas: {e}")
            return SearchFacets(
                categories=[], price_ranges=[], rating_ranges=[],
                countries=[], regions=[], wineries=[], grape_varieties=[], vintages=[]
            )

    @staticmethod
    def search_with_facets(
        search_request: SearchRequest,
        user_id: Optional[str] = None
    ) -> SearchWithFacetsResponse:
        """Búsqueda con facetas"""
        search_response = SearchService.search_wines(search_request, user_id)
        facets = SearchService.get_search_facets()
        
        return SearchWithFacetsResponse(
            results=search_response.results,
            facets=facets,
            total_count=search_response.total_count,
            page=search_response.page,
            limit=search_response.limit,
            total_pages=search_response.total_pages,
            has_next=search_response.has_next,
            has_previous=search_response.has_previous
        ) 

    @staticmethod
    def get_trending_wines(limit: int = 10):
        """Obtener vinos trending (más reseñas)"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT w.id, w.name, w.price, w.image_url,
                       COALESCE(AVG(r.rating), 0) as average_rating,
                       COUNT(r.id) as reviews_count
                FROM wines w
                LEFT JOIN reviews r ON w.id = r.wine_id AND r.is_approved = TRUE
                WHERE w.is_active = TRUE
                GROUP BY w.id, w.name, w.price, w.image_url
                ORDER BY reviews_count DESC, average_rating DESC
                LIMIT %s
            """, [limit])
            
            trending_wines = []
            for row in cursor.fetchall():
                trending_wines.append({
                    "id": row[0],
                    "name": row[1],
                    "price": float(row[2]),
                    "image_url": row[3],
                    "average_rating": float(row[4]) if row[4] else 0,
                    "reviews_count": row[5]
                })
            
            cursor.close()
            conn.close()
            
            return trending_wines
            
        except Exception as e:
            print(f"❌ Error obteniendo vinos trending: {e}")
            return [] 