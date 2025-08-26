# 🍷 WineTracker API Documentation

## 📋 Índice
1. [Información General](#información-general)
2. [Autenticación](#autenticación)
3. [Endpoints](#endpoints)
4. [Modelos de Datos](#modelos-de-datos)
5. [Códigos de Error](#códigos-de-error)
6. [Ejemplos](#ejemplos)

## 📖 Información General

### Base URL
```
http://localhost:8000
```

### Versión
```
v1.0.0
```

### Tecnologías
- **Framework**: FastAPI
- **Base de Datos**: PostgreSQL
- **Autenticación**: JWT
- **Cache**: Redis

## 🔐 Autenticación

La API utiliza JWT (JSON Web Tokens) para la autenticación.

### Headers Requeridos
```http
Authorization: Bearer <token>
Content-Type: application/json
```

### Tipos de Usuario
- **customer**: Usuario regular
- **admin**: Administrador del sistema

## 🚀 Endpoints

### 1. Health Check
```http
GET /health
```
**Respuesta:**
```json
{
  "status": "healthy",
  "message": "WineTracker API funcionando correctamente"
}
```

### 2. Autenticación

#### Registro de Usuario
```http
POST /auth/register
```
**Body:**
```json
{
  "email": "user@example.com",
  "password": "password123",
  "first_name": "John",
  "last_name": "Doe",
  "role": "customer"
}
```

#### Login
```http
POST /auth/login
```
**Body:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

### 3. Vinos

#### Listar Vinos
```http
GET /wines/
```
**Parámetros de Query:**
- `page`: Número de página (default: 1)
- `limit`: Elementos por página (default: 20)
- `search`: Término de búsqueda
- `category_id`: ID de categoría
- `min_price`: Precio mínimo
- `max_price`: Precio máximo

#### Obtener Vino por ID
```http
GET /wines/{wine_id}
```

### 4. Pedidos

#### Agregar al Carrito
```http
POST /orders/cart/add
```
**Headers:** `Authorization: Bearer <token>`
**Body:**
```json
{
  "wine_id": "uuid",
  "quantity": 2
}
```

#### Ver Carrito
```http
GET /orders/cart/
```
**Headers:** `Authorization: Bearer <token>`

#### Crear Pedido
```http
POST /orders/
```
**Headers:** `Authorization: Bearer <token>`
**Body:**
```json
{
  "shipping_address": "Calle 123, Ciudad",
  "billing_address": "Calle 123, Ciudad",
  "payment_method": "tarjeta",
  "notes": "Notas del pedido"
}
```

### 5. Reseñas

#### Crear Reseña
```http
POST /reviews/
```
**Headers:** `Authorization: Bearer <token>`
**Body:**
```json
{
  "wine_id": "uuid",
  "rating": 5,
  "comment": "Excelente vino!"
}
```

#### Ver Reseñas de un Vino
```http
GET /reviews/wine/{wine_id}
```

### 6. Descuentos

#### Validar Cupón
```http
POST /discounts/coupons/validate
```
**Headers:** `Authorization: Bearer <token>`
**Body:**
```json
{
  "code": "DESCUENTO10",
  "order_amount": 100.0
}
```

#### Crear Cupón (Admin)
```http
POST /discounts/coupons/
```
**Headers:** `Authorization: Bearer <admin_token>`
**Body:**
```json
{
  "code": "DESCUENTO10",
  "name": "Descuento 10%",
  "description": "10% de descuento",
  "discount_type": "percentage",
  "discount_value": 10.0,
  "min_order_amount": 50.0,
  "usage_limit": 100
}
```

#### Ver Promociones
```http
GET /discounts/promotions/
```

### 7. Notificaciones

#### Ver Notificaciones
```http
GET /notifications/
```
**Headers:** `Authorization: Bearer <token>`

#### Marcar como Leída
```http
PUT /notifications/{notification_id}/read
```
**Headers:** `Authorization: Bearer <token>`

### 8. Usuarios

#### Perfil de Usuario
```http
GET /users/me
```
**Headers:** `Authorization: Bearer <token>`

## 📊 Modelos de Datos

### Usuario
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "role": "customer",
  "is_active": true,
  "created_at": "2025-08-05T14:00:00Z"
}
```

### Vino
```json
{
  "id": "uuid",
  "name": "Cabernet Sauvignon",
  "description": "Vino tinto robusto",
  "vintage": 2020,
  "country": "Argentina",
  "region": "Mendoza",
  "winery": "Bodega Catena",
  "grape_variety": "Cabernet Sauvignon",
  "alcohol_content": 13.5,
  "price": 35.50,
  "stock_quantity": 50,
  "category_name": "Tintos",
  "is_active": true
}
```

### Pedido
```json
{
  "id": "uuid",
  "order_number": "WT-20250805-12345",
  "status": "pending",
  "total_amount": 71.00,
  "shipping_address": "Calle 123, Ciudad",
  "payment_method": "tarjeta",
  "items": [
    {
      "wine_name": "Cabernet Sauvignon",
      "quantity": 2,
      "unit_price": 35.50,
      "total_price": 71.00
    }
  ]
}
```

## ❌ Códigos de Error

| Código | Descripción |
|--------|-------------|
| 200 | OK - Operación exitosa |
| 201 | Created - Recurso creado |
| 400 | Bad Request - Datos inválidos |
| 401 | Unauthorized - Token inválido |
| 403 | Forbidden - Sin permisos |
| 404 | Not Found - Recurso no encontrado |
| 500 | Internal Server Error - Error del servidor |

## 💡 Ejemplos

### Ejemplo Completo: Compra de Vino

1. **Registrar usuario:**
```bash
curl -X POST "http://localhost:8000/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123",
    "first_name": "John",
    "last_name": "Doe"
  }'
```

2. **Hacer login:**
```bash
curl -X POST "http://localhost:8000/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

3. **Agregar vino al carrito:**
```bash
curl -X POST "http://localhost:8000/orders/cart/add" \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "wine_id": "uuid-del-vino",
    "quantity": 2
  }'
```

4. **Crear pedido:**
```bash
curl -X POST "http://localhost:8000/orders/" \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "shipping_address": "Calle 123, Ciudad",
    "payment_method": "tarjeta"
  }'
```

5. **Crear reseña:**
```bash
curl -X POST "http://localhost:8000/reviews/" \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "wine_id": "uuid-del-vino",
    "rating": 5,
    "comment": "Excelente vino!"
  }'
```

## 🔧 Configuración

### Variables de Entorno
```env
DATABASE_URL=postgresql://postgres:password@postgres:5432/winetracker
SECRET_KEY=tu_clave_secreta_super_segura_aqui
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REDIS_URL=redis://redis:6379
```

### Docker
```bash
# Iniciar servicios
docker-compose up -d

# Ver logs
docker-compose logs backend

# Detener servicios
docker-compose down
```

## 📝 Notas

- Todos los endpoints que requieren autenticación necesitan el header `Authorization: Bearer <token>`
- Los endpoints de admin requieren un usuario con rol "admin"
- Los IDs son UUIDs en formato string
- Las fechas están en formato ISO 8601
- Los precios están en formato decimal con 2 decimales 