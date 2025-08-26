import uuid
from datetime import datetime
from app.core.database import get_db_connection

def init_database_simple():
    """Inicialización simple de la base de datos"""
    try:
        conn = get_db_connection()
        if not conn:
            print("❌ Error: No se pudo conectar a la base de datos")
            return False
        
        cursor = conn.cursor()
        
        # Crear tabla users simple
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id VARCHAR(36) PRIMARY KEY,
                email VARCHAR(255) UNIQUE NOT NULL,
                password_hash VARCHAR(255) NOT NULL,
                first_name VARCHAR(100) NOT NULL,
                last_name VARCHAR(100) NOT NULL,
                role VARCHAR(20) DEFAULT 'customer',
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla chat_sessions
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS chat_sessions (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) REFERENCES users(id),
                agent_id VARCHAR(36) REFERENCES users(id),
                status VARCHAR(20) DEFAULT 'open',
                priority VARCHAR(20) DEFAULT 'medium',
                subject VARCHAR(255) NOT NULL,
                category VARCHAR(100) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                resolved_at TIMESTAMP,
                rating INTEGER CHECK (rating >= 1 AND rating <= 5),
                notes TEXT
            )
        """)
        
        # Crear tabla chat_messages
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS chat_messages (
                id VARCHAR(36) PRIMARY KEY,
                session_id VARCHAR(36) REFERENCES chat_sessions(id),
                sender_id VARCHAR(36) REFERENCES users(id),
                sender_type VARCHAR(20) NOT NULL,
                message_type VARCHAR(20) DEFAULT 'text',
                content TEXT NOT NULL,
                metadata JSONB,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                read_at TIMESTAMP
            )
        """)
        
        # Crear tabla device_tokens para FCM
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS device_tokens (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) REFERENCES users(id),
                fcm_token TEXT UNIQUE NOT NULL,
                platform VARCHAR(20) NOT NULL,
                device_id VARCHAR(255),
                app_version VARCHAR(50),
                os_version VARCHAR(50),
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla push_notifications actualizada
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS push_notifications (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) REFERENCES users(id),
                title VARCHAR(255) NOT NULL,
                body TEXT NOT NULL,
                notification_type VARCHAR(50) NOT NULL,
                data JSONB,
                image_url TEXT,
                sound VARCHAR(100),
                badge INTEGER,
                priority VARCHAR(20) DEFAULT 'high',
                ttl INTEGER,
                sent_at TIMESTAMP,
                delivered_at TIMESTAMP,
                read_at TIMESTAMP,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Insertar usuario de prueba
        user_id = str(uuid.uuid4())
        cursor.execute("""
            INSERT INTO users (id, email, password_hash, first_name, last_name, role)
            VALUES (%s, %s, %s, %s, %s, %s)
            ON CONFLICT (email) DO NOTHING
        """, (
            user_id,
            "admin@winetracker.com",
            "$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4J/HS.iK2",
            "Admin",
            "User",
            "admin"
        ))
        
        conn.commit()
        cursor.close()
        conn.close()
        
        print("✅ Base de datos inicializada correctamente")
        return True
        
    except Exception as e:
        print(f"❌ Error inicializando base de datos: {e}")
        return False 