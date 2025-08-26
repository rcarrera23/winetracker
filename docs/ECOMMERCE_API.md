# 🍷 WineTracker E-commerce API

## 📋 Descripción

API profesional para marketplace de vinos en Argentina con funcionalidades completas de e-commerce, incluyendo marketplace multi-vendedor, sistema de pagos, dashboard de administración y seguridad empresarial.

## 🏗️ Arquitectura

### **Tecnologías:**
- **Backend:** FastAPI + Python 3.11
- **Autenticación:** JWT con refresh tokens
- **Seguridad:** bcrypt, CORS, rate limiting
- **Pagos:** Efectivo, Cheque, MercadoPago
- **Base de Datos:** PostgreSQL (en producción)

### **Roles de Usuario:**
- **Customer:** Clientes que compran productos
- **Seller:** Vendedores que publican productos
- **Admin:** Administradores del sistema

## 🔐 Seguridad Implementada

### **JWT Avanzado:**
- ✅ Tokens con JTI (JWT ID único)
- ✅ Refresh tokens automáticos
- ✅ Blacklist de tokens (preparado para Redis)
- ✅ Verificación de roles y permisos
- ✅ Expiración configurable

### **Validaciones de Seguridad:**
- ✅ Hash de contraseñas con bcrypt
- ✅ Validación de email y contraseñas
- ✅ CORS configurado para dominios específicos
- ✅ Manejo de errores HTTP estándar
- ✅ Rate limiting preparado

## 📊 Endpoints Principales

### **🔐 Autenticación**

#### `POST /auth/register`
Registro de usuarios con validaciones de seguridad.

**Request:**
```json
{
  "email": "cliente@example.com",
  "password": "password123",
  "first_name": "Juan",
  "last_name": "Pérez",
  "role": "customer",
  "phone": "+5491112345678"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Usuario registrado exitosamente",
  "user": {
    "id": "uuid",
    "email": "cliente@example.com",
    "full_name": "Juan Pérez",
    "role": "customer",
    "is_active": true
  }
}
```

#### `POST /auth/login`
Login con JWT y medidas de seguridad.

**Request:**
```json
{
  "email": "cliente@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Login exitoso",
  "user": {...},
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "bearer",
    "expires_in": 1800
  }
}
```

#### `POST /auth/refresh`
Renovar access token usando refresh token.

#### `GET /auth/me`
Obtener información del usuario actual (requiere JWT).

### **🛒 Marketplace (Productos)**

#### `GET /products`
Obtener productos con filtros avanzados.

**Query Parameters:**
- `category`: Filtrar por categoría
- `seller_id`: Filtrar por vendedor
- `min_price`: Precio mínimo
- `max_price`: Precio máximo
- `limit`: Límite de resultados (default: 20)
- `offset`: Offset para paginación

**Response:**
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "uuid",
        "seller_id": "uuid",
        "name": "Malbec Reserva 2020",
        "description": "Vino tinto de alta calidad",
        "price": 2500.00,
        "currency": "ARS",
        "category": "vino-tinto",
        "brand": "Bodega Argentina",
        "year": 2020,
        "region": "Mendoza",
        "alcohol_content": 13.5,
        "stock": 50,
        "images": ["url1", "url2"]
      }
    ],
    "total": 100,
    "limit": 20,
    "offset": 0,
    "has_more": true
  }
}
```

#### `POST /products`
Crear producto (solo vendedores y admins).

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "name": "Malbec Reserva 2020",
  "description": "Vino tinto de alta calidad",
  "price": 2500.00,
  "category": "vino-tinto",
  "brand": "Bodega Argentina",
  "year": 2020,
  "region": "Mendoza",
  "alcohol_content": 13.5,
  "stock": 50,
  "images": ["url1", "url2"]
}
```

#### `GET /products/{product_id}`
Obtener producto específico.

### **🛍️ Órdenes y Pagos**

#### `POST /orders`
Crear orden de compra.

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "items": [
    {
      "product_id": "uuid",
      "quantity": 2
    }
  ],
  "payment_method": "efectivo",
  "shipping_address": {
    "street": "Av. Corrientes 123",
    "city": "Buenos Aires",
    "postal_code": "1043",
    "country": "Argentina"
  }
}
```

**Response:**
```json
{
  "success": true,
  "message": "Orden creada exitosamente",
  "order": {
    "id": "uuid",
    "customer_id": "uuid",
    "customer_email": "cliente@example.com",
    "items": [...],
    "subtotal": 5000.00,
    "tax": 1050.00,
    "shipping": 0,
    "total": 6050.00,
    "currency": "ARS",
    "status": "pendiente",
    "payment_method": "efectivo"
  }
}
```

#### `POST /orders/{order_id}/pay`
Procesar pago de orden.

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "payment_method": "efectivo"
}
```

#### `GET /orders`
Obtener órdenes del usuario (requiere JWT).

### **📊 Dashboard de Administración**

#### `GET /admin/dashboard`
Dashboard de administración (solo admins).

**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "dashboard": {
    "stats": {
      "total_users": 150,
      "total_products": 500,
      "total_orders": 75,
      "total_revenue": 125000.00
    },
    "users_by_role": {
      "customer": 120,
      "seller": 25,
      "admin": 5
    },
    "orders_by_status": {
      "pendiente": 15,
      "pagado": 45,
      "enviado": 10,
      "entregado": 5
    },
    "payments_by_method": {
      "efectivo": 30,
      "cheque": 10,
      "mercadopago": 35
    }
  }
}
```

#### `GET /admin/users`
Obtener todos los usuarios (solo admins).

#### `GET /admin/orders`
Obtener todas las órdenes (solo admins).

### **🏪 Dashboard de Vendedores**

#### `GET /seller/dashboard`
Dashboard de vendedor (solo vendedores y admins).

**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "dashboard": {
    "stats": {
      "total_products": 25,
      "total_orders": 15,
      "total_revenue": 45000.00
    },
    "products": [...],
    "orders": [...]
  }
}
```

### **🔧 Utilidades**

#### `GET /categories`
Obtener categorías de productos.

**Response:**
```json
{
  "success": true,
  "categories": [
    {
      "id": "vino-tinto",
      "name": "Vino Tinto",
      "description": "Vinos tintos de Argentina"
    },
    {
      "id": "vino-blanco",
      "name": "Vino Blanco",
      "description": "Vinos blancos de Argentina"
    }
  ]
}
```

#### `GET /payment-methods`
Obtener métodos de pago disponibles.

**Response:**
```json
{
  "success": true,
  "payment_methods": [
    {
      "id": "efectivo",
      "name": "Efectivo",
      "description": "Pago en efectivo al momento de la entrega",
      "icon": "💵"
    },
    {
      "id": "cheque",
      "name": "Cheque",
      "description": "Pago con cheque a nombre de WineTracker",
      "icon": "🏦"
    },
    {
      "id": "mercadopago",
      "name": "MercadoPago",
      "description": "Pago seguro con MercadoPago",
      "icon": "💳"
    }
  ]
}
```

#### `GET /health`
Health check del sistema.

## 💳 Sistema de Pagos

### **Métodos de Pago Disponibles:**

1. **💵 Efectivo**
   - Pago al momento de la entrega
   - Sin comisiones adicionales
   - Ideal para compras locales

2. **🏦 Cheque**
   - Cheque a nombre de WineTracker
   - Procesamiento en 24-48 horas
   - Requiere verificación bancaria

3. **💳 MercadoPago**
   - Pago seguro online
   - Tarjetas de crédito/débito
   - Transferencias bancarias
   - Cuotas sin interés

### **Flujo de Pago:**

1. **Crear Orden:** Cliente selecciona productos y método de pago
2. **Procesar Pago:** Sistema valida y procesa el pago
3. **Confirmación:** Cliente recibe confirmación del pago
4. **Envío:** Vendedor prepara y envía el pedido
5. **Entrega:** Cliente recibe el producto

## 🛡️ Medidas de Seguridad

### **Autenticación:**
- ✅ JWT con expiración automática
- ✅ Refresh tokens para renovación
- ✅ Hash seguro de contraseñas (bcrypt)
- ✅ Validación de roles y permisos

### **Validaciones:**
- ✅ Validación de email y contraseñas
- ✅ Verificación de stock en tiempo real
- ✅ Validación de precios y totales
- ✅ Sanitización de datos de entrada

### **Autorización:**
- ✅ Endpoints protegidos por roles
- ✅ Verificación de propiedad de recursos
- ✅ Acceso restringido a dashboards

### **CORS:**
- ✅ Dominios específicos permitidos
- ✅ Métodos HTTP restringidos
- ✅ Headers seguros configurados

## 🇦🇷 Configuración para Argentina

### **Moneda:** ARS (Pesos Argentinos)
### **IVA:** 21% (configurado automáticamente)
### **Métodos de Pago:** Efectivo, Cheque, MercadoPago
### **Regiones:** Categorías de vinos argentinos
### **Envíos:** Configuración para Argentina

## 🚀 Instalación y Uso

### **1. Clonar repositorio:**
```bash
git clone <repository>
cd WineTracker
```

### **2. Configurar variables de entorno:**
```bash
export JWT_SECRET_KEY="tu_clave_super_secreta_cambiar_en_produccion"
```

### **3. Ejecutar con Docker:**
```bash
cd backend
docker-compose up --build -d
```

### **4. Verificar funcionamiento:**
```bash
curl http://localhost:8000/health
```

## 📈 Próximas Funcionalidades

### **Fase 2:**
- 🔄 Integración con MercadoPago API
- 📧 Sistema de notificaciones por email
- 📱 Push notifications
- 📊 Reportes avanzados
- 🚚 Sistema de envíos

### **Fase 3:**
- 🔍 Búsqueda avanzada con Elasticsearch
- ⭐ Sistema de reseñas y calificaciones
- 🎁 Sistema de cupones y descuentos
- 📱 App móvil nativa
- 🌐 Multi-idioma

## 📞 Soporte

Para soporte técnico o consultas sobre la API, contactar a:
- **Email:** soporte@winetracker.com.ar
- **WhatsApp:** +54 9 11 1234-5678
- **Horarios:** Lunes a Viernes 9:00-18:00 (GMT-3)

---

**🍷 WineTracker E-commerce API v2.0.0**  
**🇦🇷 Desarrollado para Argentina**  
**🔐 Seguridad Empresarial** 