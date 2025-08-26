import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.wine import WineCreate, WineUpdate, WineResponse
from app.utils.database import execute_query, build_where_clause, paginate_query

class WineService:
    """Servicio para manejo de vinos"""
    
    @staticmethod
    def create_wine(wine_data: WineCreate) -> dict:
        """Crear un nuevo vino"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            wine_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO wines (id, name, description, vintage, country, region, winery, 
                                 grape_variety, alcohol_content, price, stock_quantity, category_id, image_url)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                wine_id, wine_data.name, wine_data.description, wine_data.vintage,
                wine_data.country, wine_data.region, wine_data.winery, wine_data.grape_variety,
                wine_data.alcohol_content, wine_data.price, wine_data.stock_quantity,
                wine_data.category_id, wine_data.image_url
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Vino creado: {wine_data.name}")
            return {"success": True, "wine_id": wine_id}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_wine_by_id(wine_id: str) -> Optional[dict]:
        """Obtener vino por ID"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT w.*, c.name as category_name
                FROM wines w
                LEFT JOIN categories c ON w.category_id = c.id
                WHERE w.id = %s
            """, (wine_id,))
            
            wine = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if wine:
                return {
                    "id": wine[0],
                    "name": wine[1],
                    "description": wine[2],
                    "vintage": wine[3],
                    "country": wine[4],
                    "region": wine[5],
                    "winery": wine[6],
                    "grape_variety": wine[7],
                    "alcohol_content": wine[8],
                    "price": wine[9],
                    "stock_quantity": wine[10],
                    "category_id": wine[11],
                    "image_url": wine[12],
                    "is_active": wine[13],
                    "created_at": wine[14],
                    "updated_at": wine[15],
                    "category_name": wine[16]
                }
            
            return None
            
        except Exception as e:
            print(f"❌ Error obteniendo vino: {e}")
            return None
    
    @staticmethod
    def get_wines(filters: Dict[str, Any] = None, page: int = 1, limit: int = 20) -> dict:
        """Obtener lista de vinos con filtros"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Construir query base
            base_query = """
                SELECT w.*, c.name as category_name
                FROM wines w
                LEFT JOIN categories c ON w.category_id = c.id
                WHERE w.is_active = TRUE
            """
            
            params = []
            
            # Aplicar filtros
            if filters:
                if filters.get("search"):
                    base_query += " AND (w.name ILIKE %s OR w.description ILIKE %s)"
                    search_term = f"%{filters['search']}%"
                    params.extend([search_term, search_term])
                
                if filters.get("category_id"):
                    base_query += " AND w.category_id = %s"
                    params.append(filters["category_id"])
                
                if filters.get("min_price"):
                    base_query += " AND w.price >= %s"
                    params.append(filters["min_price"])
                
                if filters.get("max_price"):
                    base_query += " AND w.price <= %s"
                    params.append(filters["max_price"])
                
                if filters.get("country"):
                    base_query += " AND w.country ILIKE %s"
                    params.append(f"%{filters['country']}%")
                
                if filters.get("region"):
                    base_query += " AND w.region ILIKE %s"
                    params.append(f"%{filters['region']}%")
                
                if filters.get("grape_variety"):
                    base_query += " AND w.grape_variety ILIKE %s"
                    params.append(f"%{filters['grape_variety']}%")
                
                if filters.get("vintage"):
                    base_query += " AND w.vintage = %s"
                    params.append(filters["vintage"])
                
                if filters.get("in_stock"):
                    base_query += " AND w.stock_quantity > 0"
            
            # Contar total
            count_query = f"SELECT COUNT(*) FROM ({base_query}) as subquery"
            cursor.execute(count_query, params)
            total = cursor.fetchone()[0]
            
            # Obtener datos paginados
            paginated_query = paginate_query(base_query + " ORDER BY w.created_at DESC", page, limit)
            cursor.execute(paginated_query, params)
            wines = cursor.fetchall()
            
            cursor.close()
            conn.close()
            
            # Formatear resultados
            wine_list = []
            for wine in wines:
                wine_list.append({
                    "id": wine[0],
                    "name": wine[1],
                    "description": wine[2],
                    "vintage": wine[3],
                    "country": wine[4],
                    "region": wine[5],
                    "winery": wine[6],
                    "grape_variety": wine[7],
                    "alcohol_content": wine[8],
                    "price": wine[9],
                    "stock_quantity": wine[10],
                    "category_id": wine[11],
                    "image_url": wine[12],
                    "is_active": wine[13],
                    "created_at": wine[14],
                    "updated_at": wine[15],
                    "category_name": wine[16]
                })
            
            return {
                "success": True,
                "wines": wine_list,
                "total": total,
                "page": page,
                "limit": limit
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def update_wine(wine_id: str, wine_data: WineUpdate) -> dict:
        """Actualizar vino"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Construir query de actualización dinámicamente
            update_fields = []
            params = []
            
            for field, value in wine_data.dict(exclude_unset=True).items():
                if value is not None:
                    update_fields.append(f"{field} = %s")
                    params.append(value)
            
            if not update_fields:
                return {"success": False, "error": "No hay campos para actualizar"}
            
            update_fields.append("updated_at = %s")
            params.append(datetime.now())
            params.append(wine_id)
            
            query = f"UPDATE wines SET {', '.join(update_fields)} WHERE id = %s"
            cursor.execute(query, params)
            
            if cursor.rowcount == 0:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Vino no encontrado"}
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Vino actualizado: {wine_id}")
            return {"success": True, "message": "Vino actualizado correctamente"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def delete_wine(wine_id: str) -> dict:
        """Eliminar vino (soft delete)"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            cursor.execute("""
                UPDATE wines SET is_active = FALSE, updated_at = %s WHERE id = %s
            """, (datetime.now(), wine_id))
            
            if cursor.rowcount == 0:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Vino no encontrado"}
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Vino eliminado: {wine_id}")
            return {"success": True, "message": "Vino eliminado correctamente"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"} 