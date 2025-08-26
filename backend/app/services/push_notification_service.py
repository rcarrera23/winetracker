import json
import uuid
from datetime import datetime
from typing import List, Optional, Dict, Any
from firebase_admin import credentials, messaging, initialize_app
from firebase_admin.messaging import Message, Notification, AndroidConfig, APNSConfig
from app.core.database import get_db_connection
from app.models.push_notification import (
    PushNotificationCreate, 
    DeviceTokenCreate,
    NotificationBatchCreate,
    NotificationTestRequest
)

class PushNotificationService:
    """Servicio para manejar notificaciones push con Firebase"""
    
    def __init__(self):
        self._initialize_firebase()
    
    def _initialize_firebase(self):
        """Inicializar Firebase Admin SDK"""
        try:
            # En producción, usar credenciales reales
            # cred = credentials.Certificate('path/to/serviceAccountKey.json')
            
            # Para desarrollo, usar credenciales por defecto
            initialize_app()
            print("✅ Firebase Admin SDK inicializado")
        except Exception as e:
            print(f"⚠️ Firebase Admin SDK ya inicializado o error: {e}")
    
    def register_device_token(self, token_data: DeviceTokenCreate) -> Dict[str, Any]:
        """Registrar token de dispositivo"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "No se pudo conectar a la base de datos"}
            
            cursor = conn.cursor()
            
            # Verificar si el token ya existe
            cursor.execute("""
                SELECT id FROM device_tokens 
                WHERE fcm_token = %s AND user_id = %s
            """, [token_data.fcm_token, token_data.user_id])
            
            existing_token = cursor.fetchone()
            
            if existing_token:
                # Actualizar token existente
                cursor.execute("""
                    UPDATE device_tokens 
                    SET platform = %s, device_id = %s, app_version = %s, 
                        os_version = %s, is_active = %s, updated_at = CURRENT_TIMESTAMP
                    WHERE fcm_token = %s AND user_id = %s
                """, [
                    token_data.platform,
                    token_data.device_id,
                    token_data.app_version,
                    token_data.os_version,
                    token_data.is_active,
                    token_data.fcm_token,
                    token_data.user_id
                ])
                token_id = existing_token[0]
            else:
                # Insertar nuevo token
                token_id = str(uuid.uuid4())
                cursor.execute("""
                    INSERT INTO device_tokens (id, user_id, fcm_token, platform, device_id, app_version, os_version, is_active)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                """, [
                    token_id,
                    token_data.user_id,
                    token_data.fcm_token,
                    token_data.platform,
                    token_data.device_id,
                    token_data.app_version,
                    token_data.os_version,
                    token_data.is_active
                ])
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "token_id": token_id}
            
        except Exception as e:
            print(f"❌ Error registrando token: {e}")
            return {"success": False, "error": str(e)}
    
    def unregister_device_token(self, user_id: str, fcm_token: str) -> Dict[str, Any]:
        """Desregistrar token de dispositivo"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "No se pudo conectar a la base de datos"}
            
            cursor = conn.cursor()
            
            cursor.execute("""
                UPDATE device_tokens 
                SET is_active = FALSE, updated_at = CURRENT_TIMESTAMP
                WHERE user_id = %s AND fcm_token = %s
            """, [user_id, fcm_token])
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True}
            
        except Exception as e:
            print(f"❌ Error desregistrando token: {e}")
            return {"success": False, "error": str(e)}
    
    def get_user_tokens(self, user_id: str) -> List[str]:
        """Obtener tokens FCM activos de un usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            
            cursor.execute("""
                SELECT fcm_token FROM device_tokens 
                WHERE user_id = %s AND is_active = TRUE
            """, [user_id])
            
            tokens = [row[0] for row in cursor.fetchall()]
            
            cursor.close()
            conn.close()
            
            return tokens
            
        except Exception as e:
            print(f"❌ Error obteniendo tokens: {e}")
            return []
    
    def send_notification(self, notification_data: PushNotificationCreate) -> Dict[str, Any]:
        """Enviar notificación push a un usuario"""
        try:
            # Obtener tokens del usuario
            tokens = self.get_user_tokens(notification_data.user_id)
            
            if not tokens:
                return {"success": False, "error": "No se encontraron tokens activos para el usuario"}
            
            # Crear mensaje FCM
            message = self._create_fcm_message(notification_data, tokens)
            
            # Enviar notificación
            response = messaging.send_multicast(message)
            
            # Guardar en base de datos
            notification_id = self._save_notification(notification_data)
            
            return {
                "success": True,
                "notification_id": notification_id,
                "sent_count": response.success_count,
                "failed_count": response.failure_count,
                "tokens_used": len(tokens)
            }
            
        except Exception as e:
            print(f"❌ Error enviando notificación: {e}")
            return {"success": False, "error": str(e)}
    
    def send_batch_notification(self, batch_data: NotificationBatchCreate) -> Dict[str, Any]:
        """Enviar notificación a múltiples usuarios"""
        try:
            all_tokens = []
            user_token_map = {}
            
            # Obtener tokens para todos los usuarios
            for user_id in batch_data.user_ids:
                tokens = self.get_user_tokens(user_id)
                all_tokens.extend(tokens)
                user_token_map[user_id] = tokens
            
            if not all_tokens:
                return {"success": False, "error": "No se encontraron tokens activos"}
            
            # Crear mensaje FCM
            message = self._create_fcm_message(batch_data, all_tokens)
            
            # Enviar notificación
            response = messaging.send_multicast(message)
            
            # Guardar notificaciones en base de datos
            saved_notifications = []
            for user_id in batch_data.user_ids:
                if user_token_map[user_id]:
                    notification_id = self._save_notification(PushNotificationCreate(
                        user_id=user_id,
                        title=batch_data.title,
                        body=batch_data.body,
                        notification_type=batch_data.notification_type,
                        data=batch_data.data,
                        image_url=batch_data.image_url,
                        sound=batch_data.sound,
                        badge=batch_data.badge,
                        priority=batch_data.priority,
                        ttl=batch_data.ttl
                    ))
                    saved_notifications.append(notification_id)
            
            return {
                "success": True,
                "sent_count": response.success_count,
                "failed_count": response.failure_count,
                "tokens_used": len(all_tokens),
                "notifications_saved": len(saved_notifications)
            }
            
        except Exception as e:
            print(f"❌ Error enviando notificación en lote: {e}")
            return {"success": False, "error": str(e)}
    
    def send_test_notification(self, test_data: NotificationTestRequest) -> Dict[str, Any]:
        """Enviar notificación de prueba"""
        try:
            notification_data = PushNotificationCreate(
                user_id=test_data.user_id,
                title=test_data.title,
                body=test_data.body,
                notification_type="system_alert",
                data=test_data.data
            )
            
            return self.send_notification(notification_data)
            
        except Exception as e:
            print(f"❌ Error enviando notificación de prueba: {e}")
            return {"success": False, "error": str(e)}
    
    def _create_fcm_message(self, notification_data, tokens: List[str]) -> messaging.MulticastMessage:
        """Crear mensaje FCM"""
        # Configuración para Android
        android_config = AndroidConfig(
            priority='high',
            notification=Notification(
                title=notification_data.title,
                body=notification_data.body,
                image=notification_data.image_url
            ),
            data=notification_data.data or {}
        )
        
        # Configuración para iOS
        apns_config = APNSConfig(
            payload=messaging.APNSPayload(
                aps=messaging.Aps(
                    alert=messaging.ApsAlert(
                        title=notification_data.title,
                        body=notification_data.body
                    ),
                    badge=notification_data.badge,
                    sound=notification_data.sound or 'default',
                    content_available=True
                ),
                custom_data=notification_data.data or {}
            )
        )
        
        return messaging.MulticastMessage(
            tokens=tokens,
            notification=Notification(
                title=notification_data.title,
                body=notification_data.body,
                image=notification_data.image_url
            ),
            android=android_config,
            apns=apns_config,
            data=notification_data.data or {}
        )
    
    def _save_notification(self, notification_data: PushNotificationCreate) -> str:
        """Guardar notificación en base de datos"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            notification_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO push_notifications (
                    id, user_id, title, body, notification_type, data, 
                    image_url, sound, badge, priority, ttl, sent_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, CURRENT_TIMESTAMP)
            """, [
                notification_id,
                notification_data.user_id,
                notification_data.title,
                notification_data.body,
                notification_data.notification_type.value,
                json.dumps(notification_data.data) if notification_data.data else None,
                notification_data.image_url,
                notification_data.sound,
                notification_data.badge,
                notification_data.priority,
                notification_data.ttl
            ])
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return notification_id
            
        except Exception as e:
            print(f"❌ Error guardando notificación: {e}")
            return None
    
    def get_notification_stats(self, user_id: str, period: str = "daily") -> Dict[str, Any]:
        """Obtener estadísticas de notificaciones"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "No se pudo conectar a la base de datos"}
            
            cursor = conn.cursor()
            
            # Obtener estadísticas básicas
            cursor.execute("""
                SELECT 
                    COUNT(*) as total_sent,
                    COUNT(CASE WHEN delivered_at IS NOT NULL THEN 1 END) as total_delivered,
                    COUNT(CASE WHEN delivered_at IS NULL AND sent_at < NOW() - INTERVAL '1 hour' THEN 1 END) as total_failed,
                    MAX(sent_at) as last_sent_at
                FROM push_notifications 
                WHERE user_id = %s
            """, [user_id])
            
            result = cursor.fetchone()
            
            if result:
                total_sent, total_delivered, total_failed, last_sent_at = result
                delivery_rate = (total_delivered / total_sent * 100) if total_sent > 0 else 0
                failure_rate = (total_failed / total_sent * 100) if total_sent > 0 else 0
                
                return {
                    "success": True,
                    "stats": {
                        "total_sent": total_sent,
                        "total_delivered": total_delivered,
                        "total_failed": total_failed,
                        "delivery_rate": round(delivery_rate, 2),
                        "failure_rate": round(failure_rate, 2),
                        "last_sent_at": last_sent_at.isoformat() if last_sent_at else None,
                        "period": period
                    }
                }
            
            cursor.close()
            conn.close()
            
            return {"success": False, "error": "No se encontraron datos"}
            
        except Exception as e:
            print(f"❌ Error obteniendo estadísticas: {e}")
            return {"success": False, "error": str(e)} 