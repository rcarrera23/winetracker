import uuid
from datetime import datetime
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection

def generate_uuid() -> str:
    """Generar UUID único"""
    return str(uuid.uuid4())

def format_datetime(dt: datetime) -> str:
    """Formatear datetime a string ISO"""
    return dt.isoformat() if dt else None

def parse_datetime(dt_str: str) -> Optional[datetime]:
    """Parsear string ISO a datetime"""
    try:
        return datetime.fromisoformat(dt_str.replace('Z', '+00:00'))
    except:
        return None

def safe_get(dictionary: dict, key: str, default=None):
    """Obtener valor de diccionario de forma segura"""
    return dictionary.get(key, default)

def build_where_clause(filters: Dict[str, Any]) -> tuple:
    """Construir cláusula WHERE dinámica"""
    conditions = []
    params = []
    
    for key, value in filters.items():
        if value is not None:
            conditions.append(f"{key} = %s")
            params.append(value)
    
    where_clause = " AND ".join(conditions) if conditions else "1=1"
    return where_clause, params

def paginate_query(query: str, page: int = 1, limit: int = 20) -> str:
    """Agregar paginación a query SQL"""
    offset = (page - 1) * limit
    return f"{query} LIMIT {limit} OFFSET {offset}"

def execute_query(query: str, params: tuple = None, fetch_one: bool = False):
    """Ejecutar query de forma segura"""
    try:
        conn = get_db_connection()
        if not conn:
            return None
        
        cursor = conn.cursor()
        cursor.execute(query, params or ())
        
        if fetch_one:
            result = cursor.fetchone()
        else:
            result = cursor.fetchall()
        
        cursor.close()
        conn.close()
        
        return result
        
    except Exception as e:
        print(f"❌ Error ejecutando query: {e}")
        return None

def execute_transaction(queries: List[tuple]):
    """Ejecutar múltiples queries en una transacción"""
    try:
        conn = get_db_connection()
        if not conn:
            return False
        
        cursor = conn.cursor()
        
        for query, params in queries:
            cursor.execute(query, params)
        
        conn.commit()
        cursor.close()
        conn.close()
        
        return True
        
    except Exception as e:
        print(f"❌ Error en transacción: {e}")
        return False 