import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.order import OrderCreate, OrderUpdate, OrderResponse
from app.utils.database import execute_query, paginate_query
from app.utils.helpers import generate_order_number

class OrderService:
    """Servicio para manejo de pedidos"""
    
    @staticmethod
    def create_order(user_id: str, order_data: OrderCreate, cart_items: List[Dict]) -> dict:
        """Crear un nuevo pedido"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Generar número de pedido único
            order_number = generate_order_number()
            order_id = str(uuid.uuid4())
            
            # Calcular total del pedido
            total_amount = sum(item["total_price"] for item in cart_items)
            
            # Crear pedido
            cursor.execute("""
                INSERT INTO orders (id, user_id, order_number, status, total_amount, 
                                 shipping_address, billing_address, payment_method, notes)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                order_id, user_id, order_number, "pending", total_amount,
                order_data.shipping_address, order_data.billing_address,
                order_data.payment_method, order_data.notes
            ))
            
            # Crear items del pedido
            for item in cart_items:
                item_id = str(uuid.uuid4())
                cursor.execute("""
                    INSERT INTO order_items (id, order_id, wine_id, quantity, unit_price, total_price)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, (
                    item_id, order_id, item["wine_id"], item["quantity"],
                    item["wine_price"], item["total_price"]  # Cambiar unit_price por wine_price
                ))
                
                # Actualizar stock
                cursor.execute("""
                    UPDATE wines SET stock_quantity = stock_quantity - %s 
                    WHERE id = %s
                """, (item["quantity"], item["wine_id"]))
            
            # Limpiar carrito
            cursor.execute("DELETE FROM cart_items WHERE user_id = %s", (user_id,))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Pedido creado: {order_number}")
            return {
                "success": True,
                "order_id": order_id,
                "order_number": order_number,
                "total_amount": total_amount
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_order_by_id(order_id: str) -> Optional[dict]:
        """Obtener pedido por ID"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            # Obtener pedido
            cursor.execute("""
                SELECT o.*, u.first_name, u.last_name, u.email
                FROM orders o
                JOIN users u ON o.user_id = u.id
                WHERE o.id = %s
            """, (order_id,))
            
            order = cursor.fetchone()
            if not order:
                cursor.close()
                conn.close()
                return None
            
            # Obtener items del pedido
            cursor.execute("""
                SELECT oi.id, oi.order_id, oi.wine_id, oi.quantity, 
                       oi.unit_price, oi.total_price, oi.created_at, w.name as wine_name
                FROM order_items oi
                JOIN wines w ON oi.wine_id = w.id
                WHERE oi.order_id = %s
            """, (order_id,))
            
            items = cursor.fetchall()
            cursor.close()
            conn.close()
            
            # Formatear respuesta
            order_items = []
            for item in items:
                order_items.append({
                    "id": item[0],
                    "order_id": item[1],
                    "wine_id": item[2],
                    "quantity": item[3],
                    "unit_price": float(item[4]),
                    "total_price": float(item[5]),
                    "created_at": item[6],
                    "wine_name": item[7]
                })
            
            return {
                "id": order[0],
                "user_id": order[1],
                "order_number": order[2],
                "status": order[3],
                "total_amount": order[4],
                "shipping_address": order[5],
                "billing_address": order[6],
                "payment_method": order[7],
                "payment_status": order[8],
                "notes": order[9],
                "created_at": order[10],
                "updated_at": order[11],
                "user_name": f"{order[12]} {order[13]}",
                "user_email": order[14],
                "items": order_items
            }
            
        except Exception as e:
            print(f"❌ Error obteniendo pedido: {e}")
            return None
    
    @staticmethod
    def get_user_orders(user_id: str, page: int = 1, limit: int = 20) -> dict:
        """Obtener pedidos de un usuario específico"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Contar total de pedidos del usuario
            cursor.execute("SELECT COUNT(*) FROM orders WHERE user_id = %s", (user_id,))
            total = cursor.fetchone()[0]
            
            # Obtener pedidos paginados del usuario
            offset = (page - 1) * limit
            cursor.execute("""
                SELECT * FROM orders 
                WHERE user_id = %s 
                ORDER BY created_at DESC 
                LIMIT %s OFFSET %s
            """, (user_id, limit, offset))
            
            orders = cursor.fetchall()
            
            # Formatear resultados
            order_list = []
            for order in orders:
                # Obtener items del pedido
                cursor.execute("""
                    SELECT oi.id, oi.wine_id, w.name as wine_name, oi.quantity, 
                           oi.unit_price, oi.total_price, oi.created_at
                    FROM order_items oi
                    JOIN wines w ON oi.wine_id = w.id
                    WHERE oi.order_id = %s
                """, (order[0],))
                
                items = cursor.fetchall()
                
                items_list = []
                for item in items:
                    items_list.append({
                        "id": item[0],
                        "order_id": order[0],  # Agregar order_id
                        "wine_id": item[1],
                        "wine_name": item[2],
                        "quantity": item[3],
                        "unit_price": float(item[4]),
                        "total_price": float(item[5]),
                        "created_at": item[6]
                    })
                
                order_list.append({
                    "id": order[0],
                    "user_id": order[1],
                    "order_number": order[2],
                    "status": order[3],
                    "total_amount": order[4],
                    "shipping_address": order[5],
                    "billing_address": order[6],
                    "payment_method": order[7],
                    "payment_status": order[8],
                    "notes": order[9],
                    "created_at": order[10],
                    "updated_at": order[11],
                    "items": items_list
                })
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "orders": order_list,
                "total": total,
                "page": page,
                "limit": limit
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_all_orders(page: int = 1, limit: int = 20) -> dict:
        """Obtener todos los pedidos (para admin)"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Contar total
            cursor.execute("SELECT COUNT(*) FROM orders")
            total = cursor.fetchone()[0]
            
            # Obtener pedidos paginados
            offset = (page - 1) * limit
            
            cursor.execute("""
                SELECT o.*, u.first_name, u.last_name, u.email
                FROM orders o
                JOIN users u ON o.user_id = u.id
                ORDER BY o.created_at DESC 
                LIMIT %s OFFSET %s
            """, (limit, offset))
            
            orders = cursor.fetchall()
            
            # Formatear resultados
            order_list = []
            for order in orders:
                # Obtener items del pedido
                cursor.execute("""
                    SELECT oi.id, oi.wine_id, w.name as wine_name, oi.quantity, 
                           oi.unit_price, oi.total_price, oi.created_at
                    FROM order_items oi
                    JOIN wines w ON oi.wine_id = w.id
                    WHERE oi.order_id = %s
                """, (order[0],))
                
                items = cursor.fetchall()
                
                items_list = []
                for item in items:
                    items_list.append({
                        "id": item[0],
                        "order_id": order[0],  # Agregar order_id
                        "wine_id": item[1],
                        "wine_name": item[2],
                        "quantity": item[3],
                        "unit_price": float(item[4]),
                        "total_price": float(item[5]),
                        "created_at": item[6]
                    })
                
                order_list.append({
                    "id": order[0],
                    "user_id": order[1],
                    "order_number": order[2],
                    "status": order[3],
                    "total_amount": order[4],
                    "shipping_address": order[5],
                    "billing_address": order[6],
                    "payment_method": order[7],
                    "payment_status": order[8],
                    "notes": order[9],
                    "created_at": order[10],
                    "updated_at": order[11],
                    "customer_name": f"{order[12]} {order[13]}",  # first_name + last_name
                    "customer_email": order[14],
                    "items": items_list
                })
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "orders": order_list,
                "total": total,
                "page": page,
                "limit": limit
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}

    @staticmethod
    def update_order_status(order_id: str, new_status: str) -> dict:
        """Actualizar el estado de un pedido"""
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            
            # Verificar que el pedido existe
            cursor.execute(
                "SELECT id FROM orders WHERE id = %s",
                (order_id,)
            )
            order = cursor.fetchone()
            
            if not order:
                return {"success": False, "error": "Pedido no encontrado"}
            
            # Validar el estado
            valid_statuses = ["pending", "processing", "shipped", "delivered", "cancelled"]
            if new_status not in valid_statuses:
                return {"success": False, "error": "Estado no válido"}
            
            # Actualizar el estado
            cursor.execute(
                "UPDATE orders SET status = %s, updated_at = NOW() WHERE id = %s",
                (new_status, order_id)
            )
            conn.commit()
            
            cursor.close()
            conn.close()
            
            return {"success": True, "message": "Estado actualizado exitosamente"}
            
        except Exception as e:
            return {"success": False, "error": f"Error actualizando estado: {str(e)}"}
    
    @staticmethod
    def get_cart_items(user_id: str) -> dict:
        """Obtener items del carrito de un usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT ci.id, ci.wine_id, ci.quantity, ci.created_at, ci.updated_at,
                       w.name as wine_name, w.price as wine_price
                FROM cart_items ci
                JOIN wines w ON ci.wine_id = w.id
                WHERE ci.user_id = %s
            """, (user_id,))
            
            items = cursor.fetchall()
            cursor.close()
            conn.close()
            
            # Formatear resultados
            cart_items = []
            total_amount = 0
            
            for item in items:
                total_price = item[2] * item[6]  # quantity * wine_price
                cart_items.append({
                    "id": item[0],
                    "wine_id": item[1],
                    "wine_name": item[5],
                    "wine_price": item[6],
                    "unit_price": item[6],  # Agregar unit_price
                    "quantity": item[2],
                    "total_price": total_price,
                    "created_at": item[3],
                    "updated_at": item[4]
                })
                total_amount += total_price
            
            return {
                "success": True,
                "items": cart_items,
                "total_items": len(cart_items),
                "total_amount": total_amount
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def add_to_cart(user_id: str, wine_id: str, quantity: int = 1) -> dict:
        """Agregar item al carrito"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Verificar si el vino existe y tiene stock
            cursor.execute("""
                SELECT id, name, price, stock_quantity FROM wines 
                WHERE id = %s AND is_active = TRUE
            """, (wine_id,))
            
            wine = cursor.fetchone()
            if not wine:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Vino no encontrado"}
            
            if wine[3] < quantity:  # stock_quantity
                cursor.close()
                conn.close()
                return {"success": False, "error": "Stock insuficiente"}
            
            # Verificar si ya existe en el carrito
            cursor.execute("""
                SELECT id, quantity FROM cart_items 
                WHERE user_id = %s AND wine_id = %s
            """, (user_id, wine_id))
            
            existing_item = cursor.fetchone()
            
            if existing_item:
                # Actualizar cantidad
                new_quantity = existing_item[1] + quantity
                cursor.execute("""
                    UPDATE cart_items SET quantity = %s, updated_at = %s 
                    WHERE id = %s
                """, (new_quantity, datetime.now(), existing_item[0]))
            else:
                # Agregar nuevo item
                item_id = str(uuid.uuid4())
                cursor.execute("""
                    INSERT INTO cart_items (id, user_id, wine_id, quantity)
                    VALUES (%s, %s, %s, %s)
                """, (item_id, user_id, wine_id, quantity))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Item agregado al carrito: {wine[1]}")
            return {"success": True, "message": "Item agregado al carrito"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"} 
    
    @staticmethod
    def update_cart_item_quantity(user_id: str, item_id: str, quantity: int) -> dict:
        """Actualizar cantidad de item en carrito"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Verificar que el item existe y pertenece al usuario
            cursor.execute("""
                SELECT ci.wine_id, w.stock_quantity, w.name
                FROM cart_items ci
                JOIN wines w ON ci.wine_id = w.id
                WHERE ci.id = %s AND ci.user_id = %s
            """, (item_id, user_id))
            
            item = cursor.fetchone()
            if not item:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Item no encontrado"}
            
            # Verificar stock disponible
            if item[1] < quantity:  # stock_quantity
                cursor.close()
                conn.close()
                return {"success": False, "error": f"Stock insuficiente. Disponible: {item[1]}"}
            
            if quantity <= 0:
                # Si cantidad es 0 o menor, remover item
                cursor.execute("DELETE FROM cart_items WHERE id = %s", (item_id,))
            else:
                # Actualizar cantidad
                cursor.execute("""
                    UPDATE cart_items SET quantity = %s, updated_at = %s 
                    WHERE id = %s
                """, (quantity, datetime.now(), item_id))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Cantidad actualizada para {item[2]}: {quantity}")
            print(f"🔍 Debug - item_id: {item_id}, user_id: {user_id}, quantity: {quantity}")
            return {"success": True, "message": "Cantidad actualizada"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def remove_from_cart(user_id: str, item_id: str) -> dict:
        """Remover item del carrito"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Verificar que el item existe y pertenece al usuario
            cursor.execute("""
                SELECT w.name FROM cart_items ci
                JOIN wines w ON ci.wine_id = w.id
                WHERE ci.id = %s AND ci.user_id = %s
            """, (item_id, user_id))
            
            item = cursor.fetchone()
            if not item:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Item no encontrado"}
            
            # Remover item
            cursor.execute("DELETE FROM cart_items WHERE id = %s", (item_id,))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Item removido del carrito: {item[0]}")
            return {"success": True, "message": "Item removido del carrito"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def clear_cart(user_id: str) -> dict:
        """Vaciar carrito del usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Contar items antes de vaciar
            cursor.execute("SELECT COUNT(*) FROM cart_items WHERE user_id = %s", (user_id,))
            item_count = cursor.fetchone()[0]
            
            # Vaciar carrito
            cursor.execute("DELETE FROM cart_items WHERE user_id = %s", (user_id,))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Carrito vaciado: {item_count} items removidos")
            return {"success": True, "message": "Carrito vaciado"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"} 