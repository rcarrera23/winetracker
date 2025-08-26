import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from decimal import Decimal
from app.core.database import get_db_connection
from app.models.discount import CouponCreate, CouponUpdate, PromotionCreate, PromotionUpdate
from app.utils.database import execute_query, paginate_query

def safe_float(value) -> float:
    """Convertir valor a float de manera segura, manejando Decimal y otros tipos"""
    if value is None:
        return 0.0
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, (int, float)):
        return float(value)
    try:
        return float(value)
    except (ValueError, TypeError):
        return 0.0

class DiscountService:
    """Servicio para manejo de descuentos"""
    
    @staticmethod
    def create_coupon(coupon_data: CouponCreate) -> dict:
        """Crear un nuevo cupón"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Verificar si el código ya existe
            cursor.execute("SELECT id FROM coupons WHERE code = %s", (coupon_data.code,))
            if cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "El código de cupón ya existe"}
            
            coupon_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO coupons (id, code, name, description, discount_type, discount_value,
                                  min_order_amount, max_discount_amount, usage_limit, valid_until)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                coupon_id, coupon_data.code, coupon_data.name, coupon_data.description,
                coupon_data.discount_type, coupon_data.discount_value, coupon_data.min_order_amount,
                coupon_data.max_discount_amount, coupon_data.usage_limit, coupon_data.valid_until
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Cupón creado: {coupon_data.code}")
            return {"success": True, "coupon_id": coupon_id}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def validate_coupon_public(code: str, order_amount: float) -> dict:
        """Validar un cupón sin verificar usuario (para checkout público)"""
        try:
            print(f"🔍 validate_coupon_public - Iniciando validación para código: {code}")
            print(f"🔍 validate_coupon_public - Monto de orden: {order_amount} (tipo: {type(order_amount)})")
            
            # Convertir order_amount a float de manera segura
            if isinstance(order_amount, Decimal):
                order_amount = float(order_amount)
            elif not isinstance(order_amount, (int, float)):
                order_amount = float(order_amount)
            
            print(f"🔍 validate_coupon_public - order_amount convertido: {order_amount} (tipo: {type(order_amount)})")
            
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Obtener cupón
            cursor.execute("""
                SELECT * FROM coupons WHERE code = %s AND is_active = TRUE
            """, (code,))
            
            coupon = cursor.fetchone()
            if not coupon:
                return {"success": False, "error": "Cupón no encontrado o inactivo"}
            
            print(f"🔍 validate_coupon_public - Cupón encontrado: {coupon}")
            print(f"🔍 validate_coupon_public - discount_value: {coupon[5]} (tipo: {type(coupon[5])})")
            print(f"🔍 validate_coupon_public - min_order_amount: {coupon[6]} (tipo: {type(coupon[6])})")
            
            # Verificar validez temporal
            now = datetime.now()
            if coupon[12] and now > coupon[12]:  # valid_until
                return {"success": False, "error": "Cupón expirado"}
            
            # Verificar monto mínimo
            min_amount = safe_float(coupon[6])  # min_order_amount
            print(f"🔍 validate_coupon_public - min_amount convertido: {min_amount} (tipo: {type(min_amount)})")
            if order_amount < min_amount:
                return {"success": False, "error": f"Monto mínimo requerido: ${min_amount}"}
            
            # Verificar límite de uso
            if coupon[9] and coupon[8] >= coupon[9]:  # used_count >= usage_limit
                return {"success": False, "error": "Cupón agotado"}
            
            # Calcular descuento
            discount_amount = 0
            discount_value = safe_float(coupon[5])  # discount_value
            print(f"🔍 validate_coupon_public - discount_value convertido: {discount_value} (tipo: {type(discount_value)})")
            
            if coupon[4] == "percentage":  # discount_type
                print(f"🔍 validate_coupon_public - Es descuento porcentual")
                # Hacer el cálculo paso a paso
                percentage = discount_value / 100
                print(f"🔍 validate_coupon_public - percentage: {percentage}")
                
                discount_amount = order_amount * percentage
                print(f"🔍 validate_coupon_public - discount_amount calculado: {discount_amount}")
                
                if coupon[7]:  # max_discount_amount
                    max_discount = safe_float(coupon[7])
                    discount_amount = min(discount_amount, max_discount)
            else:  # fixed
                print(f"🔍 validate_coupon_public - Es descuento fijo")
                discount_amount = discount_value
            
            final_amount = order_amount - discount_amount
            
            print(f"🔍 validate_coupon_public - Descuento calculado: {discount_amount}")
            print(f"🔍 validate_coupon_public - Monto final: {final_amount}")
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "is_valid": True,
                "discount_amount": round(discount_amount, 2),
                "final_amount": round(final_amount, 2),
                "message": f"Cupón válido: ${round(discount_amount, 2)} de descuento",
                "coupon": {
                    "id": coupon[0],
                    "code": coupon[1],
                    "name": coupon[2],
                    "discount_type": coupon[4],
                    "discount_value": discount_value,
                    "min_order_amount": min_amount,
                    "max_discount_amount": safe_float(coupon[7]) if coupon[7] else None,
                    "usage_limit": coupon[8],
                    "used_count": coupon[9],
                    "valid_from": coupon[11],
                    "valid_until": coupon[12]
                }
            }
            
        except Exception as e:
            print(f"❌ Error validando cupón público: {e}")
            import traceback
            traceback.print_exc()
            return {"success": False, "error": f"Error interno: {str(e)}"}

    @staticmethod
    def validate_coupon(code: str, order_amount: float, user_id: str) -> dict:
        """Validar un cupón"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Obtener cupón
            cursor.execute("""
                SELECT * FROM coupons WHERE code = %s AND is_active = TRUE
            """, (code,))
            
            coupon = cursor.fetchone()
            if not coupon:
                return {"success": False, "error": "Cupón no encontrado o inactivo"}
            
            # Verificar validez temporal
            now = datetime.now()
            if coupon[12] and now > coupon[12]:  # valid_until
                return {"success": False, "error": "Cupón expirado"}
            
            # Verificar monto mínimo
            if order_amount < coupon[6]:  # min_order_amount
                return {"success": False, "error": f"Monto mínimo requerido: ${coupon[6]}"}
            
            # Verificar límite de uso
            if coupon[9] and coupon[8] >= coupon[9]:  # used_count >= usage_limit
                return {"success": False, "error": "Cupón agotado"}
            
            # Verificar si el usuario ya usó este cupón
            cursor.execute("""
                SELECT COUNT(*) FROM user_coupons 
                WHERE user_id = %s AND coupon_id = %s
            """, (user_id, coupon[0]))
            
            if cursor.fetchone()[0] > 0:
                return {"success": False, "error": "Ya has usado este cupón"}
            
            # Calcular descuento
            discount_amount = 0
            if coupon[4] == "percentage":  # discount_type
                discount_amount = order_amount * (coupon[5] / 100)  # discount_value
                if coupon[7]:  # max_discount_amount
                    discount_amount = min(discount_amount, coupon[7])
            else:  # fixed
                discount_amount = coupon[5]  # discount_value
            
            final_amount = order_amount - discount_amount
            
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "is_valid": True,
                "discount_amount": discount_amount,
                "final_amount": final_amount,
                "message": "Cupón válido",
                "coupon": {
                    "id": coupon[0],
                    "code": coupon[1],
                    "name": coupon[2],
                    "description": coupon[3],
                    "discount_type": coupon[4],
                    "discount_value": coupon[5],
                    "min_order_amount": coupon[6],
                    "max_discount_amount": coupon[7],
                    "usage_limit": coupon[8],
                    "used_count": coupon[9],
                    "is_active": coupon[10],
                    "valid_from": coupon[11],
                    "valid_until": coupon[12]
                }
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def apply_coupon_to_order(order_id: str, coupon_id: str, user_id: str, discount_amount: float) -> dict:
        """Aplicar cupón a un pedido"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Registrar uso del cupón
            usage_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO user_coupons (id, user_id, coupon_id, order_id, discount_amount)
                VALUES (%s, %s, %s, %s, %s)
            """, (usage_id, user_id, coupon_id, order_id, discount_amount))
            
            # Incrementar contador de uso
            cursor.execute("""
                UPDATE coupons SET used_count = used_count + 1 WHERE id = %s
            """, (coupon_id,))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Cupón aplicado al pedido: {order_id}")
            return {"success": True, "message": "Cupón aplicado correctamente"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def create_promotion(promotion_data: PromotionCreate) -> dict:
        """Crear una nueva promoción"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            promotion_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO promotions (id, name, description, promotion_type, discount_percentage,
                                     min_quantity, free_quantity, category_id, valid_until)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                promotion_id, promotion_data.name, promotion_data.description,
                promotion_data.promotion_type, promotion_data.discount_percentage,
                promotion_data.min_quantity, promotion_data.free_quantity,
                promotion_data.category_id, promotion_data.valid_until
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Promoción creada: {promotion_data.name}")
            return {"success": True, "promotion_id": promotion_id}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_active_promotions() -> dict:
        """Obtener promociones activas"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT p.*, c.name as category_name
                FROM promotions p
                LEFT JOIN categories c ON p.category_id = c.id
                WHERE p.is_active = TRUE AND (p.valid_until IS NULL OR p.valid_until > NOW())
                ORDER BY p.created_at DESC
            """)
            
            promotions = cursor.fetchall()
            cursor.close()
            conn.close()
            
            # Formatear resultados
            promotion_list = []
            for promo in promotions:
                promotion_list.append({
                    "id": promo[0],
                    "name": promo[1],
                    "description": promo[2],
                    "promotion_type": promo[3],
                    "discount_percentage": promo[4],
                    "min_quantity": promo[5],
                    "free_quantity": promo[6],
                    "category_id": promo[7],
                    "category_name": promo[8],
                    "is_active": promo[9],
                    "valid_from": promo[10],
                    "valid_until": promo[11],
                    "created_at": promo[12],
                    "updated_at": promo[13]
                })
            
            return {
                "success": True,
                "promotions": promotion_list
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def calculate_order_discounts(order_items: List[Dict], coupon_code: str = None) -> dict:
        """Calcular descuentos para un pedido"""
        try:
            total_amount = sum(item["total_price"] for item in order_items)
            applied_discounts = []
            final_amount = total_amount
            
            # Aplicar promociones automáticas
            promotions = DiscountService.get_active_promotions()
            if promotions["success"]:
                for promo in promotions["promotions"]:
                    if promo["promotion_type"] == "buy_x_get_y":
                        # Lógica para compra X obtén Y
                        pass
                    elif promo["promotion_type"] == "bundle_discount":
                        # Lógica para descuento por paquete
                        pass
                    elif promo["promotion_type"] == "category_discount":
                        # Lógica para descuento por categoría
                        pass
            
            # Aplicar cupón si se proporciona
            if coupon_code:
                coupon_result = DiscountService.validate_coupon(coupon_code, final_amount, "user_id")
                if coupon_result["success"] and coupon_result["is_valid"]:
                    applied_discounts.append({
                        "type": "coupon",
                        "code": coupon_code,
                        "amount": coupon_result["discount_amount"]
                    })
                    final_amount = coupon_result["final_amount"]
            
            return {
                "success": True,
                "original_amount": total_amount,
                "applied_discounts": applied_discounts,
                "final_amount": final_amount,
                "total_discount": total_amount - final_amount
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def update_coupon(coupon_id: str, update_data: CouponUpdate) -> dict:
        """Actualizar un cupón existente"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Verificar si el cupón existe
            cursor.execute("SELECT id FROM coupons WHERE id = %s", (coupon_id,))
            if not cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "Cupón no encontrado"}
            
            # Construir query de actualización dinámicamente
            update_fields = []
            update_values = []
            
            if update_data.name is not None:
                update_fields.append("name = %s")
                update_values.append(update_data.name)
            
            if update_data.description is not None:
                update_fields.append("description = %s")
                update_values.append(update_data.description)
            
            if update_data.discount_type is not None:
                update_fields.append("discount_type = %s")
                update_values.append(update_data.discount_type)
            
            if update_data.discount_value is not None:
                update_fields.append("discount_value = %s")
                update_values.append(update_data.discount_value)
            
            if update_data.min_order_amount is not None:
                update_fields.append("min_order_amount = %s")
                update_values.append(update_data.min_order_amount)
            
            if update_data.max_discount_amount is not None:
                update_fields.append("max_discount_amount = %s")
                update_values.append(update_data.max_discount_amount)
            
            if update_data.usage_limit is not None:
                update_fields.append("usage_limit = %s")
                update_values.append(update_data.usage_limit)
            
            if update_data.valid_until is not None:
                update_fields.append("valid_until = %s")
                update_values.append(update_data.valid_until)
            
            if update_data.is_active is not None:
                update_fields.append("is_active = %s")
                update_values.append(update_data.is_active)
            
            if not update_fields:
                cursor.close()
                conn.close()
                return {"success": False, "error": "No hay campos para actualizar"}
            
            # Agregar ID al final de los valores
            update_values.append(coupon_id)
            
            # Ejecutar actualización
            query = f"""
                UPDATE coupons 
                SET {', '.join(update_fields)}, updated_at = NOW()
                WHERE id = %s
            """
            
            cursor.execute(query, update_values)
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Cupón actualizado: {coupon_id}")
            return {"success": True, "message": "Cupón actualizado exitosamente"}
            
        except Exception as e:
            print(f"❌ Error actualizando cupón: {e}")
            return {"success": False, "error": f"Error interno: {str(e)}"}

    @staticmethod
    def get_coupons(page: int = 1, limit: int = 20) -> dict:
        """Obtener lista de cupones con paginación"""
        try:
            print(f"🔍 get_coupons - Iniciando con page={page}, limit={limit}")
            
            conn = get_db_connection()
            if not conn:
                print("❌ get_coupons - Error de conexión a BD")
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Contar total de cupones
            cursor.execute("SELECT COUNT(*) FROM coupons")
            total_count = cursor.fetchone()[0]
            print(f"🔍 get_coupons - Total de cupones en BD: {total_count}")
            
            # Calcular offset para paginación
            offset = (page - 1) * limit
            print(f"🔍 get_coupons - Offset: {offset}")
            
            # Obtener cupones con paginación
            cursor.execute("""
                SELECT * FROM coupons 
                ORDER BY created_at DESC 
                LIMIT %s OFFSET %s
            """, (limit, offset))
            
            coupons = cursor.fetchall()
            print(f"🔍 get_coupons - Cupones obtenidos de BD: {len(coupons)}")
            
            cursor.close()
            conn.close()
            
            # Convertir a formato de respuesta
            coupon_list = []
            for i, coupon in enumerate(coupons):
                print(f"🔍 get_coupons - Procesando cupón {i+1}: {coupon[1]} (Active: {coupon[10]})")
                coupon_list.append({
                    "id": coupon[0],
                    "code": coupon[1],
                    "name": coupon[2],
                    "description": coupon[3],
                    "discount_type": coupon[4],
                    "discount_value": coupon[5],
                    "min_order_amount": coupon[6],
                    "max_discount_amount": coupon[7],
                    "usage_limit": coupon[8],
                    "used_count": coupon[9],
                    "is_active": coupon[10],
                    "valid_from": coupon[11],
                    "valid_until": coupon[12],
                    "created_at": coupon[13],
                    "updated_at": coupon[14]
                })
            
            result = {
                "success": True,
                "coupons": coupon_list,
                "total": total_count,
                "page": page,
                "limit": limit,
                "pages": (total_count + limit - 1) // limit
            }
            
            print(f"🔍 get_coupons - Resultado final: {len(coupon_list)} cupones, success: {result['success']}")
            return result
            
        except Exception as e:
            print(f"❌ Error obteniendo cupones: {e}")
            return {"success": False, "error": f"Error interno: {str(e)}"}

    @staticmethod
    def get_coupon_by_id(coupon_id: str) -> Optional[dict]:
        """Obtener cupón por ID"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            cursor.execute("SELECT * FROM coupons WHERE id = %s", (coupon_id,))
            
            coupon = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if coupon:
                return {
                    "id": coupon[0],
                    "code": coupon[1],
                    "name": coupon[2],
                    "description": coupon[3],
                    "discount_type": coupon[4],
                    "discount_value": coupon[5],
                    "min_order_amount": coupon[6],
                    "max_discount_amount": coupon[7],
                    "usage_limit": coupon[8],
                    "used_count": coupon[9],
                    "is_active": coupon[10],
                    "valid_from": coupon[11],
                    "valid_until": coupon[12],
                    "created_at": coupon[13],
                    "updated_at": coupon[14]
                }
            
            return None
            
        except Exception as e:
            print(f"❌ Error obteniendo cupón: {e}")
            return None

    @staticmethod
    def delete_coupon(coupon_id: str) -> dict:
        """Eliminar un cupón de la base de datos"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Verificar si el cupón existe
            cursor.execute("SELECT id FROM coupons WHERE id = %s", (coupon_id,))
            if not cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "Cupón no encontrado"}
            
            # Eliminar el cupón
            cursor.execute("DELETE FROM coupons WHERE id = %s", (coupon_id,))
            conn.commit()
            
            cursor.close()
            conn.close()
            
            print(f"✅ Cupón {coupon_id} eliminado exitosamente")
            return {"success": True, "message": "Cupón eliminado exitosamente"}
            
        except Exception as e:
            print(f"❌ Error eliminando cupón: {e}")
            return {"success": False, "error": f"Error interno: {str(e)}"} 