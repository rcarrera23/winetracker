import uuid
import json
from datetime import datetime
from typing import List, Optional, Dict, Any
from psycopg2.extras import Json
from app.core.database import get_db_connection
from app.models.chat import (
    ChatSessionCreate, ChatSessionUpdate, ChatSessionResponse,
    ChatMessageCreate, ChatMessageResponse, ChatSessionListResponse,
    ChatMessageListResponse, ChatStatus, PriorityLevel, MessageType
)

class ChatService:
    """Servicio para el sistema de chat en vivo"""

    @staticmethod
    def create_chat_session(session_data: ChatSessionCreate) -> dict:
        """Crear una nueva sesión de chat"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            
            session_id = str(uuid.uuid4())
            message_id = str(uuid.uuid4())
            now = datetime.now()
            
            # Crear sesión de chat
            cursor.execute("""
                INSERT INTO chat_sessions (
                    id, user_id, status, priority, subject, category, 
                    created_at, updated_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                session_id,
                session_data.user_id,
                "open",
                session_data.priority.value,
                session_data.subject,
                session_data.category,
                now,
                now
            ))
            
            # Crear mensaje inicial
            cursor.execute("""
                INSERT INTO chat_messages (
                    id, session_id, sender_id, sender_type, message_type, 
                    content, created_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, (
                message_id,
                session_id,
                session_data.user_id,
                "user",
                "text",
                session_data.initial_message,
                now
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "session_id": session_id, "message_id": message_id}
            
        except Exception as e:
            print(f"❌ Error creando sesión de chat: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def send_message(message_data: ChatMessageCreate) -> dict:
        """Enviar un mensaje en el chat"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            
            message_id = str(uuid.uuid4())
            now = datetime.now()
            
            # Verificar que la sesión existe y está activa
            cursor.execute("""
                SELECT status FROM chat_sessions WHERE id = %s
            """, [message_data.session_id])
            
            session_result = cursor.fetchone()
            if not session_result:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Sesión de chat no encontrada"}
            
            if session_result[0] in ["resolved", "closed"]:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Sesión de chat cerrada"}
            
            # Crear mensaje
            cursor.execute("""
                INSERT INTO chat_messages (
                    id, session_id, sender_id, sender_type, message_type, 
                    content, metadata, created_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                message_id,
                message_data.session_id,
                message_data.sender_id,
                message_data.sender_type,
                message_data.message_type.value,
                message_data.content,
                Json(message_data.metadata) if message_data.metadata else None,
                now
            ))
            
            # Actualizar timestamp de la sesión
            cursor.execute("""
                UPDATE chat_sessions 
                SET updated_at = %s 
                WHERE id = %s
            """, [now, message_data.session_id])
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "message_id": message_id}
            
        except Exception as e:
            print(f"❌ Error enviando mensaje: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_user_sessions(
        user_id: str,
        page: int = 1,
        limit: int = 20,
        status_filter: Optional[str] = None
    ) -> ChatSessionListResponse:
        """Obtener sesiones de chat de un usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return ChatSessionListResponse(sessions=[], total_count=0, open_count=0, waiting_count=0)
            
            cursor = conn.cursor()
            
            # Construir consulta base
            base_query = """
                SELECT cs.id, cs.user_id, cs.agent_id, cs.status, cs.priority,
                       cs.subject, cs.category, cs.created_at, cs.updated_at,
                       cs.resolved_at, cs.rating, cs.notes,
                       COUNT(cm.id) as message_count,
                       COUNT(CASE WHEN cm.read_at IS NULL AND cm.sender_type != 'user' THEN 1 END) as unread_count
                FROM chat_sessions cs
                LEFT JOIN chat_messages cm ON cs.id = cm.session_id
                WHERE cs.user_id = %s
            """
            params = [user_id]
            
            if status_filter:
                base_query += " AND cs.status = %s"
                params.append(status_filter)
            
            base_query += " GROUP BY cs.id ORDER BY cs.updated_at DESC"
            
            # Aplicar paginación
            offset = (page - 1) * limit
            base_query += f" LIMIT {limit} OFFSET {offset}"
            
            cursor.execute(base_query, params)
            
            sessions = []
            for row in cursor.fetchall():
                sessions.append(ChatSessionResponse(
                    id=row[0],
                    user_id=row[1],
                    agent_id=row[2],
                    status=ChatStatus(row[3]),
                    priority=PriorityLevel(row[4]),
                    subject=row[5],
                    category=row[6],
                    created_at=row[7],
                    updated_at=row[8],
                    resolved_at=row[9],
                    rating=row[10],
                    notes=row[11],
                    message_count=row[12],
                    unread_count=row[13]
                ))
            
            # Obtener contadores
            count_query = """
                SELECT 
                    COUNT(*) as total,
                    COUNT(CASE WHEN status = 'open' THEN 1 END) as open_count,
                    COUNT(CASE WHEN status = 'waiting' THEN 1 END) as waiting_count
                FROM chat_sessions 
                WHERE user_id = %s
            """
            count_params = [user_id]
            
            if status_filter:
                count_query += " AND status = %s"
                count_params.append(status_filter)
            
            cursor.execute(count_query, count_params)
            counts = cursor.fetchone()
            
            cursor.close()
            conn.close()
            
            return ChatSessionListResponse(
                sessions=sessions,
                total_count=counts[0],
                open_count=counts[1],
                waiting_count=counts[2]
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo sesiones: {e}")
            return ChatSessionListResponse(sessions=[], total_count=0, open_count=0, waiting_count=0)

    @staticmethod
    def get_session_messages(
        session_id: str,
        page: int = 1,
        limit: int = 50
    ) -> ChatMessageListResponse:
        """Obtener mensajes de una sesión de chat"""
        try:
            conn = get_db_connection()
            if not conn:
                return ChatMessageListResponse(messages=[], total_count=0, session_info=None)
            
            cursor = conn.cursor()
            
            # Obtener información de la sesión
            cursor.execute("""
                SELECT cs.id, cs.user_id, cs.agent_id, cs.status, cs.priority,
                       cs.subject, cs.category, cs.created_at, cs.updated_at,
                       cs.resolved_at, cs.rating, cs.notes,
                       COUNT(cm.id) as message_count,
                       COUNT(CASE WHEN cm.read_at IS NULL AND cm.sender_type != 'user' THEN 1 END) as unread_count
                FROM chat_sessions cs
                LEFT JOIN chat_messages cm ON cs.id = cm.session_id
                WHERE cs.id = %s
                GROUP BY cs.id
            """, [session_id])
            
            session_result = cursor.fetchone()
            if not session_result:
                cursor.close()
                conn.close()
                return ChatMessageListResponse(messages=[], total_count=0, session_info=None)
            
            session_info = ChatSessionResponse(
                id=session_result[0],
                user_id=session_result[1],
                agent_id=session_result[2],
                status=ChatStatus(session_result[3]),
                priority=PriorityLevel(session_result[4]),
                subject=session_result[5],
                category=session_result[6],
                created_at=session_result[7],
                updated_at=session_result[8],
                resolved_at=session_result[9],
                rating=session_result[10],
                notes=session_result[11],
                message_count=session_result[12],
                unread_count=session_result[13]
            )
            
            # Obtener mensajes
            offset = (page - 1) * limit
            cursor.execute("""
                SELECT id, session_id, sender_id, sender_type, message_type,
                       content, metadata, created_at, read_at
                FROM chat_messages
                WHERE session_id = %s
                ORDER BY created_at ASC
                LIMIT %s OFFSET %s
            """, [session_id, limit, offset])
            
            messages = []
            for row in cursor.fetchall():
                messages.append(ChatMessageResponse(
                    id=row[0],
                    session_id=row[1],
                    sender_id=row[2],
                    sender_type=row[3],
                    message_type=MessageType(row[4]),
                    content=row[5],
                    metadata=row[6] if row[6] else None,
                    created_at=row[7],
                    read_at=row[8]
                ))
            
            # Obtener total de mensajes
            cursor.execute("""
                SELECT COUNT(*) FROM chat_messages WHERE session_id = %s
            """, [session_id])
            total_count = cursor.fetchone()[0]
            
            cursor.close()
            conn.close()
            
            return ChatMessageListResponse(
                messages=messages,
                total_count=total_count,
                session_info=session_info
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo mensajes: {e}")
            return ChatMessageListResponse(messages=[], total_count=0, session_info=None)

    @staticmethod
    def update_session(session_id: str, update_data: ChatSessionUpdate) -> dict:
        """Actualizar sesión de chat"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            
            # Construir query de actualización
            update_fields = []
            params = []
            
            if update_data.status:
                update_fields.append("status = %s")
                params.append(update_data.status.value)
            
            if update_data.agent_id is not None:
                update_fields.append("agent_id = %s")
                params.append(update_data.agent_id)
            
            if update_data.priority:
                update_fields.append("priority = %s")
                params.append(update_data.priority.value)
            
            if update_data.notes is not None:
                update_fields.append("notes = %s")
                params.append(update_data.notes)
            
            if update_data.rating is not None:
                update_fields.append("rating = %s")
                params.append(update_data.rating)
            
            if update_data.status == ChatStatus.RESOLVED:
                update_fields.append("resolved_at = %s")
                params.append(datetime.now())
            
            update_fields.append("updated_at = %s")
            params.append(datetime.now())
            
            if not update_fields:
                cursor.close()
                conn.close()
                return {"success": False, "error": "No hay campos para actualizar"}
            
            params.append(session_id)
            
            query = f"""
                UPDATE chat_sessions 
                SET {', '.join(update_fields)}
                WHERE id = %s
            """
            
            cursor.execute(query, params)
            
            if cursor.rowcount == 0:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Sesión no encontrada"}
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "message": "Sesión actualizada correctamente"}
            
        except Exception as e:
            print(f"❌ Error actualizando sesión: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def mark_messages_as_read(session_id: str, user_id: str) -> dict:
        """Marcar mensajes como leídos"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            
            cursor.execute("""
                UPDATE chat_messages 
                SET read_at = %s 
                WHERE session_id = %s AND sender_type != 'user' AND read_at IS NULL
            """, [datetime.now(), session_id])
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "message": "Mensajes marcados como leídos"}
            
        except Exception as e:
            print(f"❌ Error marcando mensajes como leídos: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_session(session_id: str) -> Optional[Dict[str, Any]]:
        """Obtener información de una sesión específica"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            
            cursor.execute("""
                SELECT id, user_id, agent_id, status, priority, subject, category,
                       created_at, updated_at, resolved_at, rating, notes
                FROM chat_sessions 
                WHERE id = %s
            """, [session_id])
            
            result = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if result:
                return {
                    "id": result[0],
                    "user_id": result[1],
                    "agent_id": result[2],
                    "status": result[3],
                    "priority": result[4],
                    "subject": result[5],
                    "category": result[6],
                    "created_at": result[7],
                    "updated_at": result[8],
                    "resolved_at": result[9],
                    "rating": result[10],
                    "notes": result[11]
                }
            return None
            
        except Exception as e:
            print(f"❌ Error obteniendo sesión: {e}")
            return None

    @staticmethod
    def get_agent_sessions(
        agent_id: str,
        page: int = 1,
        limit: int = 20,
        status_filter: Optional[str] = None
    ) -> ChatSessionListResponse:
        """Obtener sesiones asignadas a un agente"""
        try:
            conn = get_db_connection()
            if not conn:
                return ChatSessionListResponse(sessions=[], total_count=0, open_count=0, waiting_count=0)
            
            cursor = conn.cursor()
            
            # Construir consulta base
            base_query = """
                SELECT cs.id, cs.user_id, cs.agent_id, cs.status, cs.priority,
                       cs.subject, cs.category, cs.created_at, cs.updated_at,
                       cs.resolved_at, cs.rating, cs.notes,
                       COUNT(cm.id) as message_count,
                       COUNT(CASE WHEN cm.read_at IS NULL AND cm.sender_type != 'agent' THEN 1 END) as unread_count
                FROM chat_sessions cs
                LEFT JOIN chat_messages cm ON cs.id = cm.session_id
                WHERE cs.agent_id = %s
            """
            params = [agent_id]
            
            if status_filter:
                base_query += " AND cs.status = %s"
                params.append(status_filter)
            
            base_query += " GROUP BY cs.id ORDER BY cs.updated_at DESC"
            
            # Aplicar paginación
            offset = (page - 1) * limit
            base_query += f" LIMIT {limit} OFFSET {offset}"
            
            cursor.execute(base_query, params)
            
            sessions = []
            for row in cursor.fetchall():
                sessions.append(ChatSessionResponse(
                    id=row[0],
                    user_id=row[1],
                    agent_id=row[2],
                    status=ChatStatus(row[3]),
                    priority=PriorityLevel(row[4]),
                    subject=row[5],
                    category=row[6],
                    created_at=row[7],
                    updated_at=row[8],
                    resolved_at=row[9],
                    rating=row[10],
                    notes=row[11],
                    message_count=row[12],
                    unread_count=row[13]
                ))
            
            # Obtener contadores
            count_query = """
                SELECT 
                    COUNT(*) as total,
                    COUNT(CASE WHEN status = 'open' THEN 1 END) as open_count,
                    COUNT(CASE WHEN status = 'waiting' THEN 1 END) as waiting_count
                FROM chat_sessions 
                WHERE agent_id = %s
            """
            count_params = [agent_id]
            
            if status_filter:
                count_query += " AND status = %s"
                count_params.append(status_filter)
            
            cursor.execute(count_query, count_params)
            counts = cursor.fetchone()
            
            cursor.close()
            conn.close()
            
            return ChatSessionListResponse(
                sessions=sessions,
                total_count=counts[0],
                open_count=counts[1],
                waiting_count=counts[2]
            )
            
        except Exception as e:
            print(f"❌ Error obteniendo sesiones de agente: {e}")
            return ChatSessionListResponse(sessions=[], total_count=0, open_count=0, waiting_count=0) 