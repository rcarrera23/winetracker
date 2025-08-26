import uuid
from datetime import datetime
from app.core.database import get_db_connection
from app.core.security import hash_password

def init_database():
    """Inicializar base de datos con todas las tablas y datos de prueba"""
    try:
        conn = get_db_connection()
        if not conn:
            print("❌ Error: No se pudo conectar a la base de datos")
            return False
        
        cursor = conn.cursor()
        
        # Crear tabla users
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id VARCHAR(36) PRIMARY KEY,
                email VARCHAR(255) UNIQUE NOT NULL,
                password_hash VARCHAR(255) NOT NULL,
                first_name VARCHAR(100) NOT NULL,
                last_name VARCHAR(100) NOT NULL,
                role VARCHAR(20) DEFAULT 'customer',
                phone VARCHAR(20),
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla categories
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS categories (
                id VARCHAR(36) PRIMARY KEY,
                name VARCHAR(100) UNIQUE NOT NULL,
                description TEXT,
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla wines
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS wines (
                id VARCHAR(36) PRIMARY KEY,
                name VARCHAR(200) NOT NULL,
                description TEXT,
                vintage INTEGER,
                country VARCHAR(100),
                region VARCHAR(100),
                winery VARCHAR(100),
                grape_variety VARCHAR(200),
                alcohol_content DECIMAL(4,2),
                price DECIMAL(10,2) NOT NULL,
                stock_quantity INTEGER DEFAULT 0,
                category_id VARCHAR(36) REFERENCES categories(id),
                image_url VARCHAR(500),
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla cart_items
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS cart_items (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                wine_id VARCHAR(36) NOT NULL REFERENCES wines(id),
                quantity INTEGER NOT NULL DEFAULT 1,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE(user_id, wine_id)
            )
        """)
        
        # Crear tabla orders
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS orders (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                order_number VARCHAR(50) UNIQUE NOT NULL,
                status VARCHAR(20) NOT NULL DEFAULT 'pending',
                total_amount DECIMAL(10,2) NOT NULL,
                shipping_address TEXT,
                billing_address TEXT,
                payment_method VARCHAR(50),
                payment_status VARCHAR(20) DEFAULT 'pending',
                notes TEXT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla order_items
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS order_items (
                id VARCHAR(36) PRIMARY KEY,
                order_id VARCHAR(36) NOT NULL REFERENCES orders(id),
                wine_id VARCHAR(36) NOT NULL REFERENCES wines(id),
                quantity INTEGER NOT NULL,
                unit_price DECIMAL(10,2) NOT NULL,
                total_price DECIMAL(10,2) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla reviews
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS reviews (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                wine_id VARCHAR(36) NOT NULL REFERENCES wines(id),
                rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
                comment TEXT,
                is_verified_purchase BOOLEAN DEFAULT FALSE,
                is_approved BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE(user_id, wine_id)
            )
        """)
        
        # Crear tabla favorites
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS favorites (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                wine_id VARCHAR(36) NOT NULL REFERENCES wines(id),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE(user_id, wine_id)
            )
        """)
        
        # Crear tabla coupons
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS coupons (
                id VARCHAR(36) PRIMARY KEY,
                code VARCHAR(50) UNIQUE NOT NULL,
                name VARCHAR(200) NOT NULL,
                description TEXT,
                discount_type VARCHAR(20) NOT NULL CHECK (discount_type IN ('percentage', 'fixed')),
                discount_value DECIMAL(10,2) NOT NULL,
                min_order_amount DECIMAL(10,2) DEFAULT 0,
                max_discount_amount DECIMAL(10,2),
                usage_limit INTEGER,
                used_count INTEGER DEFAULT 0,
                is_active BOOLEAN DEFAULT TRUE,
                valid_from TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                valid_until TIMESTAMP,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla user_coupons
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS user_coupons (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                coupon_id VARCHAR(36) NOT NULL REFERENCES coupons(id),
                order_id VARCHAR(36) REFERENCES orders(id),
                used_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                discount_amount DECIMAL(10,2) NOT NULL,
                UNIQUE(user_id, coupon_id, order_id)
            )
        """)
        
        # Crear tabla promotions
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS promotions (
                id VARCHAR(36) PRIMARY KEY,
                name VARCHAR(200) NOT NULL,
                description TEXT,
                promotion_type VARCHAR(20) NOT NULL CHECK (promotion_type IN ('buy_x_get_y', 'bundle_discount', 'category_discount')),
                discount_percentage DECIMAL(5,2),
                min_quantity INTEGER DEFAULT 1,
                free_quantity INTEGER DEFAULT 0,
                category_id VARCHAR(36) REFERENCES categories(id),
                is_active BOOLEAN DEFAULT TRUE,
                valid_from TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                valid_until TIMESTAMP,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla notifications
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS notifications (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                type VARCHAR(50) NOT NULL,
                title VARCHAR(200) NOT NULL,
                message TEXT NOT NULL,
                is_read BOOLEAN DEFAULT FALSE,
                related_id VARCHAR(36),
                related_type VARCHAR(50),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla email_templates
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS email_templates (
                id VARCHAR(36) PRIMARY KEY,
                name VARCHAR(100) NOT NULL,
                subject VARCHAR(200) NOT NULL,
                html_template TEXT NOT NULL,
                text_template TEXT,
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla email_logs
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS email_logs (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                template_id VARCHAR(36) REFERENCES email_templates(id),
                email_type VARCHAR(50) NOT NULL,
                recipient_email VARCHAR(255) NOT NULL,
                subject VARCHAR(200) NOT NULL,
                content TEXT,
                status VARCHAR(20) DEFAULT 'pending',
                sent_at TIMESTAMP,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla shipping_zones
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS shipping_zones (
                id VARCHAR(36) PRIMARY KEY,
                name VARCHAR(100) NOT NULL,
                description TEXT,
                countries TEXT[],
                states TEXT[],
                cities TEXT[],
                postal_codes TEXT[],
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla shipping_rates
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS shipping_rates (
                id VARCHAR(36) PRIMARY KEY,
                zone_id VARCHAR(36) NOT NULL REFERENCES shipping_zones(id),
                method VARCHAR(20) NOT NULL CHECK (method IN ('standard', 'express', 'premium', 'same_day')),
                min_weight DECIMAL(8,2) NOT NULL,
                max_weight DECIMAL(8,2) NOT NULL,
                base_rate DECIMAL(10,2) NOT NULL,
                per_kg_rate DECIMAL(10,2) NOT NULL,
                min_delivery_days INTEGER NOT NULL,
                max_delivery_days INTEGER NOT NULL,
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla shipping_addresses
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS shipping_addresses (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                first_name VARCHAR(100) NOT NULL,
                last_name VARCHAR(100) NOT NULL,
                company VARCHAR(200),
                address_line1 VARCHAR(200) NOT NULL,
                address_line2 VARCHAR(200),
                city VARCHAR(100) NOT NULL,
                state VARCHAR(100) NOT NULL,
                postal_code VARCHAR(20) NOT NULL,
                country VARCHAR(100) NOT NULL,
                phone VARCHAR(20) NOT NULL,
                is_default BOOLEAN DEFAULT FALSE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla shipments
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS shipments (
                id VARCHAR(36) PRIMARY KEY,
                order_id VARCHAR(36) NOT NULL REFERENCES orders(id),
                tracking_number VARCHAR(50) UNIQUE NOT NULL,
                carrier VARCHAR(100) NOT NULL,
                method VARCHAR(20) NOT NULL CHECK (method IN ('standard', 'express', 'premium', 'same_day')),
                status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'shipped', 'in_transit', 'out_for_delivery', 'delivered', 'failed', 'returned')),
                origin_address JSONB NOT NULL,
                destination_address JSONB NOT NULL,
                weight DECIMAL(8,2) NOT NULL,
                dimensions JSONB NOT NULL,
                shipping_cost DECIMAL(10,2) NOT NULL,
                insurance_cost DECIMAL(10,2) DEFAULT 0,
                total_cost DECIMAL(10,2) NOT NULL,
                estimated_delivery DATE NOT NULL,
                actual_delivery DATE,
                tracking_events JSONB DEFAULT '[]',
                notes TEXT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear tabla push_notifications
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS push_notifications (
                id VARCHAR(36) PRIMARY KEY,
                user_id VARCHAR(36) NOT NULL REFERENCES users(id),
                title VARCHAR(200) NOT NULL,
                body TEXT NOT NULL,
                notification_type VARCHAR(50) NOT NULL CHECK (notification_type IN ('order_created', 'order_status_changed', 'new_review', 'special_offer', 'low_stock', 'shipping_update', 'system_alert')),
                data JSONB,
                is_read BOOLEAN DEFAULT FALSE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                sent_at TIMESTAMP
            )
        """)
        
        # Crear tabla de sesiones de chat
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
        
        # Crear tabla de mensajes de chat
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
        
        # Insertar datos de prueba
        # Usuario admin
        admin_id = str(uuid.uuid4())
        admin_password_hash = hash_password("admin123")
        
        cursor.execute("""
            INSERT INTO users (id, email, password_hash, first_name, last_name, role)
            VALUES (%s, %s, %s, %s, %s, %s)
            ON CONFLICT (email) DO NOTHING
        """, (admin_id, "admin@winetracker.com", admin_password_hash, "Admin", "User", "admin"))
        
        # Usuario de prueba
        test_user_id = str(uuid.uuid4())
        test_password_hash = hash_password("final123456")
        
        cursor.execute("""
            INSERT INTO users (id, email, password_hash, first_name, last_name, role)
            VALUES (%s, %s, %s, %s, %s, %s)
            ON CONFLICT (email) DO NOTHING
        """, (test_user_id, "final@test.com", test_password_hash, "Usuario", "Final", "customer"))
        
        # Categorías
        categories_data = [
            ("Tintos", "Vinos tintos de alta calidad"),
            ("Blancos", "Vinos blancos frescos y elegantes"),
            ("Rosados", "Vinos rosados suaves y versátiles"),
            ("Espumantes", "Champagne y vinos espumantes"),
            ("Dulces", "Vinos dulces y postres")
        ]
        
        for name, description in categories_data:
            category_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO categories (id, name, description)
                VALUES (%s, %s, %s)
                ON CONFLICT (name) DO NOTHING
            """, (category_id, name, description))
        
        # Obtener ID de categoría Tintos para los vinos de ejemplo
        cursor.execute("SELECT id FROM categories WHERE name = 'Tintos' LIMIT 1")
        tintos_category = cursor.fetchone()
        category_id = tintos_category[0] if tintos_category else None
        
        # Vinos de ejemplo
        wines_data = [
            ("Cabernet Sauvignon", "Vino tinto robusto con notas de frutos negros", 2020, "Argentina", "Mendoza", "Bodega Catena", "Cabernet Sauvignon", 13.5, 35.50, 50),
            ("Malbec", "Vino tinto suave con notas de ciruela", 2019, "Argentina", "Mendoza", "Bodega Norton", "Malbec", 14.0, 28.00, 75),
            ("Chardonnay", "Vino blanco elegante con notas de manzana", 2021, "Chile", "Valle del Maipo", "Viña Concha y Toro", "Chardonnay", 12.5, 22.50, 40),
            ("Pinot Noir", "Vino tinto ligero con notas de cereza", 2020, "Chile", "Valle de Casablanca", "Viña Undurraga", "Pinot Noir", 13.0, 45.00, 30),
            ("Sauvignon Blanc", "Vino blanco fresco con notas cítricas", 2021, "Nueva Zelanda", "Marlborough", "Cloudy Bay", "Sauvignon Blanc", 12.0, 38.00, 60)
        ]
        
        for name, description, vintage, country, region, winery, grape_variety, alcohol_content, price, stock_quantity in wines_data:
            wine_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO wines (id, name, description, vintage, country, region, winery, grape_variety, alcohol_content, price, stock_quantity, category_id)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (wine_id, name, description, vintage, country, region, winery, grape_variety, alcohol_content, price, stock_quantity, category_id))
        
        # Zonas de envío de ejemplo
        zones_data = [
            ("Nacional", "Envíos dentro del país", ["Argentina"], ["Buenos Aires", "Córdoba", "Mendoza"], ["Buenos Aires", "Córdoba", "Mendoza"], ["1000", "5000", "5500"]),
            ("Internacional", "Envíos internacionales", ["Chile", "Uruguay", "Brasil"], [], [], []),
            ("Local", "Envíos en la misma ciudad", ["Argentina"], ["Buenos Aires"], ["Buenos Aires"], ["1000", "1100", "1200"])
        ]
        
        for name, description, countries, states, cities, postal_codes in zones_data:
            zone_id = str(uuid.uuid4())
            cursor.execute("""
                INSERT INTO shipping_zones (id, name, description, countries, states, cities, postal_codes)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, (zone_id, name, description, countries, states, cities, postal_codes))
        
        # Obtener zona nacional para tarifas
        cursor.execute("SELECT id FROM shipping_zones WHERE name = 'Nacional' LIMIT 1")
        nacional_zone = cursor.fetchone()
        nacional_zone_id = nacional_zone[0] if nacional_zone else None
        
        # Tarifas de envío de ejemplo
        if nacional_zone_id:
            rates_data = [
                ("standard", 0.1, 10.0, 5.00, 2.50, 3, 5),
                ("express", 0.1, 5.0, 8.00, 3.00, 1, 2),
                ("premium", 0.1, 3.0, 12.00, 4.00, 1, 1)
            ]
            
            for method, min_weight, max_weight, base_rate, per_kg_rate, min_days, max_days in rates_data:
                rate_id = str(uuid.uuid4())
                cursor.execute("""
                    INSERT INTO shipping_rates (id, zone_id, method, min_weight, max_weight, base_rate, per_kg_rate, min_delivery_days, max_delivery_days)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, (rate_id, nacional_zone_id, method, min_weight, max_weight, base_rate, per_kg_rate, min_days, max_days))
        
        # Insertar datos de prueba para chat
        user_id = str(uuid.uuid4())
        agent_id = str(uuid.uuid4())
        session_id = str(uuid.uuid4())
        message_id = str(uuid.uuid4())

        cursor.execute("""
            INSERT INTO users (id, email, password_hash, first_name, last_name, role)
            VALUES (%s, %s, %s, %s, %s, %s)
            ON CONFLICT (email) DO NOTHING
        """, (user_id, "test_user@example.com", hash_password("test_password"), "Test", "User", "customer"))

        cursor.execute("""
            INSERT INTO users (id, email, password_hash, first_name, last_name, role)
            VALUES (%s, %s, %s, %s, %s, %s)
            ON CONFLICT (email) DO NOTHING
        """, (agent_id, "test_agent@example.com", hash_password("test_password"), "Test", "Agent", "agent"))

        cursor.execute("""
            INSERT INTO chat_sessions (id, user_id, agent_id, status, priority, subject, category)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, (session_id, user_id, agent_id, "open", "medium", "General Inquiry", "General"))

        cursor.execute("""
            INSERT INTO chat_messages (id, session_id, sender_id, sender_type, content)
            VALUES (%s, %s, %s, %s, %s)
        """, (message_id, session_id, user_id, "user", "Hello, how can I help you?"))

        conn.commit()
        cursor.close()
        conn.close()
        
        print("✅ Base de datos inicializada correctamente")
        return True
        
    except Exception as e:
        print(f"❌ Error inicializando base de datos: {e}")
        return False 