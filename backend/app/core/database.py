import psycopg2
from psycopg2.extras import RealDictCursor
from typing import Optional
from .config import settings

def get_db_connection():
    """Obtener conexión a la base de datos PostgreSQL"""
    try:
        conn = psycopg2.connect(
            host="postgres",
            database="winetracker",
            user="postgres",
            password="password",
            port="5432"
        )
        return conn
    except Exception as e:
        print(f"❌ Error conectando a la base de datos: {e}")
        return None

def get_db_cursor(conn):
    """Obtener cursor con RealDictCursor para resultados como diccionarios"""
    return conn.cursor(cursor_factory=RealDictCursor) 