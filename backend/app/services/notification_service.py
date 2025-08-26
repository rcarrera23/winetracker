import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.notification import NotificationCreate, EmailTemplateCreate, EmailLogCreate
from app.utils.database import execute_query, paginate_query

class NotificationService:
    """Servicio para manejo de notificaciones"""
    
    @staticmethod
    def create_notification(user_id: str, notification_type: str, title: str, 
                          message: str, related_id: str = None, related_type: str = None) -> dict:
        """Crear una nueva notificación"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            notification_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO notifications (id, user_id, type, title, message, related_id, related_type)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, (notification_id, user_id, notification_type, title, message, related_id, related_type))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Notificación creada: {title}")
            return {"success": True, "notification_id": notification_id}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_user_notifications(user_id: str, page: int = 1, limit: int = 20) -> dict:
        """Obtener notificaciones de un usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Contar total
            cursor.execute("""
                SELECT COUNT(*) FROM notifications WHERE user_id = %s
            """, (user_id,))
            total = cursor.fetchone()[0]
            
            # Contar no leídas
            cursor.execute("""
                SELECT COUNT(*) FROM notifications 
                WHERE user_id = %s AND is_read = FALSE
            """, (user_id,))
            unread_count = cursor.fetchone()[0]
            
            # Obtener notificaciones paginadas
            offset = (page - 1) * limit
            cursor.execute("""
                SELECT * FROM notifications 
                WHERE user_id = %s 
                ORDER BY created_at DESC 
                LIMIT %s OFFSET %s
            """, (user_id, limit, offset))
            
            notifications = cursor.fetchall()
            cursor.close()
            conn.close()
            
            # Formatear resultados
            notification_list = []
            for notif in notifications:
                notification_list.append({
                    "id": notif[0],
                    "user_id": notif[1],
                    "type": notif[2],
                    "title": notif[3],
                    "message": notif[4],
                    "is_read": notif[5],
                    "related_id": notif[6],
                    "related_type": notif[7],
                    "created_at": notif[8],
                    "updated_at": notif[9]
                })
            
            return {
                "success": True,
                "notifications": notification_list,
                "total": total,
                "unread_count": unread_count,
                "page": page,
                "limit": limit
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def mark_notification_as_read(notification_id: str, user_id: str) -> dict:
        """Marcar notificación como leída"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            cursor.execute("""
                UPDATE notifications SET is_read = TRUE, updated_at = %s 
                WHERE id = %s AND user_id = %s
            """, (datetime.now(), notification_id, user_id))
            
            if cursor.rowcount == 0:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Notificación no encontrada"}
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Notificación marcada como leída: {notification_id}")
            return {"success": True, "message": "Notificación marcada como leída"}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def mark_all_notifications_as_read(user_id: str) -> dict:
        """Marcar todas las notificaciones como leídas"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            cursor.execute("""
                UPDATE notifications SET is_read = TRUE, updated_at = %s 
                WHERE user_id = %s AND is_read = FALSE
            """, (datetime.now(), user_id))
            
            updated_count = cursor.rowcount
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ {updated_count} notificaciones marcadas como leídas")
            return {"success": True, "updated_count": updated_count}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def create_email_template(template_data: EmailTemplateCreate) -> dict:
        """Crear una nueva plantilla de email"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            template_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO email_templates (id, name, subject, html_template, text_template)
                VALUES (%s, %s, %s, %s, %s)
            """, (
                template_id, template_data.name, template_data.subject,
                template_data.html_template, template_data.text_template
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Plantilla de email creada: {template_data.name}")
            return {"success": True, "template_id": template_id}
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_email_template(template_name: str) -> Optional[dict]:
        """Obtener plantilla de email por nombre"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT * FROM email_templates 
                WHERE name = %s AND is_active = TRUE
            """, (template_name,))
            
            template = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if template:
                return {
                    "id": template[0],
                    "name": template[1],
                    "subject": template[2],
                    "html_template": template[3],
                    "text_template": template[4],
                    "is_active": template[5],
                    "created_at": template[6],
                    "updated_at": template[7]
                }
            
            return None
            
        except Exception as e:
            print(f"❌ Error obteniendo plantilla: {e}")
            return None
    
    @staticmethod
    def format_email_content(template: dict, variables: Dict[str, Any]) -> dict:
        """Formatear contenido de email con variables"""
        try:
            subject = template["subject"]
            html_content = template["html_template"]
            text_content = template["text_template"]
            
            # Reemplazar variables en el contenido
            for key, value in variables.items():
                placeholder = f"{{{{{key}}}}}"
                subject = subject.replace(placeholder, str(value))
                html_content = html_content.replace(placeholder, str(value))
                if text_content:
                    text_content = text_content.replace(placeholder, str(value))
            
            return {
                "subject": subject,
                "html_content": html_content,
                "text_content": text_content
            }
            
        except Exception as e:
            return {"error": f"Error formateando contenido: {str(e)}"}
    
    @staticmethod
    def send_email_notification(user_id: str, email_type: str, template_name: str, 
                              variables: Dict[str, Any], recipient_email: str) -> dict:
        """Enviar notificación por email"""
        try:
            # Obtener plantilla
            template = NotificationService.get_email_template(template_name)
            if not template:
                return {"success": False, "error": "Plantilla no encontrada"}
            
            # Formatear contenido
            formatted_content = NotificationService.format_email_content(template, variables)
            if "error" in formatted_content:
                return {"success": False, "error": formatted_content["error"]}
            
            # Registrar en logs (simulación de envío)
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            log_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO email_logs (id, user_id, template_id, email_type, recipient_email, 
                                      subject, content, status, sent_at)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                log_id, user_id, template["id"], email_type, recipient_email,
                formatted_content["subject"], formatted_content["html_content"],
                "sent", datetime.now()
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Email enviado: {email_type} a {recipient_email}")
            return {
                "success": True,
                "log_id": log_id,
                "message": "Email enviado correctamente"
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_email_logs(page: int = 1, limit: int = 20) -> dict:
        """Obtener logs de emails"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión"}
            
            cursor = conn.cursor()
            
            # Contar total
            cursor.execute("SELECT COUNT(*) FROM email_logs")
            total = cursor.fetchone()[0]
            
            # Obtener logs paginados
            offset = (page - 1) * limit
            cursor.execute("""
                SELECT el.*, et.name as template_name
                FROM email_logs el
                LEFT JOIN email_templates et ON el.template_id = et.id
                ORDER BY el.created_at DESC 
                LIMIT %s OFFSET %s
            """, (limit, offset))
            
            logs = cursor.fetchall()
            cursor.close()
            conn.close()
            
            # Formatear resultados
            log_list = []
            for log in logs:
                log_list.append({
                    "id": log[0],
                    "user_id": log[1],
                    "template_id": log[2],
                    "template_name": log[9],
                    "email_type": log[3],
                    "recipient_email": log[4],
                    "subject": log[5],
                    "content": log[6],
                    "status": log[7],
                    "sent_at": log[8],
                    "created_at": log[10]
                })
            
            return {
                "success": True,
                "email_logs": log_list,
                "total": total,
                "page": page,
                "limit": limit
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def create_order_notification(order_id: str, user_id: str, order_number: str, 
                                total_amount: float) -> dict:
        """Crear notificación automática para pedido"""
        try:
            # Crear notificación en-app
            notification_result = NotificationService.create_notification(
                user_id=user_id,
                notification_type="order_created",
                title="Pedido Confirmado",
                message=f"Tu pedido #{order_number} ha sido confirmado por un total de ${total_amount:.2f}",
                related_id=order_id,
                related_type="order"
            )
            
            # Enviar email de confirmación
            email_variables = {
                "order_number": order_number,
                "total_amount": f"${total_amount:.2f}",
                "user_name": "Usuario"  # Se podría obtener del usuario
            }
            
            email_result = NotificationService.send_email_notification(
                user_id=user_id,
                email_type="order_confirmation",
                template_name="order_confirmation",
                variables=email_variables,
                recipient_email="user@example.com"  # Se podría obtener del usuario
            )
            
            return {
                "success": True,
                "notification": notification_result,
                "email": email_result
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"} 