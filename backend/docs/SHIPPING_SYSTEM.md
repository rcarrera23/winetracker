# 🚚 Sistema de Envíos - WineTracker

## 🎯 Descripción General

El Sistema de Envíos proporciona funcionalidades completas para la gestión de envíos, incluyendo cálculo de costos, tracking, gestión de direcciones y administración de zonas y tarifas.

## 🔐 Autenticación

**Endpoints que requieren autenticación:**
```http
Authorization: Bearer <token>
```

**Endpoints públicos:**
- Cálculo de costos de envío
- Tracking de envíos
- Métodos de envío disponibles
- Estados de envío

## 📦 Funcionalidades Principales

### 1. Cálculo de Costos de Envío
### 2. Gestión de Zonas de Envío
### 3. Gestión de Tarifas
### 4. Direcciones de Envío
### 5. Creación y Tracking de Envíos
### 6. Estados de Envío

## 🚀 Endpoints Disponibles

### 1. Cálculo de Costos de Envío (Público)
```http
POST /shipping/calculate
```

**Body:**
```json
{
  "origin_address": {
    "country": "Argentina",
    "state": "Buenos Aires",
    "city": "Buenos Aires",
    "postal_code": "1000"
  },
  "destination_address": {
    "country": "Argentina",
    "state": "Córdoba",
    "city": "Córdoba",
    "postal_code": "5000"
  },
  "weight": 2.5,
  "insurance_value": 100.0
}
```

**Respuesta:**
```json
[
  {
    "zone_id": "457164ac-3c4d-40e5-8b57-a22412130502",
    "method": "standard",
    "weight": 2.5,
    "base_rate": 5.0,
    "weight_rate": 6.25,
    "insurance_rate": 1.0,
    "total_cost": 12.25,
    "estimated_days": 4,
    "available_methods": ["standard", "express"]
  }
]
```

### 2. Zonas de Envío (Admin)

#### Crear Zona
```http
POST /shipping/zones/
```
**Headers:** `Authorization: Bearer <admin_token>`
**Body:**
```json
{
  "name": "Nacional",
  "description": "Envíos dentro del país",
  "countries": ["Argentina"],
  "states": ["Buenos Aires", "Córdoba"],
  "cities": ["Buenos Aires", "Córdoba"],
  "postal_codes": ["1000", "5000"],
  "is_active": true
}
```

#### Obtener Zonas
```http
GET /shipping/zones/
```
**Headers:** `Authorization: Bearer <admin_token>`

### 3. Tarifas de Envío (Admin)

#### Crear Tarifa
```http
POST /shipping/rates/
```
**Headers:** `Authorization: Bearer <admin_token>`
**Body:**
```json
{
  "zone_id": "uuid",
  "method": "standard",
  "min_weight": 0.1,
  "max_weight": 10.0,
  "base_rate": 5.0,
  "per_kg_rate": 2.5,
  "min_delivery_days": 3,
  "max_delivery_days": 5,
  "is_active": true
}
```

#### Obtener Tarifas
```http
GET /shipping/rates/
```
**Headers:** `Authorization: Bearer <admin_token>`

### 4. Direcciones de Envío

#### Crear Dirección
```http
POST /shipping/addresses/
```
**Headers:** `Authorization: Bearer <token>`
**Body:**
```json
{
  "first_name": "Juan",
  "last_name": "Pérez",
  "company": "Mi Empresa",
  "address_line1": "Av. Corrientes 1234",
  "address_line2": "Piso 5",
  "city": "Buenos Aires",
  "state": "Buenos Aires",
  "postal_code": "1000",
  "country": "Argentina",
  "phone": "+54 11 1234-5678",
  "is_default": true
}
```

#### Obtener Direcciones del Usuario
```http
GET /shipping/addresses/
```
**Headers:** `Authorization: Bearer <token>`

### 5. Envíos (Admin)

#### Crear Envío
```http
POST /shipping/shipments/
```
**Headers:** `Authorization: Bearer <admin_token>`
**Body:**
```json
{
  "order_id": "uuid",
  "carrier": "Correo Argentino",
  "method": "standard",
  "origin_address": {
    "country": "Argentina",
    "state": "Buenos Aires",
    "city": "Buenos Aires",
    "postal_code": "1000"
  },
  "destination_address": {
    "country": "Argentina",
    "state": "Córdoba",
    "city": "Córdoba",
    "postal_code": "5000"
  },
  "weight": 2.5,
  "dimensions": {
    "length": 30,
    "width": 20,
    "height": 15
  },
  "insurance_cost": 5.0,
  "notes": "Fragil"
}
```

#### Obtener Envío por Tracking
```http
GET /shipping/shipments/tracking/{tracking_number}
```
**Público**

#### Obtener Envíos de un Pedido
```http
GET /shipping/shipments/order/{order_id}
```
**Headers:** `Authorization: Bearer <token>`

#### Actualizar Estado del Envío
```http
PUT /shipping/shipments/{shipment_id}/status
```
**Headers:** `Authorization: Bearer <admin_token>`
**Body:**
```json
{
  "status": "shipped",
  "tracking_events": [
    {
      "timestamp": "2025-08-05T15:00:00Z",
      "status": "Enviado",
      "location": "Buenos Aires",
      "description": "Envío despachado"
    }
  ]
}
```

### 6. Tracking (Público)

#### Tracking de Envío
```http
GET /shipping/tracking/{tracking_number}
```

**Respuesta:**
```json
{
  "tracking_number": "WT2025080515000012345678",
  "status": "in_transit",
  "carrier": "Correo Argentino",
  "estimated_delivery": "2025-08-08",
  "actual_delivery": null,
  "tracking_events": [
    {
      "timestamp": "2025-08-05T15:00:00Z",
      "status": "Enviado",
      "location": "Buenos Aires",
      "description": "Envío despachado"
    }
  ],
  "origin": {
    "city": "Buenos Aires",
    "state": "Buenos Aires",
    "country": "Argentina"
  },
  "destination": {
    "city": "Córdoba",
    "state": "Córdoba",
    "country": "Argentina"
  }
}
```

### 7. Métodos de Envío (Público)

#### Obtener Métodos Disponibles
```http
GET /shipping/methods
```

**Respuesta:**
```json
{
  "methods": [
    {
      "value": "standard",
      "name": "Estándar",
      "description": "Envío estándar 3-5 días hábiles"
    },
    {
      "value": "express",
      "name": "Express",
      "description": "Envío express 1-2 días hábiles"
    },
    {
      "value": "premium",
      "name": "Premium",
      "description": "Envío premium con seguimiento detallado"
    },
    {
      "value": "same_day",
      "name": "Mismo día",
      "description": "Envío el mismo día (solo ciudades principales)"
    }
  ]
}
```

### 8. Estados de Envío (Público)

#### Obtener Estados Disponibles
```http
GET /shipping/statuses
```

**Respuesta:**
```json
{
  "statuses": [
    {
      "value": "pending",
      "name": "Pendiente",
      "description": "Envío creado, pendiente de procesamiento"
    },
    {
      "value": "processing",
      "name": "Procesando",
      "description": "Envío siendo preparado"
    },
    {
      "value": "shipped",
      "name": "Enviado",
      "description": "Envío despachado al transportista"
    },
    {
      "value": "in_transit",
      "name": "En tránsito",
      "description": "Envío en camino al destino"
    },
    {
      "value": "out_for_delivery",
      "name": "En entrega",
      "description": "Envío siendo entregado"
    },
    {
      "value": "delivered",
      "name": "Entregado",
      "description": "Envío entregado exitosamente"
    },
    {
      "value": "failed",
      "name": "Fallido",
      "description": "Envío falló en la entrega"
    },
    {
      "value": "returned",
      "name": "Devuelto",
      "description": "Envío devuelto al remitente"
    }
  ]
}
```

## 📊 Modelos de Datos

### Zona de Envío
```json
{
  "id": "uuid",
  "name": "Nacional",
  "description": "Envíos dentro del país",
  "countries": ["Argentina"],
  "states": ["Buenos Aires", "Córdoba"],
  "cities": ["Buenos Aires", "Córdoba"],
  "postal_codes": ["1000", "5000"],
  "is_active": true,
  "created_at": "2025-08-05T14:41:10Z",
  "updated_at": "2025-08-05T14:41:10Z"
}
```

### Tarifa de Envío
```json
{
  "id": "uuid",
  "zone_id": "uuid",
  "zone_name": "Nacional",
  "method": "standard",
  "min_weight": 0.1,
  "max_weight": 10.0,
  "base_rate": 5.0,
  "per_kg_rate": 2.5,
  "min_delivery_days": 3,
  "max_delivery_days": 5,
  "is_active": true
}
```

### Dirección de Envío
```json
{
  "id": "uuid",
  "user_id": "uuid",
  "first_name": "Juan",
  "last_name": "Pérez",
  "company": "Mi Empresa",
  "address_line1": "Av. Corrientes 1234",
  "address_line2": "Piso 5",
  "city": "Buenos Aires",
  "state": "Buenos Aires",
  "postal_code": "1000",
  "country": "Argentina",
  "phone": "+54 11 1234-5678",
  "is_default": true,
  "created_at": "2025-08-05T14:55:59Z",
  "updated_at": "2025-08-05T14:55:59Z"
}
```

### Envío
```json
{
  "id": "uuid",
  "order_id": "uuid",
  "order_number": "WT-20250805-12345",
  "tracking_number": "WT2025080515000012345678",
  "carrier": "Correo Argentino",
  "method": "standard",
  "status": "in_transit",
  "origin_address": {...},
  "destination_address": {...},
  "weight": 2.5,
  "dimensions": {
    "length": 30,
    "width": 20,
    "height": 15
  },
  "shipping_cost": 12.25,
  "insurance_cost": 5.0,
  "total_cost": 17.25,
  "estimated_delivery": "2025-08-08",
  "actual_delivery": null,
  "tracking_events": [...],
  "notes": "Fragil",
  "created_at": "2025-08-05T15:00:00Z",
  "updated_at": "2025-08-05T15:00:00Z"
}
```

## 🧮 Cálculo de Costos

### Fórmula de Cálculo
```
Costo Total = Tarifa Base + (Peso × Tarifa por kg) + Seguro
```

### Ejemplo
- **Peso:** 2.5 kg
- **Tarifa Base:** $5.00
- **Tarifa por kg:** $2.50
- **Seguro:** $1.00 (1% de $100)

**Cálculo:**
```
Costo = $5.00 + (2.5 × $2.50) + $1.00
Costo = $5.00 + $6.25 + $1.00
Costo = $12.25
```

## 🗺️ Zonas de Envío

### Tipos de Zonas
1. **Local:** Misma ciudad
2. **Nacional:** Dentro del país
3. **Internacional:** Otros países

### Criterios de Asignación
- **País:** Coincidencia exacta
- **Estado/Provincia:** Coincidencia exacta
- **Ciudad:** Coincidencia exacta
- **Código Postal:** Coincidencia exacta

## 📦 Métodos de Envío

### Estándar
- **Tiempo:** 3-5 días hábiles
- **Costo:** Más económico
- **Tracking:** Básico

### Express
- **Tiempo:** 1-2 días hábiles
- **Costo:** Moderado
- **Tracking:** Detallado

### Premium
- **Tiempo:** 1 día hábil
- **Costo:** Alto
- **Tracking:** Muy detallado

### Mismo Día
- **Tiempo:** Mismo día
- **Costo:** Muy alto
- **Tracking:** En tiempo real

## 📍 Estados de Envío

### Flujo Típico
1. **Pendiente:** Envío creado
2. **Procesando:** Preparando envío
3. **Enviado:** Despachado al transportista
4. **En tránsito:** En camino al destino
5. **En entrega:** Siendo entregado
6. **Entregado:** Entrega exitosa

### Estados Especiales
- **Fallido:** Error en la entrega
- **Devuelto:** Envío devuelto

## 🚀 Casos de Uso

### 1. Calcular Costo de Envío
```bash
curl -X POST "http://localhost:8000/shipping/calculate" \
  -H "Content-Type: application/json" \
  -d '{
    "origin_address": {
      "country": "Argentina",
      "state": "Buenos Aires",
      "city": "Buenos Aires",
      "postal_code": "1000"
    },
    "destination_address": {
      "country": "Argentina",
      "state": "Córdoba",
      "city": "Córdoba",
      "postal_code": "5000"
    },
    "weight": 2.5,
    "insurance_value": 100.0
  }'
```

### 2. Crear Dirección de Envío
```bash
curl -X POST "http://localhost:8000/shipping/addresses/" \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "Juan",
    "last_name": "Pérez",
    "address_line1": "Av. Corrientes 1234",
    "city": "Buenos Aires",
    "state": "Buenos Aires",
    "postal_code": "1000",
    "country": "Argentina",
    "phone": "+54 11 1234-5678",
    "is_default": true
  }'
```

### 3. Crear Envío (Admin)
```bash
curl -X POST "http://localhost:8000/shipping/shipments/" \
  -H "Authorization: Bearer <admin_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "order_id": "uuid",
    "carrier": "Correo Argentino",
    "method": "standard",
    "origin_address": {...},
    "destination_address": {...},
    "weight": 2.5,
    "dimensions": {
      "length": 30,
      "width": 20,
      "height": 15
    }
  }'
```

### 4. Tracking de Envío
```bash
curl -X GET "http://localhost:8000/shipping/tracking/WT2025080515000012345678"
```

### 5. Actualizar Estado (Admin)
```bash
curl -X PUT "http://localhost:8000/shipping/shipments/uuid/status" \
  -H "Authorization: Bearer <admin_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "shipped",
    "tracking_events": [
      {
        "timestamp": "2025-08-05T15:00:00Z",
        "status": "Enviado",
        "location": "Buenos Aires",
        "description": "Envío despachado"
      }
    ]
  }'
```

## 📝 Notas Importantes

- **Cálculo Automático:** Los costos se calculan automáticamente basándose en peso y zona
- **Tracking Único:** Cada envío tiene un número de tracking único
- **Estados en Tiempo Real:** Los estados se actualizan en tiempo real
- **Múltiples Métodos:** Soporte para diferentes métodos de envío
- **Seguro Opcional:** Cálculo automático de seguro basado en valor declarado
- **Zonas Flexibles:** Configuración flexible de zonas por país, estado, ciudad y código postal

## 🔍 Troubleshooting

### Error: "No se pudo calcular el costo de envío"
- Verificar que la dirección de destino esté en una zona configurada
- Verificar que existan tarifas para el peso especificado
- Verificar que la zona esté activa

### Error: "Token inválido"
- Verificar que el token sea válido y no haya expirado
- Verificar que el usuario tenga permisos para la operación

### Error: "Envío no encontrado"
- Verificar que el número de tracking sea correcto
- Verificar que el envío exista en la base de datos 