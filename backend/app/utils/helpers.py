import re
import random
import string
from datetime import datetime, timedelta
from typing import Optional
import uuid

def generate_order_number() -> str:
    """Generar número de pedido único"""
    timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
    random_chars = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
    return f"WT-{timestamp}-{random_chars}"

def validate_email(email: str) -> bool:
    """Validar formato de email"""
    pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    return re.match(pattern, email) is not None

def validate_password(password: str) -> bool:
    """Validar fortaleza de contraseña"""
    if len(password) < 6:
        return False
    return True

def sanitize_string(text: str) -> str:
    """Sanitizar string para prevenir SQL injection"""
    if not text:
        return ""
    # Remover caracteres peligrosos
    dangerous_chars = ["'", '"', ';', '--', '/*', '*/']
    for char in dangerous_chars:
        text = text.replace(char, '')
    return text.strip()

def format_price(price: float) -> str:
    """Formatear precio con formato de moneda"""
    return f"${price:.2f}"

def calculate_discount_percentage(original_price: float, final_price: float) -> float:
    """Calcular porcentaje de descuento"""
    if original_price <= 0:
        return 0
    return ((original_price - final_price) / original_price) * 100

def is_valid_uuid(uuid_string: str) -> bool:
    """Validar si un string es un UUID válido"""
    try:
        uuid.UUID(uuid_string)
        return True
    except ValueError:
        return False

def get_date_range(days: int) -> tuple:
    """Obtener rango de fechas para los últimos N días"""
    end_date = datetime.now()
    start_date = end_date - timedelta(days=days)
    return start_date, end_date

def truncate_text(text: str, max_length: int = 100) -> str:
    """Truncar texto a longitud máxima"""
    if len(text) <= max_length:
        return text
    return text[:max_length-3] + "..."

def generate_random_string(length: int = 8) -> str:
    """Generar string aleatorio"""
    characters = string.ascii_letters + string.digits
    return ''.join(random.choice(characters) for _ in range(length))

def format_phone_number(phone: str) -> str:
    """Formatear número de teléfono"""
    # Remover caracteres no numéricos
    digits = re.sub(r'\D', '', phone)
    
    if len(digits) == 10:
        return f"({digits[:3]}) {digits[3:6]}-{digits[6:]}"
    elif len(digits) == 11:
        return f"+{digits[:1]} ({digits[1:4]}) {digits[4:7]}-{digits[7:]}"
    
    return phone

def validate_phone_number(phone: str) -> bool:
    """Validar formato de número de teléfono"""
    # Remover caracteres no numéricos
    digits = re.sub(r'\D', '', phone)
    return len(digits) >= 10 and len(digits) <= 15

def safe_float(value) -> float:
    """Convertir valor a float de forma segura"""
    if value is None:
        return 0.0
    
    try:
        if isinstance(value, (int, float)):
            return float(value)
        elif isinstance(value, str):
            return float(value.replace(',', '.'))
        else:
            return 0.0
    except (ValueError, TypeError):
        return 0.0 