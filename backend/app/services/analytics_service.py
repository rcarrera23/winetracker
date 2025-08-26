import uuid
from datetime import datetime, date, timedelta
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.analytics import (
    SalesStats, RevenueStats, ProductStats, CustomerStats, 
    OrderStats, TimeSeriesData, DashboardData, AnalyticsFilter
)

class AnalyticsService:
    """Servicio para analytics y estadísticas"""

    @staticmethod
    def get_sales_stats(filters: AnalyticsFilter = None) -> SalesStats:
        """Obtener estadísticas de ventas"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            # Construir filtros de fecha
            date_filter = ""
            params = []
            if filters and filters.start_date:
                date_filter += " AND o.created_at >= %s"
                params.append(filters.start_date)
            if filters and filters.end_date:
                date_filter += " AND o.created_at <= %s"
                params.append(filters.end_date)
            
            # Total de ventas
            cursor.execute(f"""
                SELECT COALESCE(SUM(o.total_amount), 0) as total_sales,
                       COUNT(o.id) as total_orders,
                       COALESCE(AVG(o.total_amount), 0) as avg_order_value
                FROM orders o
                WHERE o.status != 'cancelled'
                {date_filter}
            """, params)
            
            sales_data = cursor.fetchone()
            total_sales = float(sales_data[0])
            total_orders = sales_data[1]
            avg_order_value = float(sales_data[2])
            
            # Total de clientes únicos
            cursor.execute(f"""
                SELECT COUNT(DISTINCT o.user_id) as total_customers
                FROM orders o
                WHERE o.status != 'cancelled'
                {date_filter}
            """, params)
            
            customers_data = cursor.fetchone()
            total_customers = customers_data[0]
            
            # Tasa de conversión (clientes que han comprado vs total de usuarios)
            cursor.execute("SELECT COUNT(*) FROM users WHERE role = 'customer'")
            total_users = cursor.fetchone()[0]
            conversion_rate = (total_customers / total_users * 100) if total_users > 0 else 0
            
            cursor.close()
            conn.close()
            
            return SalesStats(
                total_sales=total_sales,
                total_orders=total_orders,
                average_order_value=avg_order_value,
                total_customers=total_customers,
                conversion_rate=conversion_rate
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo estadísticas de ventas: {e}")
            return None

    @staticmethod
    def get_revenue_stats(filters: AnalyticsFilter = None) -> RevenueStats:
        """Obtener estadísticas de ingresos"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            # Filtros de fecha
            date_filter = ""
            params = []
            if filters and filters.start_date:
                date_filter += " AND o.created_at >= %s"
                params.append(filters.start_date)
            if filters and filters.end_date:
                date_filter += " AND o.created_at <= %s"
                params.append(filters.end_date)
            
            # Ingresos por período
            today = date.today()
            
            # Ingresos diarios
            cursor.execute(f"""
                SELECT COALESCE(SUM(o.total_amount), 0)
                FROM orders o
                WHERE o.status != 'cancelled' 
                AND DATE(o.created_at) = %s
            """, [today])
            daily_revenue = float(cursor.fetchone()[0])
            
            # Ingresos semanales
            week_ago = today - timedelta(days=7)
            cursor.execute(f"""
                SELECT COALESCE(SUM(o.total_amount), 0)
                FROM orders o
                WHERE o.status != 'cancelled' 
                AND DATE(o.created_at) >= %s
            """, [week_ago])
            weekly_revenue = float(cursor.fetchone()[0])
            
            # Ingresos mensuales
            month_ago = today - timedelta(days=30)
            cursor.execute(f"""
                SELECT COALESCE(SUM(o.total_amount), 0)
                FROM orders o
                WHERE o.status != 'cancelled' 
                AND DATE(o.created_at) >= %s
            """, [month_ago])
            monthly_revenue = float(cursor.fetchone()[0])
            
            # Ingresos anuales
            year_ago = today - timedelta(days=365)
            cursor.execute(f"""
                SELECT COALESCE(SUM(o.total_amount), 0)
                FROM orders o
                WHERE o.status != 'cancelled' 
                AND DATE(o.created_at) >= %s
            """, [year_ago])
            yearly_revenue = float(cursor.fetchone()[0])
            
            # Crecimiento de ingresos (comparar con mes anterior)
            two_months_ago = today - timedelta(days=60)
            cursor.execute(f"""
                SELECT COALESCE(SUM(o.total_amount), 0)
                FROM orders o
                WHERE o.status != 'cancelled' 
                AND DATE(o.created_at) >= %s AND DATE(o.created_at) < %s
            """, [two_months_ago, month_ago])
            previous_month_revenue = float(cursor.fetchone()[0])
            
            revenue_growth = ((monthly_revenue - previous_month_revenue) / previous_month_revenue * 100) if previous_month_revenue > 0 else 0
            
            cursor.close()
            conn.close()
            
            return RevenueStats(
                daily_revenue=daily_revenue,
                weekly_revenue=weekly_revenue,
                monthly_revenue=monthly_revenue,
                yearly_revenue=yearly_revenue,
                revenue_growth=revenue_growth
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo estadísticas de ingresos: {e}")
            return None

    @staticmethod
    def get_product_stats() -> ProductStats:
        """Obtener estadísticas de productos"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            # Total de productos
            cursor.execute("SELECT COUNT(*) FROM wines WHERE is_active = TRUE")
            total_products = cursor.fetchone()[0]
            
            # Productos con stock bajo (menos de 10)
            cursor.execute("SELECT COUNT(*) FROM wines WHERE stock_quantity < 10 AND is_active = TRUE")
            low_stock_products = cursor.fetchone()[0]
            
            # Productos sin stock
            cursor.execute("SELECT COUNT(*) FROM wines WHERE stock_quantity = 0 AND is_active = TRUE")
            out_of_stock_products = cursor.fetchone()[0]
            
            # Productos más vendidos
            cursor.execute("""
                SELECT w.name, w.id, SUM(oi.quantity) as total_sold, SUM(oi.total_price) as total_revenue
                FROM wines w
                JOIN order_items oi ON w.id = oi.wine_id
                JOIN orders o ON oi.order_id = o.id
                WHERE o.status != 'cancelled'
                GROUP BY w.id, w.name
                ORDER BY total_sold DESC
                LIMIT 10
            """)
            
            top_selling_products = []
            for row in cursor.fetchall():
                top_selling_products.append({
                    "name": row[0],
                    "id": row[1],
                    "total_sold": row[2],
                    "total_revenue": float(row[3])
                })
            
            # Distribución por categorías
            cursor.execute("""
                SELECT c.name, COUNT(w.id) as product_count
                FROM categories c
                LEFT JOIN wines w ON c.id = w.category_id AND w.is_active = TRUE
                WHERE c.is_active = TRUE
                GROUP BY c.id, c.name
            """)
            
            category_distribution = {}
            for row in cursor.fetchall():
                category_distribution[row[0]] = row[1]
            
            cursor.close()
            conn.close()
            
            return ProductStats(
                total_products=total_products,
                low_stock_products=low_stock_products,
                out_of_stock_products=out_of_stock_products,
                top_selling_products=top_selling_products,
                category_distribution=category_distribution
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo estadísticas de productos: {e}")
            return None

    @staticmethod
    def get_customer_stats() -> CustomerStats:
        """Obtener estadísticas de clientes"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            # Total de clientes
            cursor.execute("SELECT COUNT(*) FROM users WHERE role = 'customer'")
            total_customers = cursor.fetchone()[0]
            
            # Nuevos clientes este mes
            month_ago = date.today() - timedelta(days=30)
            cursor.execute("""
                SELECT COUNT(*) FROM users 
                WHERE role = 'customer' AND DATE(created_at) >= %s
            """, [month_ago])
            new_customers_this_month = cursor.fetchone()[0]
            
            # Clientes activos (que han comprado en los últimos 90 días)
            active_threshold = date.today() - timedelta(days=90)
            cursor.execute("""
                SELECT COUNT(DISTINCT o.user_id) FROM orders o
                WHERE o.status != 'cancelled' AND DATE(o.created_at) >= %s
            """, [active_threshold])
            active_customers = cursor.fetchone()[0]
            
            # Top clientes por gasto
            cursor.execute("""
                SELECT u.first_name, u.last_name, u.email,
                       COUNT(o.id) as total_orders,
                       SUM(o.total_amount) as total_spent
                FROM users u
                JOIN orders o ON u.id = o.user_id
                WHERE u.role = 'customer' AND o.status != 'cancelled'
                GROUP BY u.id, u.first_name, u.last_name, u.email
                ORDER BY total_spent DESC
                LIMIT 10
            """)
            
            top_customers = []
            for row in cursor.fetchall():
                top_customers.append({
                    "name": f"{row[0]} {row[1]}",
                    "email": row[2],
                    "total_orders": row[3],
                    "total_spent": float(row[4])
                })
            
            # Tasa de retención (clientes que han comprado más de una vez)
            cursor.execute("""
                SELECT COUNT(DISTINCT user_id) FROM (
                    SELECT user_id, COUNT(*) as order_count
                    FROM orders
                    WHERE status != 'cancelled'
                    GROUP BY user_id
                    HAVING COUNT(*) > 1
                ) repeat_customers
            """)
            repeat_customers = cursor.fetchone()[0]
            
            customer_retention_rate = (repeat_customers / total_customers * 100) if total_customers > 0 else 0
            
            cursor.close()
            conn.close()
            
            return CustomerStats(
                total_customers=total_customers,
                new_customers_this_month=new_customers_this_month,
                active_customers=active_customers,
                customer_retention_rate=customer_retention_rate,
                top_customers=top_customers
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo estadísticas de clientes: {e}")
            return None

    @staticmethod
    def get_order_stats() -> OrderStats:
        """Obtener estadísticas de pedidos"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            # Total de pedidos
            cursor.execute("SELECT COUNT(*) FROM orders")
            total_orders = cursor.fetchone()[0]
            
            # Pedidos por estado
            cursor.execute("""
                SELECT status, COUNT(*) as count
                FROM orders
                GROUP BY status
            """)
            
            status_counts = {}
            for row in cursor.fetchall():
                status_counts[row[0]] = row[1]
            
            pending_orders = status_counts.get('pending', 0)
            completed_orders = status_counts.get('completed', 0) + status_counts.get('delivered', 0)
            cancelled_orders = status_counts.get('cancelled', 0)
            
            # Tiempo promedio de procesamiento
            cursor.execute("""
                SELECT AVG(EXTRACT(EPOCH FROM (updated_at - created_at))/3600) as avg_hours
                FROM orders
                WHERE status IN ('completed', 'delivered')
            """)
            
            avg_processing_time = cursor.fetchone()[0] or 0
            
            cursor.close()
            conn.close()
            
            return OrderStats(
                total_orders=total_orders,
                pending_orders=pending_orders,
                completed_orders=completed_orders,
                cancelled_orders=cancelled_orders,
                average_processing_time=float(avg_processing_time)
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo estadísticas de pedidos: {e}")
            return None

    @staticmethod
    def get_revenue_chart(days: int = 30) -> List[TimeSeriesData]:
        """Obtener datos de ingresos para gráfico"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            
            # Obtener ingresos por día
            cursor.execute("""
                SELECT DATE(o.created_at) as date,
                       COALESCE(SUM(o.total_amount), 0) as revenue
                FROM orders o
                WHERE o.status != 'cancelled'
                AND o.created_at >= NOW() - INTERVAL '%s days'
                GROUP BY DATE(o.created_at)
                ORDER BY date
            """, [days])
            
            revenue_data = []
            for row in cursor.fetchall():
                revenue_data.append(TimeSeriesData(
                    date=row[0],
                    value=float(row[1]),
                    label=row[0].strftime("%Y-%m-%d")
                ))
            
            cursor.close()
            conn.close()
            
            return revenue_data
            
        except Exception as e:
            print(f"❌ Error obteniendo datos de ingresos: {e}")
            return []

    @staticmethod
    def get_dashboard_data(filters: AnalyticsFilter = None) -> DashboardData:
        """Obtener todos los datos del dashboard"""
        try:
            sales_stats = AnalyticsService.get_sales_stats(filters)
            revenue_stats = AnalyticsService.get_revenue_stats(filters)
            product_stats = AnalyticsService.get_product_stats()
            customer_stats = AnalyticsService.get_customer_stats()
            order_stats = AnalyticsService.get_order_stats()
            revenue_chart = AnalyticsService.get_revenue_chart()
            
            # Obtener pedidos recientes
            conn = get_db_connection()
            if conn:
                cursor = conn.cursor()
                cursor.execute("""
                    SELECT o.order_number, o.total_amount, o.status, o.created_at,
                           u.first_name, u.last_name
                    FROM orders o
                    JOIN users u ON o.user_id = u.id
                    ORDER BY o.created_at DESC
                    LIMIT 10
                """)
                
                recent_orders = []
                for row in cursor.fetchall():
                    recent_orders.append({
                        "order_number": row[0],
                        "total_amount": float(row[1]),
                        "status": row[2],
                        "created_at": row[3].isoformat(),
                        "customer_name": f"{row[4]} {row[5]}"
                    })
                
                cursor.close()
                conn.close()
            else:
                recent_orders = []
            
            return DashboardData(
                sales_stats=sales_stats,
                revenue_stats=revenue_stats,
                product_stats=product_stats,
                customer_stats=customer_stats,
                order_stats=order_stats,
                revenue_chart=revenue_chart,
                sales_chart=revenue_chart,  # Usar los mismos datos por ahora
                top_products=product_stats.top_selling_products if product_stats else [],
                recent_orders=recent_orders
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo datos del dashboard: {e}")
            return None 