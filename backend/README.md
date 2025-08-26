# WineTracker Backend

API REST para gestión de vinos y e-commerce construida con FastAPI y PostgreSQL.

## Estructura del Proyecto

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py                 # Punto de entrada principal
│   ├── core/
│   │   ├── __init__.py
│   │   ├── config.py           # Configuraciones
│   │   ├── database.py         # Conexión a BD
│   │   └── security.py         # JWT y autenticación
│   ├── models/
│   │   ├── __init__.py
│   │   ├── user.py            # Modelos de usuario
│   │   ├── wine.py            # Modelos de vinos
│   │   ├── order.py           # Modelos de pedidos
│   │   ├── review.py          # Modelos de reseñas
│   │   ├── discount.py        # Modelos de descuentos
│   │   └── notification.py    # Modelos de notificaciones
│   ├── schemas/
│   │   ├── __init__.py
│   │   ├── auth.py            # Schemas de autenticación
│   │   ├── user.py            # Schemas de usuario
│   │   ├── wine.py            # Schemas de vinos
│   │   ├── order.py           # Schemas de pedidos
│   │   ├── review.py          # Schemas de reseñas
│   │   ├── discount.py        # Schemas de descuentos
│   │   └── notification.py    # Schemas de notificaciones
│   ├── api/
│   │   ├── __init__.py
│   │   ├── v1/
│   │   │   ├── __init__.py
│   │   │   ├── auth.py        # Endpoints de autenticación
│   │   │   ├── users.py       # Endpoints de usuarios
│   │   │   ├── wines.py       # Endpoints de vinos
│   │   │   ├── orders.py      # Endpoints de pedidos
│   │   │   ├── reviews.py     # Endpoints de reseñas
│   │   │   ├── discounts.py   # Endpoints de descuentos
│   │   │   └── notifications.py # Endpoints de notificaciones
│   │   └── deps.py            # Dependencias comunes
│   ├── services/
│   │   ├── __init__.py
│   │   ├── auth_service.py    # Lógica de autenticación
│   │   ├── wine_service.py    # Lógica de vinos
│   │   ├── order_service.py   # Lógica de pedidos
│   │   ├── review_service.py  # Lógica de reseñas
│   │   ├── discount_service.py # Lógica de descuentos
│   │   └── notification_service.py # Lógica de notificaciones
│   ├── utils/
│   │   ├── __init__.py
│   │   ├── database.py        # Utilidades de BD
│   │   └── helpers.py         # Funciones auxiliares
│   └── migrations/
│       ├── __init__.py
│       └── init_db.py         # Inicialización de BD
├── requirements.txt
├── Dockerfile
└── docker-compose.yml
```

## Características

### 🔐 Autenticación JWT
- Registro de usuarios
- Login con tokens JWT
- Refresh tokens
- Roles de usuario (admin/customer)

### 🍷 Gestión de Vinos
- CRUD completo de vinos
- Categorías de vinos
- Búsqueda y filtros avanzados
- Gestión de stock

### 🛒 Sistema de Pedidos
- Carrito de compras
- Creación de pedidos
- Estados de pedido
- Gestión de stock automática

### ⭐ Sistema de Reseñas
- Calificaciones de 1-5 estrellas
- Comentarios de usuarios
- Reseñas verificadas (usuarios que compraron)
- Estadísticas de reseñas

### 💰 Sistema de Descuentos
- Cupones (porcentaje/fijo)
- Promociones automáticas
- Validación de cupones
- Cálculo de descuentos

### 📧 Sistema de Notificaciones
- Notificaciones en-app
- Plantillas de email
- Logs de emails
- Notificaciones automáticas

## Tecnologías

- **FastAPI**: Framework web moderno y rápido
- **PostgreSQL**: Base de datos principal
- **Redis**: Cache (configurado pero no usado actualmente)
- **Docker**: Containerización
- **JWT**: Autenticación con tokens
- **Pydantic**: Validación de datos

## Endpoints Principales

### Autenticación
- `POST /auth/register` - Registro de usuarios
- `POST /auth/login` - Login
- `POST /auth/refresh` - Refresh token
- `GET /auth/me` - Información del usuario actual

### Vinos
- `GET /wines/` - Lista de vinos con filtros
- `GET /wines/{wine_id}` - Detalle de vino
- `POST /wines/` - Crear vino (admin)
- `PUT /wines/{wine_id}` - Actualizar vino (admin)

### Pedidos
- `GET /orders/` - Pedidos del usuario
- `POST /orders/` - Crear pedido
- `GET /orders/cart/` - Carrito de compras
- `POST /orders/cart/add` - Agregar al carrito

### Reseñas
- `GET /reviews/wine/{wine_id}` - Reseñas de un vino
- `POST /reviews/` - Crear reseña
- `GET /reviews/wine/{wine_id}/stats` - Estadísticas

### Descuentos
- `POST /discounts/coupons/validate` - Validar cupón
- `GET /discounts/promotions/` - Promociones activas
- `POST /discounts/calculate` - Calcular descuentos

### Notificaciones
- `GET /notifications/` - Notificaciones del usuario
- `PUT /notifications/{id}/read` - Marcar como leída
- `GET /notifications/unread-count` - Contador no leídas

## Instalación y Uso

1. **Clonar el repositorio**
2. **Configurar variables de entorno** (opcional)
3. **Ejecutar con Docker:**
   ```bash
   docker-compose up --build
   ```
4. **Inicializar base de datos:**
   ```
   GET /init-db
   ```
5. **Acceder a la documentación:**
   ```
   http://localhost:8000/docs
   ```

## Usuarios de Prueba

- **Admin**: admin@winetracker.com / admin123
- **Cliente**: final@test.com / final123456

## Estructura Modular

El proyecto está organizado de forma modular para facilitar el mantenimiento:

- **Core**: Configuración, base de datos y seguridad
- **Models**: Modelos de datos Pydantic
- **Schemas**: Esquemas de validación
- **API**: Endpoints organizados por versión
- **Services**: Lógica de negocio
- **Utils**: Utilidades y helpers
- **Migrations**: Inicialización de base de datos 