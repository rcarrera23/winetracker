import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.review import ReviewCreate, ReviewUpdate, ReviewResponse
from app.utils.database import execute_query, paginate_query

class ReviewService:
    """Servicio para manejo de reseñas"""
    
    @staticmethod
    def create_review(user_id: str, review_data: ReviewCreate) -> dict:
        """Crear una nueva reseña"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Verificar si el usuario ya reseñó este vino
            cursor.execute("""
                SELECT id FROM reviews WHERE user_id = %s AND wine_id = %s
            """, (user_id, review_data.wine_id))
            
            if cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "Ya has reseñado este vino"}
            
            # Verificar si el vino existe
            cursor.execute("""
                SELECT id, name FROM wines WHERE id = %s AND is_active = TRUE
            """, (review_data.wine_id,))
            
            wine = cursor.fetchone()
            if not wine:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Vino no encontrado"}
            
            # Obtener información del usuario
            cursor.execute("""
                SELECT first_name, last_name FROM users WHERE id = %s
            """, (user_id,))
            
            user = cursor.fetchone()
            if not user:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Usuario no encontrado"}
            
            # Verificar si el usuario ha comprado el vino (para verified_purchase)
            cursor.execute("""
                SELECT COUNT(*) FROM order_items oi
                JOIN orders o ON oi.order_id = o.id
                WHERE o.user_id = %s AND oi.wine_id = %s AND o.status = 'delivered'
            """, (user_id, review_data.wine_id))
            
            has_purchased = cursor.fetchone()[0] > 0
            
            # Crear reseña
            review_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO reviews (id, user_id, wine_id, rating, comment, is_verified_purchase)
                VALUES (%s, %s, %s, %s, %s, %s)
            """, (
                review_id, user_id, review_data.wine_id, review_data.rating,
                review_data.comment, has_purchased
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Reseña creada para vino: {wine[1]}")
            return {
                "success": True,
                "review_id": review_id,
                "is_verified_purchase": has_purchased
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_review_by_id(review_id: str) -> Optional[dict]:
        """Obtener reseña por ID"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT r.*, u.first_name, u.last_name, w.name as wine_name
                FROM reviews r
                JOIN users u ON r.user_id = u.id
                JOIN wines w ON r.wine_id = w.id
                WHERE r.id = %s
            """, (review_id,))
            
            review = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if review:
                return {
                    "id": review[0],
                    "user_id": review[1],
                    "wine_id": review[2],
                    "rating": review[3],
                    "comment": review[4],
                    "is_verified_purchase": review[5],
                    "is_approved": review[6],
                    "created_at": review[7],
                    "updated_at": review[8],
                    "user_name": f"{review[9]} {review[10]}",
                    "wine_name": review[11]
                }
            
            return None
            
        except Exception as e:
            print(f"❌ Error obteniendo reseña: {e}")
            return None
    
    @staticmethod
    def get_wine_reviews(wine_id: str, page: int = 1, limit: int = 20) -> dict:
        """Obtener reseñas de un vino"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Contar total de reseñas aprobadas
            cursor.execute("""
                SELECT COUNT(*) FROM reviews 
                WHERE wine_id = %s AND is_approved = TRUE
            """, (wine_id,))
            total = cursor.fetchone()[0]
            
            # Obtener reseñas paginadas
            offset = (page - 1) * limit
            cursor.execute("""
                SELECT r.*, u.first_name, u.last_name
                FROM reviews r
                JOIN users u ON r.user_id = u.id
                WHERE r.wine_id = %s AND r.is_approved = TRUE
                ORDER BY r.created_at DESC
                LIMIT %s OFFSET %s
            """, (wine_id, limit, offset))
            
            reviews = cursor.fetchall()
            
            # Calcular estadísticas
            cursor.execute("""
                SELECT 
                    AVG(rating) as avg_rating,
                    COUNT(*) as total_reviews,
                    COUNT(CASE WHEN rating = 5 THEN 1 END) as five_star,
                    COUNT(CASE WHEN rating = 4 THEN 1 END) as four_star,
                    COUNT(CASE WHEN rating = 3 THEN 1 END) as three_star,
                    COUNT(CASE WHEN rating = 2 THEN 1 END) as two_star,
                    COUNT(CASE WHEN rating = 1 THEN 1 END) as one_star
                FROM reviews 
                WHERE wine_id = %s AND is_approved = TRUE
            """, (wine_id,))
            
            stats = cursor.fetchone()
            cursor.close()
            conn.close()
            
            # Formatear reseñas
            review_list = []
            for review in reviews:
                review_list.append({
                    "id": review[0],
                    "user_id": review[1],
                    "wine_id": review[2],
                    "rating": review[3],
                    "comment": review[4],
                    "is_verified_purchase": review[5],
                    "is_approved": review[6],
                    "created_at": review[7],
                    "updated_at": review[8],
                    "user_name": f"{review[9]} {review[10]}"
                })
            
            # Formatear estadísticas
            rating_distribution = {
                "5": stats[2] or 0,
                "4": stats[3] or 0,
                "3": stats[4] or 0,
                "2": stats[5] or 0,
                "1": stats[6] or 0
            }
            
            return {
                "success": True,
                "reviews": review_list,
                "total": total,
                "page": page,
                "limit": limit,
                "average_rating": float(stats[0]) if stats[0] else 0,
                "rating_distribution": rating_distribution
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def update_review(review_id: str, user_id: str, review_data: ReviewUpdate) -> dict:
        """Actualizar reseña"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Verificar que la reseña pertenece al usuario
            cursor.execute("""
                SELECT id FROM reviews WHERE id = %s AND user_id = %s
            """, (review_id, user_id))
            
            if not cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "Reseña no encontrada o no autorizada"}
            
            # Actualizar reseña
            update_fields = []
            params = []
            
            for field, value in review_data.dict(exclude_unset=True).items():
                if value is not None:
                    update_fields.append(f"{field} = %s")
                    params.append(value)
            
            if not update_fields:
                return {"success": False, "error": "No hay campos para actualizar"}
            
            update_fields.append("updated_at = %s")
            params.extend([datetime.now(), review_id])
            
            query = f"UPDATE reviews SET {', '.join(update_fields)} WHERE id = %s"
            cursor.execute(query, params)
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Reseña actualizada: {review_id}")
            return {"success": True, "message": "Reseña actualizada correctamente"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def delete_review(review_id: str, user_id: str) -> dict:
        """Eliminar reseña"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Verificar que la reseña pertenece al usuario
            cursor.execute("""
                SELECT id FROM reviews WHERE id = %s AND user_id = %s
            """, (review_id, user_id))
            
            if not cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "Reseña no encontrada o no autorizada"}
            
            cursor.execute("DELETE FROM reviews WHERE id = %s", (review_id,))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Reseña eliminada: {review_id}")
            return {"success": True, "message": "Reseña eliminada correctamente"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_review_stats(wine_id: str) -> dict:
        """Obtener estadísticas de reseñas de un vino"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT 
                    COUNT(*) as total_reviews,
                    AVG(rating) as average_rating,
                    COUNT(CASE WHEN is_verified_purchase = TRUE THEN 1 END) as verified_purchases,
                    COUNT(CASE WHEN is_approved = FALSE THEN 1 END) as pending_approval
                FROM reviews 
                WHERE wine_id = %s
            """, (wine_id,))
            
            stats = cursor.fetchone()
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "total_reviews": stats[0] or 0,
                "average_rating": float(stats[1]) if stats[1] else 0,
                "verified_purchases": stats[2] or 0,
                "pending_approval": stats[3] or 0
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"} 