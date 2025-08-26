import uuid
from datetime import datetime, timedelta
from typing import Optional, List, Dict, Any, Tuple
from decimal import Decimal
from app.core.database import get_db_connection
from app.utils.database import execute_query, paginate_query
from app.utils.helpers import safe_float

class InventoryService:
    """Servicio profesional para gestión de inventario"""
    
    @staticmethod
    def get_inventory_overview() -> dict:
        """Obtener vista general del inventario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Total de productos
            cursor.execute("SELECT COUNT(*) FROM wines")
            total_products = cursor.fetchone()[0]
            
            # Productos con stock bajo (menos de 10 unidades)
            cursor.execute("SELECT COUNT(*) FROM wines WHERE stock_quantity < 10")
            low_stock_products = cursor.fetchone()[0]
            
            # Productos sin stock
            cursor.execute("SELECT COUNT(*) FROM wines WHERE stock_quantity = 0")
            out_of_stock_products = cursor.fetchone()[0]
            
            # Valor total del inventario
            cursor.execute("SELECT SUM(stock_quantity * price) FROM wines")
            total_inventory_value = cursor.fetchone()[0] or 0
            
            # Productos más vendidos (últimos 30 días)
            cursor.execute("""
                SELECT w.name, w.id, SUM(oi.quantity) as total_sold, 
                       SUM(oi.quantity * oi.unit_price) as total_revenue
                FROM wines w
                LEFT JOIN order_items oi ON w.id = oi.wine_id
                LEFT JOIN orders o ON oi.order_id = o.id
                WHERE o.created_at >= %s OR o.created_at IS NULL
                GROUP BY w.id, w.name
                ORDER BY total_sold DESC
                LIMIT 10
            """, (datetime.now() - timedelta(days=30),))
            
            top_selling_products = []
            for row in cursor.fetchall():
                top_selling_products.append({
                    "name": row[0],
                    "id": row[1],
                    "total_sold": row[2] or 0,
                    "total_revenue": safe_float(row[3])
                })
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "overview": {
                    "total_products": total_products,
                    "low_stock_products": low_stock_products,
                    "out_of_stock_products": out_of_stock_products,
                    "total_inventory_value": safe_float(total_inventory_value),
                    "top_selling_products": top_selling_products
                }
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_stock_movements(
        wine_id: Optional[str] = None,
        start_date: Optional[datetime] = None,
        end_date: Optional[datetime] = None,
        page: int = 1,
        limit: int = 50
    ) -> dict:
        """Obtener movimientos de stock con filtros y paginación"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Construir query base
            base_query = """
                SELECT 
                    sm.id, sm.wine_id, w.name as wine_name, sm.quantity_change,
                    sm.previous_stock, sm.new_stock, sm.movement_type,
                    sm.reason, sm.reference_id, sm.notes, sm.created_at,
                    u.first_name, u.last_name
                FROM stock_movements sm
                JOIN wines w ON sm.wine_id = w.id
                LEFT JOIN users u ON sm.user_id = u.id
                WHERE 1=1
            """
            
            params = []
            
            # Aplicar filtros
            if wine_id:
                base_query += " AND sm.wine_id = %s"
                params.append(wine_id)
            
            if start_date:
                base_query += " AND sm.created_at >= %s"
                params.append(start_date)
            
            if end_date:
                base_query += " AND sm.created_at <= %s"
                params.append(end_date)
            
            base_query += " ORDER BY sm.created_at DESC"
            
            # Aplicar paginación
            offset = (page - 1) * limit
            paginated_query = base_query + f" LIMIT {limit} OFFSET {offset}"
            
            # Ejecutar query paginada
            cursor.execute(paginated_query, params)
            movements = []
            
            for row in cursor.fetchall():
                movements.append({
                    "id": row[0],
                    "wine_id": row[1],
                    "wine_name": row[2],
                    "quantity_change": row[3],
                    "previous_stock": row[4],
                    "new_stock": row[5],
                    "movement_type": row[6],
                    "reason": row[7],
                    "reference_id": row[8],
                    "notes": row[9],
                    "created_at": row[10],
                    "user_name": f"{row[11] or ''} {row[12] or ''}".strip()
                })
            
            # Contar total para paginación
            count_query = f"SELECT COUNT(*) FROM ({base_query}) as subquery"
            cursor.execute(count_query, params)
            total = cursor.fetchone()[0]
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "movements": movements,
                "pagination": {
                    "page": page,
                    "limit": limit,
                    "total": total,
                    "pages": (total + limit - 1) // limit
                }
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def adjust_stock(
        wine_id: str,
        quantity_change: int,
        movement_type: str,
        reason: str,
        user_id: str,
        reference_id: Optional[str] = None,
        notes: Optional[str] = None
    ) -> dict:
        """Ajustar stock de un producto"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Obtener stock actual
            cursor.execute("SELECT stock_quantity FROM wines WHERE id = %s", (wine_id,))
            result = cursor.fetchone()
            if not result:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Producto no encontrado"}
            
            current_stock = result[0]
            new_stock = current_stock + quantity_change
            
            # Validar que el stock no sea negativo
            if new_stock < 0:
                cursor.close()
                conn.close()
                return {"success": False, "error": "El stock no puede ser negativo"}
            
            # Actualizar stock del producto
            cursor.execute(
                "UPDATE wines SET stock_quantity = %s, updated_at = %s WHERE id = %s",
                (new_stock, datetime.now(), wine_id)
            )
            
            # Registrar movimiento de stock
            movement_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO stock_movements (
                    id, wine_id, quantity_change, previous_stock, new_stock,
                    movement_type, reason, reference_id, notes, user_id, created_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                movement_id, wine_id, quantity_change, current_stock, new_stock,
                movement_type, reason, reference_id, notes, user_id, datetime.now()
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "movement_id": movement_id,
                "previous_stock": current_stock,
                "new_stock": new_stock,
                "quantity_change": quantity_change
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_low_stock_alerts(threshold: int = 10) -> dict:
        """Obtener alertas de stock bajo"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            cursor.execute("""
                SELECT id, name, stock_quantity, price, 
                       (stock_quantity * price) as inventory_value
                FROM wines 
                WHERE stock_quantity <= %s
                ORDER BY stock_quantity ASC
            """, (threshold,))
            
            alerts = []
            for row in cursor.fetchall():
                alerts.append({
                    "id": row[0],
                    "name": row[1],
                    "current_stock": row[2],
                    "price": safe_float(row[3]),
                    "inventory_value": safe_float(row[4]),
                    "alert_level": "CRÍTICO" if row[2] == 0 else "BAJO"
                })
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "alerts": alerts,
                "total_alerts": len(alerts)
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_inventory_turnover(period_days: int = 30) -> dict:
        """Calcular rotación de inventario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            start_date = datetime.now() - timedelta(days=period_days)
            
            cursor.execute("""
                SELECT 
                    w.id, w.name, w.stock_quantity, w.price,
                    COALESCE(SUM(oi.quantity), 0) as units_sold,
                    COALESCE(SUM(oi.quantity * oi.unit_price), 0) as revenue
                FROM wines w
                LEFT JOIN order_items oi ON w.id = oi.wine_id
                LEFT JOIN orders o ON oi.order_id = o.id
                WHERE o.created_at >= %s OR o.created_at IS NULL
                GROUP BY w.id, w.name, w.stock_quantity, w.price
                ORDER BY units_sold DESC
            """, (start_date,))
            
            turnover_data = []
            for row in cursor.fetchall():
                wine_id, name, stock, price, sold, revenue = row
                
                # Calcular métricas de rotación
                avg_stock = stock / 2  # Stock promedio (simplificado)
                turnover_rate = (sold / avg_stock) if avg_stock > 0 else 0
                days_to_sell = (avg_stock / (sold / period_days)) if sold > 0 else float('inf')
                
                turnover_data.append({
                    "id": wine_id,
                    "name": name,
                    "current_stock": stock,
                    "price": safe_float(price),
                    "units_sold": sold,
                    "revenue": safe_float(revenue),
                    "turnover_rate": round(turnover_rate, 2),
                    "days_to_sell": round(days_to_sell, 1) if days_to_sell != float('inf') else None,
                    "category": "A" if turnover_rate > 1 else "B" if turnover_rate > 0.5 else "C"
                })
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "turnover_data": turnover_data,
                "period_days": period_days,
                "analysis_date": datetime.now()
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"} 