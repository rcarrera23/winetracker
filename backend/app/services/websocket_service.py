import json
import asyncio
from typing import Dict, Set, Optional
from fastapi import WebSocket, WebSocketDisconnect
from datetime import datetime
from app.services.chat_service import ChatService
from app.services.push_notification_service import PushNotificationService
from app.models.chat import ChatMessageCreate, MessageType

class ConnectionManager:
    """Gestor de conexiones WebSocket para chat en tiempo real"""
    
    def __init__(self):
        # Almacenar conexiones activas por usuario
        self.active_connections: Dict[str, WebSocket] = {}
        # Almacenar conexiones por sesión de chat
        self.chat_connections: Dict[str, Set[WebSocket]] = {}
        # Almacenar información de usuarios conectados
        self.user_sessions: Dict[str, str] = {}  # user_id -> session_id
    
    async def connect(self, websocket: WebSocket, user_id: str):
        """Conectar un usuario al WebSocket"""
        await websocket.accept()
        self.active_connections[user_id] = websocket
        print(f"✅ Usuario {user_id} conectado al WebSocket")
    
    def disconnect(self, user_id: str):
        """Desconectar un usuario del WebSocket"""
        if user_id in self.active_connections:
            del self.active_connections[user_id]
        # Remover de todas las sesiones de chat
        for session_id in list(self.chat_connections.keys()):
            if session_id in self.chat_connections:
                self.chat_connections[session_id].discard(self.active_connections.get(user_id))
                if not self.chat_connections[session_id]:
                    del self.chat_connections[session_id]
        print(f"❌ Usuario {user_id} desconectado del WebSocket")
    
    async def join_chat_session(self, websocket: WebSocket, session_id: str, user_id: str):
        """Unir un usuario a una sesión de chat específica"""
        if session_id not in self.chat_connections:
            self.chat_connections[session_id] = set()
        self.chat_connections[session_id].add(websocket)
        self.user_sessions[user_id] = session_id
        print(f"✅ Usuario {user_id} unido a sesión de chat {session_id}")
    
    def leave_chat_session(self, session_id: str, user_id: str):
        """Salir de una sesión de chat"""
        if session_id in self.chat_connections:
            websocket = self.active_connections.get(user_id)
            if websocket:
                self.chat_connections[session_id].discard(websocket)
                if not self.chat_connections[session_id]:
                    del self.chat_connections[session_id]
        if user_id in self.user_sessions:
            del self.user_sessions[user_id]
        print(f"❌ Usuario {user_id} salió de sesión de chat {session_id}")
    
    async def send_personal_message(self, message: str, user_id: str):
        """Enviar mensaje personal a un usuario específico"""
        if user_id in self.active_connections:
            try:
                await self.active_connections[user_id].send_text(message)
            except Exception as e:
                print(f"❌ Error enviando mensaje personal a {user_id}: {e}")
                self.disconnect(user_id)
    
    async def send_chat_message(self, message: dict, session_id: str):
        """Enviar mensaje a todos los usuarios en una sesión de chat"""
        if session_id in self.chat_connections:
            disconnected_websockets = set()
            for websocket in self.chat_connections[session_id]:
                try:
                    await websocket.send_text(json.dumps(message))
                except Exception as e:
                    print(f"❌ Error enviando mensaje de chat: {e}")
                    disconnected_websockets.add(websocket)
            
            # Limpiar conexiones desconectadas
            for websocket in disconnected_websockets:
                self.chat_connections[session_id].discard(websocket)
            
            if not self.chat_connections[session_id]:
                del self.chat_connections[session_id]
    
    async def broadcast(self, message: str):
        """Enviar mensaje a todos los usuarios conectados"""
        disconnected_users = []
        for user_id, websocket in self.active_connections.items():
            try:
                await websocket.send_text(message)
            except Exception as e:
                print(f"❌ Error en broadcast a {user_id}: {e}")
                disconnected_users.append(user_id)
        
        # Limpiar usuarios desconectados
        for user_id in disconnected_users:
            self.disconnect(user_id)

# Instancia global del gestor de conexiones
manager = ConnectionManager()

class WebSocketService:
    """Servicio para manejar WebSockets del chat"""
    
    @staticmethod
    async def handle_chat_websocket(websocket: WebSocket, user_id: str, session_id: str):
        """Manejar conexión WebSocket para chat"""
        await manager.connect(websocket, user_id)
        await manager.join_chat_session(websocket, session_id, user_id)
        
        try:
            # Enviar mensaje de bienvenida
            welcome_message = {
                "type": "system",
                "message": f"Conectado a la sesión de chat {session_id}",
                "timestamp": datetime.now().isoformat(),
                "user_id": user_id,
                "session_id": session_id
            }
            await websocket.send_text(json.dumps(welcome_message))
            
            # Escuchar mensajes del cliente
            while True:
                data = await websocket.receive_text()
                message_data = json.loads(data)
                
                # Procesar el mensaje
                await WebSocketService.process_chat_message(message_data, user_id, session_id)
                
        except WebSocketDisconnect:
            print(f"❌ WebSocket desconectado para usuario {user_id}")
        except Exception as e:
            print(f"❌ Error en WebSocket: {e}")
        finally:
            manager.leave_chat_session(session_id, user_id)
            manager.disconnect(user_id)
    
    @staticmethod
    async def process_chat_message(message_data: dict, user_id: str, session_id: str):
        """Procesar mensaje de chat recibido por WebSocket"""
        try:
            # Validar datos del mensaje
            if "content" not in message_data or not message_data["content"].strip():
                return
            
            # Crear mensaje en la base de datos
            chat_message = ChatMessageCreate(
                session_id=session_id,
                sender_id=user_id,
                sender_type="user",
                message_type=MessageType.TEXT,
                content=message_data["content"].strip(),
                metadata=message_data.get("metadata")
            )
            
            # Guardar mensaje en la base de datos
            result = ChatService.send_message(chat_message)
            
            if result["success"]:
                # Preparar mensaje para enviar a todos los participantes
                broadcast_message = {
                    "type": "chat_message",
                    "message_id": result["message_id"],
                    "session_id": session_id,
                    "sender_id": user_id,
                    "sender_type": "user",
                    "content": message_data["content"].strip(),
                    "timestamp": datetime.now().isoformat(),
                    "metadata": message_data.get("metadata")
                }
                
                # Enviar mensaje a todos los participantes de la sesión
                await manager.send_chat_message(broadcast_message, session_id)
                
                # Enviar notificación push a los usuarios que no están conectados
                try:
                    # Obtener información de la sesión
                    session_info = ChatService.get_session(session_id)
                    if session_info and session_info.get("user_id") != user_id:
                        # Enviar notificación push al usuario de la sesión
                        # Crear notificación usando el servicio
                        from app.models.push_notification import PushNotificationCreate, NotificationType
                        
                        notification_create = PushNotificationCreate(
                            user_id=session_info["user_id"],
                            title="Nuevo mensaje de chat",
                            body=f"Tienes un nuevo mensaje: {message_data['content'][:50]}...",
                            notification_type=NotificationType.CHAT_MESSAGE,
                            data={
                                "type": "chat_message",
                                "session_id": session_id,
                                "sender_id": user_id
                            }
                        )
                        PushNotificationService.create_notification(notification_create)
                        print(f"📱 Notificación push enviada para sesión {session_id}")
                except Exception as e:
                    print(f"⚠️ Error enviando notificación push: {e}")
                
                print(f"✅ Mensaje procesado y enviado: {message_data['content'][:50]}...")
            else:
                # Enviar error al usuario
                error_message = {
                    "type": "error",
                    "message": "Error enviando mensaje",
                    "details": result.get("error", "Error desconocido"),
                    "timestamp": datetime.now().isoformat()
                }
                await manager.send_personal_message(json.dumps(error_message), user_id)
                
        except Exception as e:
            print(f"❌ Error procesando mensaje de chat: {e}")
            error_message = {
                "type": "error",
                "message": "Error procesando mensaje",
                "details": str(e),
                "timestamp": datetime.now().isoformat()
            }
            await manager.send_personal_message(json.dumps(error_message), user_id)
    
    @staticmethod
    async def send_agent_message(session_id: str, agent_id: str, content: str):
        """Enviar mensaje de agente a través de WebSocket"""
        try:
            # Crear mensaje en la base de datos
            chat_message = ChatMessageCreate(
                session_id=session_id,
                sender_id=agent_id,
                sender_type="agent",
                message_type=MessageType.TEXT,
                content=content.strip()
            )
            
            # Guardar mensaje en la base de datos
            result = ChatService.send_message(chat_message)
            
            if result["success"]:
                # Preparar mensaje para enviar a todos los participantes
                broadcast_message = {
                    "type": "chat_message",
                    "message_id": result["message_id"],
                    "session_id": session_id,
                    "sender_id": agent_id,
                    "sender_type": "agent",
                    "content": content.strip(),
                    "timestamp": datetime.now().isoformat()
                }
                
                # Enviar mensaje a todos los participantes de la sesión
                await manager.send_chat_message(broadcast_message, session_id)
                
                # Enviar notificación push al usuario
                try:
                    print(f"🔍 Buscando información de sesión {session_id}")
                    session_info = ChatService.get_session(session_id)
                    print(f"📋 Información de sesión: {session_info}")
                    
                    if session_info:
                        # Crear notificación usando el servicio
                        from app.models.push_notification import PushNotificationCreate, NotificationType
                        
                        notification_create = PushNotificationCreate(
                            user_id=session_info["user_id"],
                            title="Respuesta del agente",
                            body=f"El agente ha respondido: {content[:50]}...",
                            notification_type=NotificationType.CHAT_MESSAGE,
                            data={
                                "type": "agent_response",
                                "session_id": session_id,
                                "agent_id": agent_id
                            }
                        )
                        print(f"📝 Creando notificación: {notification_create}")
                        
                        # Usar el nuevo servicio de notificaciones push
                        from app.services.push_notification_service import PushNotificationService
                        push_service = PushNotificationService()
                        result = push_service.send_notification(notification_create)
                        print(f"📱 Resultado de notificación: {result}")
                        print(f"📱 Notificación push de agente enviada para sesión {session_id}")
                    else:
                        print(f"⚠️ No se encontró información de sesión {session_id}")
                except Exception as e:
                    print(f"⚠️ Error enviando notificación push de agente: {e}")
                    import traceback
                    traceback.print_exc()
                
                print(f"✅ Mensaje de agente enviado: {content[:50]}...")
                return True
            else:
                print(f"❌ Error enviando mensaje de agente: {result.get('error')}")
                return False
                
        except Exception as e:
            print(f"❌ Error enviando mensaje de agente: {e}")
            return False
    
    @staticmethod
    async def send_system_message(session_id: str, message: str, message_type: str = "info"):
        """Enviar mensaje del sistema a través de WebSocket"""
        try:
            system_message = {
                "type": "system_message",
                "message": message,
                "message_type": message_type,
                "session_id": session_id,
                "timestamp": datetime.now().isoformat()
            }
            
            await manager.send_chat_message(system_message, session_id)
            print(f"✅ Mensaje del sistema enviado: {message[:50]}...")
            return True
            
        except Exception as e:
            print(f"❌ Error enviando mensaje del sistema: {e}")
            return False
    
    @staticmethod
    async def notify_session_status_change(session_id: str, status: str, agent_id: Optional[str] = None):
        """Notificar cambio de estado de sesión"""
        try:
            status_message = {
                "type": "session_status_change",
                "session_id": session_id,
                "status": status,
                "agent_id": agent_id,
                "timestamp": datetime.now().isoformat()
            }
            
            await manager.send_chat_message(status_message, session_id)
            print(f"✅ Notificación de cambio de estado enviada: {status}")
            return True
            
        except Exception as e:
            print(f"❌ Error enviando notificación de estado: {e}")
            return False 