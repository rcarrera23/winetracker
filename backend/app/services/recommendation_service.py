from typing import List
from app.core.database import get_db_connection
from app.models.recommendation import SimilarWine, RecommendationResponse

class RecommendationService:
    """Servicio de recomendaciones de vinos similares"""

    @staticmethod
    def get_similar_wines(wine_id: str, limit: int = 6) -> RecommendationResponse:
        conn = get_db_connection()
        if not conn:
            return RecommendationResponse(wine_id=wine_id, similar_wines=[])
        cursor = conn.cursor()

        # Obtener características del vino base
        cursor.execute("""
            SELECT w.id, w.name, w.description, w.vintage, w.country, w.region, w.winery, w.grape_variety, w.alcohol_content, w.price, w.stock_quantity, w.image_url, w.created_at, w.updated_at, c.name as category_name, COALESCE(AVG(r.rating), 0) as average_rating, COUNT(r.id) as reviews_count
            FROM wines w
            LEFT JOIN categories c ON w.category_id = c.id
            LEFT JOIN reviews r ON w.id = r.wine_id AND r.is_approved = TRUE
            WHERE w.id = %s
            GROUP BY w.id, c.name
            LIMIT 1
        """, [wine_id])
        base = cursor.fetchone()
        if not base:
            cursor.close()
            conn.close()
            return RecommendationResponse(wine_id=wine_id, similar_wines=[])

        base_variety = base[7]
        base_region = base[5]
        base_winery = base[6]
        base_category = base[14]
        base_price = float(base[9])

        # Buscar vinos similares (misma variedad y región, excluyendo el propio)
        cursor.execute("""
            SELECT w.id, w.name, w.description, w.vintage, w.country, w.region, w.winery, w.grape_variety, w.alcohol_content, w.price, w.stock_quantity, w.image_url, w.created_at, w.updated_at, c.name as category_name, COALESCE(AVG(r.rating), 0) as average_rating, COUNT(r.id) as reviews_count
            FROM wines w
            LEFT JOIN categories c ON w.category_id = c.id
            LEFT JOIN reviews r ON w.id = r.wine_id AND r.is_approved = TRUE
            WHERE w.is_active = TRUE AND w.id != %s
                AND (
                    (w.grape_variety = %s AND w.region = %s)
                    OR (w.grape_variety = %s)
                    OR (w.region = %s)
                    OR (c.name = %s)
                    OR (w.price BETWEEN %s AND %s)
                )
            GROUP BY w.id, c.name
            ORDER BY 
                (CASE WHEN w.grape_variety = %s AND w.region = %s THEN 2
                      WHEN w.grape_variety = %s OR w.region = %s THEN 1
                      ELSE 0 END) DESC,
                ABS(w.price - %s) ASC,
                COALESCE(AVG(r.rating), 0) DESC
            LIMIT %s
        """, [wine_id, base_variety, base_region, base_variety, base_region, base_category, base_price*0.8, base_price*1.2, base_variety, base_region, base_variety, base_region, base_price, limit])

        similar_wines = []
        for row in cursor.fetchall():
            similar_wines.append(SimilarWine(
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
                created_at=row[12],
                updated_at=row[13],
                category_name=row[14],
                average_rating=float(row[15]) if row[15] else None,
                reviews_count=row[16]
            ))
        cursor.close()
        conn.close()
        return RecommendationResponse(wine_id=wine_id, similar_wines=similar_wines)