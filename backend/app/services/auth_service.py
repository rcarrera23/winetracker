import uuid
from datetime import datetime, timedelta
from typing import Optional
from app.core.database import get_db_connection
from app.core.security import hash_password, verify_password, create_access_token, create_refresh_token
from app.schemas.auth import UserRegister, UserLogin

class AuthService:
    """Servicio para manejo de autenticación"""
    
    @staticmethod
    def register_user(user_data: UserRegister) -> dict:
        """Registrar un nuevo usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Verificar si el email ya existe
            cursor.execute("SELECT id FROM users WHERE email = %s", (user_data.email,))
            if cursor.fetchone():
                cursor.close()
                conn.close()
                return {"success": False, "error": "El email ya está registrado"}
            
            # Crear usuario
            user_id = str(uuid.uuid4())
            password_hash = hash_password(user_data.password)
            
            cursor.execute("""
                INSERT INTO users (id, email, password_hash, first_name, last_name, role, phone)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, (
                user_id, user_data.email, password_hash, user_data.first_name,
                user_data.last_name, user_data.role, user_data.phone
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            print(f"✅ Usuario registrado: {user_data.email}")
            
            return {
                "success": True,
                "message": "Usuario registrado exitosamente",
                "user_id": user_id
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def authenticate_user(login_data: UserLogin) -> dict:
        """Autenticar un usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a base de datos"}
            
            cursor = conn.cursor()
            
            # Buscar usuario por email
            cursor.execute("""
                SELECT id, email, password_hash, first_name, last_name, role, is_active
                FROM users WHERE email = %s
            """, (login_data.email,))
            
            user = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if not user:
                return {"success": False, "error": "Email o contraseña incorrectos"}
            
            user_id, email, password_hash, first_name, last_name, role, is_active = user
            
            if not is_active:
                return {"success": False, "error": "Usuario inactivo"}
            
            if not verify_password(login_data.password, password_hash):
                return {"success": False, "error": "Email o contraseña incorrectos"}
            
            # Crear tokens
            access_token = create_access_token({
                "sub": user_id,
                "email": email,
                "role": role
            })
            
            refresh_token = create_refresh_token({
                "sub": user_id,
                "email": email,
                "role": role
            })
            
            return {
                "success": True,
                "access_token": access_token,
                "refresh_token": refresh_token,
                "token_type": "bearer",
                "user": {
                    "id": user_id,
                    "email": email,
                    "first_name": first_name,
                    "last_name": last_name,
                    "role": role
                }
            }
            
        except Exception as e:
            return {"success": False, "error": f"Error interno: {str(e)}"}
    
    @staticmethod
    def get_user_by_id(user_id: str) -> Optional[dict]:
        """Obtener usuario por ID"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT id, email, first_name, last_name, role, phone, is_active, created_at, updated_at
                FROM users WHERE id = %s
            """, (user_id,))
            
            user = cursor.fetchone()
            cursor.close()
            conn.close()
            
            if user:
                return {
                    "id": user[0],
                    "email": user[1],
                    "first_name": user[2],
                    "last_name": user[3],
                    "role": user[4],
                    "phone": user[5],
                    "is_active": user[6],
                    "created_at": user[7],
                    "updated_at": user[8]
                }
            
            return None
            
        except Exception as e:
            print(f"❌ Error obteniendo usuario: {e}")
            return None 