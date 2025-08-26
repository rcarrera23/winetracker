import psycopg2
from datetime import datetime
from app.core.config import settings

def create_stock_movements_table():
    """Crear tabla de movimientos de stock para el sistema de inventario"""
    try:
        # Conectar a la base de datos
        conn = psycopg2.connect(
            host=settings.DB_HOST,
            port=settings.DB_PORT,
            database=settings.DB_NAME,
            user=settings.DB_USER,
            password=settings.DB_PASSWORD
        )
        
        cursor = conn.cursor()
        
        # Crear tabla stock_movements
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS stock_movements (
                id UUID PRIMARY KEY,
                wine_id UUID NOT NULL REFERENCES wines(id) ON DELETE CASCADE,
                quantity_change INTEGER NOT NULL,
                previous_stock INTEGER NOT NULL,
                new_stock INTEGER NOT NULL,
                movement_type VARCHAR(50) NOT NULL CHECK (
                    movement_type IN ('sale', 'purchase', 'adjustment', 'return', 'damage', 'transfer')
                ),
                reason VARCHAR(200) NOT NULL,
                reference_id VARCHAR(100),
                notes TEXT,
                user_id UUID REFERENCES users(id),
                created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear índices para mejorar performance
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_stock_movements_wine_id ON stock_movements(wine_id)
        """)
        
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_stock_movements_created_at ON stock_movements(created_at)
        """)
        
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_stock_movements_movement_type ON stock_movements(movement_type)
        """)
        
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_stock_movements_user_id ON stock_movements(user_id)
        """)
        
        # Crear trigger para actualizar updated_at
        cursor.execute("""
            CREATE OR REPLACE FUNCTION update_stock_movements_updated_at()
            RETURNS TRIGGER AS $$
            BEGIN
                NEW.updated_at = CURRENT_TIMESTAMP;
                RETURN NEW;
            END;
            $$ language 'plpgsql'
        """)
        
        cursor.execute("""
            CREATE TRIGGER IF NOT EXISTS trigger_update_stock_movements_updated_at
                BEFORE UPDATE ON stock_movements
                FOR EACH ROW
                EXECUTE FUNCTION update_stock_movements_updated_at()
        """)
        
        # Crear tabla de alertas de stock
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS stock_alerts (
                id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                wine_id UUID NOT NULL REFERENCES wines(id) ON DELETE CASCADE,
                alert_type VARCHAR(50) NOT NULL CHECK (
                    alert_type IN ('low_stock', 'out_of_stock', 'overstock', 'expiring_soon')
                ),
                threshold INTEGER NOT NULL,
                current_stock INTEGER NOT NULL,
                message TEXT NOT NULL,
                is_active BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
                resolved_at TIMESTAMP WITH TIME ZONE,
                resolved_by UUID REFERENCES users(id)
            )
        """)
        
        # Crear índices para alertas
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_stock_alerts_wine_id ON stock_alerts(wine_id)
        """)
        
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_stock_alerts_is_active ON stock_alerts(is_active)
        """)
        
        # Crear tabla de conteos físicos
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS physical_counts (
                id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                wine_id UUID NOT NULL REFERENCES wines(id) ON DELETE CASCADE,
                expected_quantity INTEGER NOT NULL,
                actual_quantity INTEGER NOT NULL,
                difference INTEGER NOT NULL,
                count_date DATE NOT NULL,
                counted_by UUID NOT NULL REFERENCES users(id),
                notes TEXT,
                status VARCHAR(50) DEFAULT 'pending' CHECK (
                    status IN ('pending', 'approved', 'rejected')
                ),
                created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Crear índices para conteos físicos
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_physical_counts_wine_id ON physical_counts(wine_id)
        """)
        
        cursor.execute("""
            CREATE INDEX IF NOT EXISTS idx_physical_counts_count_date ON physical_counts(count_date)
        """)
        
        # Crear trigger para actualizar updated_at en physical_counts
        cursor.execute("""
            CREATE OR REPLACE FUNCTION update_physical_counts_updated_at()
            RETURNS TRIGGER AS $$
            BEGIN
                NEW.updated_at = CURRENT_TIMESTAMP;
                RETURN NEW;
            END;
            $$ language 'plpgsql'
        """)
        
        cursor.execute("""
            CREATE TRIGGER IF NOT EXISTS trigger_update_physical_counts_updated_at
                BEFORE UPDATE ON physical_counts
                FOR EACH ROW
                EXECUTE FUNCTION update_physical_counts_updated_at()
        """)
        
        conn.commit()
        cursor.close()
        conn.close()
        
        print("✅ Tablas de inventario creadas exitosamente")
        return True
        
    except Exception as e:
        print(f"❌ Error creando tablas de inventario: {e}")
        return False

if __name__ == "__main__":
    create_stock_movements_table() 