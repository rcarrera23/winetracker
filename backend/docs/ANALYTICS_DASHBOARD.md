# 📊 Dashboard de Analytics - WineTracker

## 🎯 Descripción General

El Dashboard de Analytics proporciona estadísticas completas y métricas de negocio para administradores del sistema WineTracker. Incluye análisis de ventas, ingresos, productos, clientes y pedidos.

## 🔐 Autenticación

**Todos los endpoints requieren autenticación de administrador:**
```http
Authorization: Bearer <admin_token>
```

## 📈 Endpoints Disponibles

### 1. Dashboard Completo
```http
GET /analytics/dashboard
```

**Parámetros de Query:**
- `start_date` (opcional): Fecha de inicio (YYYY-MM-DD)
- `end_date` (opcional): Fecha de fin (YYYY-MM-DD)

**Respuesta:**
```json
{
  "sales_stats": {
    "total_sales": 1500.50,
    "total_orders": 25,
    "average_order_value": 60.02,
    "total_customers": 20,
    "conversion_rate": 65.5
  },
  "revenue_stats": {
    "daily_revenue": 150.25,
    "weekly_revenue": 1050.75,
    "monthly_revenue": 4500.00,
    "yearly_revenue": 54000.00,
    "revenue_growth": 12.5
  },
  "product_stats": {
    "total_products": 50,
    "low_stock_products": 5,
    "out_of_stock_products": 2,
    "top_selling_products": [...],
    "category_distribution": {...}
  },
  "customer_stats": {
    "total_customers": 150,
    "new_customers_this_month": 15,
    "active_customers": 45,
    "customer_retention_rate": 75.5,
    "top_customers": [...]
  },
  "order_stats": {
    "total_orders": 200,
    "pending_orders": 10,
    "completed_orders": 180,
    "cancelled_orders": 5,
    "average_processing_time": 2.5
  },
  "revenue_chart": [...],
  "sales_chart": [...],
  "top_products": [...],
  "recent_orders": [...]
}
```

### 2. Estadísticas de Ventas
```http
GET /analytics/sales
```

**Respuesta:**
```json
{
  "total_sales": 1500.50,
  "total_orders": 25,
  "average_order_value": 60.02,
  "total_customers": 20,
  "conversion_rate": 65.5
}
```

### 3. Estadísticas de Ingresos
```http
GET /analytics/revenue
```

**Respuesta:**
```json
{
  "daily_revenue": 150.25,
  "weekly_revenue": 1050.75,
  "monthly_revenue": 4500.00,
  "yearly_revenue": 54000.00,
  "revenue_growth": 12.5
}
```

### 4. Estadísticas de Productos
```http
GET /analytics/products
```

**Respuesta:**
```json
{
  "total_products": 50,
  "low_stock_products": 5,
  "out_of_stock_products": 2,
  "top_selling_products": [
    {
      "name": "Cabernet Sauvignon",
      "id": "uuid",
      "total_sold": 25,
      "total_revenue": 875.00
    }
  ],
  "category_distribution": {
    "Tintos": 20,
    "Blancos": 15,
    "Rosados": 10,
    "Espumantes": 5
  }
}
```

### 5. Estadísticas de Clientes
```http
GET /analytics/customers
```

**Respuesta:**
```json
{
  "total_customers": 150,
  "new_customers_this_month": 15,
  "active_customers": 45,
  "customer_retention_rate": 75.5,
  "top_customers": [
    {
      "name": "Juan Pérez",
      "email": "juan@example.com",
      "total_orders": 5,
      "total_spent": 350.00
    }
  ]
}
```

### 6. Estadísticas de Pedidos
```http
GET /analytics/orders
```

**Respuesta:**
```json
{
  "total_orders": 200,
  "pending_orders": 10,
  "completed_orders": 180,
  "cancelled_orders": 5,
  "average_processing_time": 2.5
}
```

### 7. Gráfico de Ingresos
```http
GET /analytics/revenue-chart?days=30
```

**Parámetros:**
- `days`: Número de días (1-365, default: 30)

**Respuesta:**
```json
{
  "success": true,
  "data": [
    {
      "date": "2025-08-01",
      "value": 150.25,
      "label": "2025-08-01"
    }
  ],
  "days": 30
}
```

### 8. Productos Más Vendidos
```http
GET /analytics/top-products
```

**Respuesta:**
```json
{
  "success": true,
  "top_products": [
    {
      "name": "Cabernet Sauvignon",
      "id": "uuid",
      "total_sold": 25,
      "total_revenue": 875.00
    }
  ]
}
```

### 9. Clientes Principales
```http
GET /analytics/top-customers
```

**Respuesta:**
```json
{
  "success": true,
  "top_customers": [
    {
      "name": "Juan Pérez",
      "email": "juan@example.com",
      "total_orders": 5,
      "total_spent": 350.00
    }
  ]
}
```

### 10. Pedidos Recientes
```http
GET /analytics/recent-orders
```

**Respuesta:**
```json
{
  "success": true,
  "recent_orders": [
    {
      "order_number": "WT-20250805-12345",
      "total_amount": 75.50,
      "status": "pending",
      "created_at": "2025-08-05T14:30:00Z",
      "customer_name": "María García"
    }
  ]
}
```

### 11. Resumen Rápido
```http
GET /analytics/summary
```

**Respuesta:**
```json
{
  "success": true,
  "summary": {
    "total_sales": 1500.50,
    "total_orders": 25,
    "daily_revenue": 150.25,
    "monthly_revenue": 4500.00,
    "revenue_growth": 12.5,
    "pending_orders": 10,
    "conversion_rate": 65.5
  }
}
```

### 12. Exportar Reportes
```http
POST /analytics/export
```

**Body:**
```json
{
  "report_type": "sales",
  "format": "csv",
  "filters": {
    "start_date": "2025-08-01",
    "end_date": "2025-08-31"
  }
}
```

**Respuesta:**
```json
{
  "success": true,
  "message": "Reporte sales exportado en formato csv",
  "download_url": "/exports/sales_csv.csv",
  "filters": {...}
}
```

## 📊 Métricas Clave

### Ventas
- **Total de Ventas**: Suma total de todos los pedidos completados
- **Total de Pedidos**: Número total de pedidos realizados
- **Valor Promedio del Pedido**: Total de ventas / Total de pedidos
- **Total de Clientes**: Número de clientes únicos que han comprado
- **Tasa de Conversión**: (Clientes que han comprado / Total de usuarios) * 100

### Ingresos
- **Ingresos Diarios**: Ventas del día actual
- **Ingresos Semanales**: Ventas de los últimos 7 días
- **Ingresos Mensuales**: Ventas de los últimos 30 días
- **Ingresos Anuales**: Ventas de los últimos 365 días
- **Crecimiento de Ingresos**: Comparación con el período anterior

### Productos
- **Total de Productos**: Número de vinos activos
- **Productos con Stock Bajo**: Vinos con menos de 10 unidades
- **Productos Sin Stock**: Vinos con 0 unidades
- **Productos Más Vendidos**: Top 10 por cantidad vendida
- **Distribución por Categorías**: Productos por categoría

### Clientes
- **Total de Clientes**: Usuarios con rol "customer"
- **Nuevos Clientes**: Registrados en el último mes
- **Clientes Activos**: Que han comprado en los últimos 90 días
- **Tasa de Retención**: Clientes que han comprado más de una vez
- **Clientes Principales**: Top 10 por gasto total

### Pedidos
- **Total de Pedidos**: Todos los pedidos creados
- **Pedidos Pendientes**: Con estado "pending"
- **Pedidos Completados**: Con estado "completed" o "delivered"
- **Pedidos Cancelados**: Con estado "cancelled"
- **Tiempo Promedio de Procesamiento**: En horas

## 🔧 Filtros Disponibles

### Por Fecha
```http
GET /analytics/dashboard?start_date=2025-08-01&end_date=2025-08-31
```

### Por Categoría
```http
GET /analytics/dashboard?category_id=uuid
```

### Por Cliente
```http
GET /analytics/dashboard?customer_id=uuid
```

### Por Estado
```http
GET /analytics/dashboard?status=pending
```

## 📈 Gráficos y Visualizaciones

### Gráfico de Ingresos
- Datos diarios de ingresos
- Configurable por número de días
- Formato para gráficos de línea

### Distribución de Productos
- Productos por categoría
- Stock disponible
- Productos más vendidos

### Tendencias de Clientes
- Nuevos vs. clientes existentes
- Actividad por período
- Valor del cliente

## 🚀 Casos de Uso

### 1. Dashboard Diario
```bash
curl -X GET "http://localhost:8000/analytics/summary" \
  -H "Authorization: Bearer <admin_token>"
```

### 2. Análisis de Ventas Mensual
```bash
curl -X GET "http://localhost:8000/analytics/sales?start_date=2025-08-01&end_date=2025-08-31" \
  -H "Authorization: Bearer <admin_token>"
```

### 3. Productos con Stock Bajo
```bash
curl -X GET "http://localhost:8000/analytics/products" \
  -H "Authorization: Bearer <admin_token>"
```

### 4. Clientes Principales
```bash
curl -X GET "http://localhost:8000/analytics/top-customers" \
  -H "Authorization: Bearer <admin_token>"
```

### 5. Exportar Reporte
```bash
curl -X POST "http://localhost:8000/analytics/export" \
  -H "Authorization: Bearer <admin_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "report_type": "sales",
    "format": "csv",
    "filters": {
      "start_date": "2025-08-01",
      "end_date": "2025-08-31"
    }
  }'
```

## 📝 Notas Importantes

- **Solo Administradores**: Todos los endpoints requieren rol "admin"
- **Datos en Tiempo Real**: Las estadísticas se calculan en tiempo real
- **Filtros Flexibles**: Soporte para filtros por fecha, categoría, cliente y estado
- **Exportación**: Soporte para exportar reportes en diferentes formatos
- **Rendimiento**: Optimizado para consultas rápidas con índices de base de datos

## 🔍 Troubleshooting

### Error 401 - No Autorizado
- Verificar que el token sea de un usuario admin
- Verificar que el token no haya expirado

### Error 500 - Error Interno
- Verificar la conexión a la base de datos
- Revisar los logs del servidor

### Datos Vacíos
- Verificar que existan pedidos en la base de datos
- Verificar que los filtros de fecha sean correctos 