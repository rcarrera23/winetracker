# 🔍 Sistema de Búsqueda Avanzada - WineTracker

## 🎯 Descripción General

El Sistema de Búsqueda Avanzada proporciona funcionalidades completas para buscar vinos con filtros múltiples, incluyendo filtros por rating, precio, región, bodega, variedad de uva y más. Incluye sugerencias de búsqueda, facetas y vinos trending.

## 🔐 Autenticación

**Endpoints públicos:**
- Búsqueda básica de vinos
- Sugerencias de búsqueda
- Vinos trending
- Búsqueda con facetas
- Filtros disponibles

**Endpoints que requieren autenticación:**
- Búsqueda avanzada con POST (para funcionalidades adicionales)

## 📦 Funcionalidades Principales

### 1. Búsqueda Básica
### 2. Búsqueda Avanzada con Filtros
### 3. Filtros por Rating
### 4. Sugerencias de Búsqueda
### 5. Facetas de Búsqueda
### 6. Vinos Trending
### 7. Ordenamiento y Paginación

## 🚀 Endpoints Disponibles

### 1. Búsqueda Básica (Público)
```http
GET /search/wines
```

**Parámetros de Query:**
- `query`: Término de búsqueda
- `category_id`: ID de categoría
- `min_price` / `max_price`: Rango de precios
- `min_rating` / `max_rating`: Rango de ratings (0-5)
- `min_vintage` / `max_vintage`: Rango de vintages
- `countries`: Países separados por coma
- `regions`: Regiones separadas por coma
- `wineries`: Bodegas separadas por coma
- `grape_varieties`: Variedades separadas por coma
- `alcohol_content_min` / `alcohol_content_max`: Rango de alcohol
- `in_stock`: Solo en stock (true/false)
- `has_reviews`: Solo con reseñas (true/false)
- `verified_purchases_only`: Solo reseñas verificadas (true/false)
- `min_reviews_count` / `max_reviews_count`: Rango de cantidad de reseñas
- `sort_field`: Campo para ordenar (name, price, rating, vintage, created_at, reviews_count)
- `sort_order`: Orden (asc, desc)
- `page`: Número de página
- `limit`: Elementos por página

**Ejemplo:**
```bash
curl -X GET "http://localhost:8000/search/wines?query=cabernet&min_rating=4.0&min_price=20&max_price=50&countries=Argentina,Chile&sort_field=rating&sort_order=desc"
```

**Respuesta:**
```json
{
  "results": [
    {
      "id": "uuid",
      "name": "Cabernet Sauvignon",
      "description": "Vino tinto robusto con notas de frutos negros",
      "vintage": 2020,
      "country": "Argentina",
      "region": "Mendoza",
      "winery": "Bodega Catena",
      "grape_variety": "Cabernet Sauvignon",
      "alcohol_content": 13.5,
      "price": 35.5,
      "stock_quantity": 50,
      "category_name": "Tintos",
      "image_url": null,
      "average_rating": 4.5,
      "reviews_count": 3,
      "is_favorite": false,
      "created_at": "2025-08-05T14:41:10Z",
      "updated_at": "2025-08-05T14:41:10Z"
    }
  ],
  "total_count": 1,
  "page": 1,
  "limit": 20,
  "total_pages": 1,
  "has_next": false,
  "has_previous": false,
  "filters_applied": {
    "query": "cabernet",
    "min_rating": 4.0,
    "min_price": 20.0,
    "max_price": 50.0,
    "countries": ["Argentina", "Chile"]
  },
  "sort_applied": {
    "field": "rating",
    "order": "desc"
  }
}
```

### 2. Búsqueda Avanzada (POST)
```http
POST /search/wines
```

**Body:**
```json
{
  "filters": {
    "query": "cabernet",
    "min_rating": 4.0,
    "max_rating": 5.0,
    "min_price": 20.0,
    "max_price": 100.0,
    "countries": ["Argentina", "Chile"],
    "regions": ["Mendoza", "Valle del Maipo"],
    "wineries": ["Bodega Catena", "Viña Concha y Toro"],
    "grape_varieties": ["Cabernet Sauvignon", "Malbec"],
    "min_vintage": 2018,
    "max_vintage": 2022,
    "alcohol_content_min": 12.0,
    "alcohol_content_max": 15.0,
    "in_stock": true,
    "has_reviews": true,
    "verified_purchases_only": false,
    "min_reviews_count": 1,
    "max_reviews_count": 50
  },
  "sort": {
    "field": "rating",
    "order": "desc"
  },
  "pagination": {
    "page": 1,
    "limit": 20
  }
}
```

### 3. Sugerencias de Búsqueda (Público)
```http
GET /search/suggestions?query=cabernet
```

**Respuesta:**
```json
{
  "suggestions": [
    {
      "term": "Cabernet Sauvignon",
      "type": "wine",
      "count": 2
    },
    {
      "term": "Bodega Catena",
      "type": "winery",
      "count": 1
    },
    {
      "term": "Mendoza",
      "type": "region",
      "count": 1
    }
  ],
  "popular_searches": [
    "Cabernet Sauvignon",
    "Malbec",
    "Chardonnay",
    "Pinot Noir",
    "Argentina"
  ],
  "trending_wines": [
    "Cabernet Sauvignon",
    "Sauvignon Blanc",
    "Pinot Noir",
    "Chardonnay",
    "Malbec"
  ]
}
```

### 4. Búsqueda con Facetas (Público)
```http
GET /search/facets?query=cabernet&min_rating=4.0
```

**Respuesta:**
```json
{
  "results": [...],
  "facets": {
    "categories": [
      {
        "name": "Tintos",
        "count": 8
      },
      {
        "name": "Blancos",
        "count": 2
      }
    ],
    "price_ranges": [
      {
        "range": "$20 - $50",
        "count": 6
      },
      {
        "range": "$50 - $100",
        "count": 4
      }
    ],
    "rating_ranges": [
      {
        "range": "4.5+ estrellas",
        "count": 3
      },
      {
        "range": "4.0 - 4.4 estrellas",
        "count": 4
      },
      {
        "range": "3.5 - 3.9 estrellas",
        "count": 3
      }
    ],
    "countries": [
      {
        "name": "Argentina",
        "count": 4
      },
      {
        "name": "Chile",
        "count": 4
      },
      {
        "name": "Nueva Zelanda",
        "count": 2
      }
    ],
    "regions": [
      {
        "name": "Mendoza",
        "count": 4
      },
      {
        "name": "Valle del Maipo",
        "count": 2
      },
      {
        "name": "Marlborough",
        "count": 2
      }
    ],
    "wineries": [
      {
        "name": "Bodega Catena",
        "count": 2
      },
      {
        "name": "Viña Concha y Toro",
        "count": 2
      },
      {
        "name": "Cloudy Bay",
        "count": 2
      }
    ],
    "grape_varieties": [
      {
        "name": "Cabernet Sauvignon",
        "count": 2
      },
      {
        "name": "Malbec",
        "count": 2
      },
      {
        "name": "Chardonnay",
        "count": 2
      }
    ],
    "vintages": [
      {
        "year": 2021,
        "count": 4
      },
      {
        "year": 2020,
        "count": 4
      },
      {
        "year": 2019,
        "count": 2
      }
    ]
  },
  "total_count": 10,
  "page": 1,
  "limit": 20,
  "total_pages": 1,
  "has_next": false,
  "has_previous": false
}
```

### 5. Vinos Trending (Público)
```http
GET /search/trending?limit=10
```

**Respuesta:**
```json
{
  "trending_wines": [
    {
      "id": "uuid",
      "name": "Cabernet Sauvignon",
      "price": 35.5,
      "image_url": null,
      "average_rating": 4.8,
      "reviews_count": 15
    },
    {
      "id": "uuid",
      "name": "Malbec",
      "price": 28.0,
      "image_url": null,
      "average_rating": 4.5,
      "reviews_count": 12
    }
  ]
}
```

### 6. Búsquedas Populares (Público)
```http
GET /search/popular
```

**Respuesta:**
```json
{
  "popular_searches": [
    "Cabernet Sauvignon",
    "Malbec",
    "Chardonnay",
    "Pinot Noir",
    "Argentina",
    "Mendoza",
    "Chile",
    "Bodega Catena",
    "Viña Concha y Toro",
    "Tintos"
  ]
}
```

### 7. Filtros Disponibles (Público)
```http
GET /search/filters
```

**Respuesta:**
```json
{
  "sort_fields": [
    {"value": "name", "label": "Nombre"},
    {"value": "price", "label": "Precio"},
    {"value": "rating", "label": "Rating"},
    {"value": "vintage", "label": "Vintage"},
    {"value": "created_at", "label": "Fecha de creación"},
    {"value": "reviews_count", "label": "Cantidad de reseñas"}
  ],
  "sort_orders": [
    {"value": "asc", "label": "Ascendente"},
    {"value": "desc", "label": "Descendente"}
  ],
  "price_ranges": [
    {"min": 0, "max": 20, "label": "Menos de $20"},
    {"min": 20, "max": 50, "label": "$20 - $50"},
    {"min": 50, "max": 100, "label": "$50 - $100"},
    {"min": 100, "max": null, "label": "Más de $100"}
  ],
  "rating_ranges": [
    {"min": 4.5, "max": 5.0, "label": "4.5+ estrellas"},
    {"min": 4.0, "max": 4.4, "label": "4.0 - 4.4 estrellas"},
    {"min": 3.5, "max": 3.9, "label": "3.5 - 3.9 estrellas"},
    {"min": 3.0, "max": 3.4, "label": "3.0 - 3.4 estrellas"},
    {"min": 0, "max": 2.9, "label": "Menos de 3.0 estrellas"}
  ]
}
```

## 🔍 Filtros por Rating

### Rangos de Rating Disponibles
- **4.5+ estrellas**: Vinos con rating promedio de 4.5 o superior
- **4.0 - 4.4 estrellas**: Vinos con rating entre 4.0 y 4.4
- **3.5 - 3.9 estrellas**: Vinos con rating entre 3.5 y 3.9
- **3.0 - 3.4 estrellas**: Vinos con rating entre 3.0 y 3.4
- **Menos de 3.0 estrellas**: Vinos con rating menor a 3.0

### Ejemplos de Filtros por Rating

**Buscar vinos con rating mínimo de 4.0:**
```bash
curl -X GET "http://localhost:8000/search/wines?min_rating=4.0"
```

**Buscar vinos con rating entre 3.5 y 4.5:**
```bash
curl -X GET "http://localhost:8000/search/wines?min_rating=3.5&max_rating=4.5"
```

**Buscar vinos con rating alto y precio moderado:**
```bash
curl -X GET "http://localhost:8000/search/wines?min_rating=4.5&min_price=20&max_price=50"
```

**Buscar vinos con rating alto y reseñas verificadas:**
```bash
curl -X GET "http://localhost:8000/search/wines?min_rating=4.0&verified_purchases_only=true&min_reviews_count=5"
```

## 📊 Facetas de Búsqueda

### Tipos de Facetas
1. **Categorías**: Tintos, Blancos, Rosados, etc.
2. **Rangos de Precio**: Menos de $20, $20-$50, $50-$100, Más de $100
3. **Rangos de Rating**: 4.5+, 4.0-4.4, 3.5-3.9, etc.
4. **Países**: Argentina, Chile, Nueva Zelanda, etc.
5. **Regiones**: Mendoza, Valle del Maipo, Marlborough, etc.
6. **Bodegas**: Bodega Catena, Viña Concha y Toro, etc.
7. **Variedades de Uva**: Cabernet Sauvignon, Malbec, Chardonnay, etc.
8. **Vintages**: 2019, 2020, 2021, etc.

### Uso de Facetas
```bash
# Obtener facetas para todos los vinos
curl -X GET "http://localhost:8000/search/facets"

# Obtener facetas para vinos con rating alto
curl -X GET "http://localhost:8000/search/facets?min_rating=4.0"

# Obtener facetas para vinos de Argentina
curl -X GET "http://localhost:8000/search/facets?countries=Argentina"
```

## 🧮 Lógica de Búsqueda

### Filtros de Texto
- **Búsqueda en**: Nombre del vino, descripción, bodega, variedad de uva
- **Coincidencia**: Parcial (LIKE %term%)
- **Case-insensitive**: No distingue mayúsculas/minúsculas

### Filtros Numéricos
- **Precio**: Rango mínimo y máximo
- **Rating**: Rango mínimo y máximo (0-5)
- **Vintage**: Rango mínimo y máximo
- **Alcohol**: Rango mínimo y máximo
- **Reseñas**: Cantidad mínima y máxima

### Filtros de Lista
- **Países**: Múltiples países separados por coma
- **Regiones**: Múltiples regiones separadas por coma
- **Bodegas**: Múltiples bodegas separadas por coma
- **Variedades**: Múltiples variedades separadas por coma

### Filtros Booleanos
- **En Stock**: Solo vinos con stock > 0
- **Con Reseñas**: Solo vinos que tienen reseñas
- **Reseñas Verificadas**: Solo reseñas de compras verificadas

## 📈 Ordenamiento

### Campos Disponibles
- **name**: Por nombre del vino
- **price**: Por precio
- **rating**: Por rating promedio
- **vintage**: Por año de cosecha
- **created_at**: Por fecha de creación
- **reviews_count**: Por cantidad de reseñas

### Orden
- **asc**: Ascendente (A-Z, menor a mayor)
- **desc**: Descendente (Z-A, mayor a menor)

## 📄 Paginación

### Parámetros
- **page**: Número de página (comienza en 1)
- **limit**: Elementos por página (1-100, default: 20)

### Información de Paginación
- **total_count**: Total de resultados
- **total_pages**: Total de páginas
- **has_next**: Si hay página siguiente
- **has_previous**: Si hay página anterior

## 🚀 Casos de Uso

### 1. Búsqueda por Rating
```bash
# Vinos con rating alto
curl -X GET "http://localhost:8000/search/wines?min_rating=4.5&sort_field=rating&sort_order=desc"

# Vinos con rating moderado y precio accesible
curl -X GET "http://localhost:8000/search/wines?min_rating=3.5&max_rating=4.5&max_price=30"
```

### 2. Búsqueda por Región y Rating
```bash
# Vinos de Mendoza con rating alto
curl -X GET "http://localhost:8000/search/wines?regions=Mendoza&min_rating=4.0"
```

### 3. Búsqueda por Variedad y Rating
```bash
# Cabernet Sauvignon con rating alto
curl -X GET "http://localhost:8000/search/wines?query=cabernet&min_rating=4.0"
```

### 4. Búsqueda Avanzada
```bash
# Vinos premium con rating alto
curl -X GET "http://localhost:8000/search/wines?min_rating=4.5&min_price=50&countries=Argentina,Chile&sort_field=rating&sort_order=desc"
```

### 5. Sugerencias de Búsqueda
```bash
# Obtener sugerencias para "cabernet"
curl -X GET "http://localhost:8000/search/suggestions?query=cabernet"
```

### 6. Vinos Trending
```bash
# Obtener vinos más populares
curl -X GET "http://localhost:8000/search/trending?limit=5"
```

### 7. Búsqueda con Facetas
```bash
# Obtener facetas para vinos con rating alto
curl -X GET "http://localhost:8000/search/facets?min_rating=4.0"
```

## 📝 Notas Importantes

- **Búsqueda Pública**: La mayoría de endpoints son públicos para facilitar el uso
- **Filtros Combinables**: Todos los filtros se pueden combinar
- **Ordenamiento Inteligente**: Por defecto ordena por nombre ascendente
- **Paginación Eficiente**: Soporte para grandes volúmenes de datos
- **Facetas Dinámicas**: Se calculan en tiempo real según los filtros aplicados
- **Sugerencias Inteligentes**: Basadas en búsquedas populares y contenido disponible
- **Trending Real**: Basado en cantidad de reseñas y rating promedio

## 🔍 Troubleshooting

### Error: "No se encontraron resultados"
- Verificar que los filtros no sean demasiado restrictivos
- Probar con filtros más amplios
- Verificar que existan vinos que cumplan los criterios

### Error: "Parámetros inválidos"
- Verificar que los rangos numéricos sean válidos (min < max)
- Verificar que los ratings estén entre 0 y 5
- Verificar que los vintages sean años válidos

### Error: "Timeout en búsqueda"
- Reducir el número de filtros aplicados
- Usar paginación con límites más pequeños
- Verificar la conectividad con la base de datos 