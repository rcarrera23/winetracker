# 📚 Documentación de la API - WineTracker

## 🔗 Información General

- **Base URL**: `http://localhost:8000`
- **Versión**: 1.0.0
- **Formato**: JSON
- **Autenticación**: JWT Bearer Token

## 🔐 Autenticación

### Login
```http
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

**Respuesta exitosa:**
```json
{
  "success": true,
  "message": "Login exitoso",
  "user": {
    "id": 1,
    "email": "user@example.com",
    "username": "user",
    "full_name": "John Doe",
    "role": "user",
    "is_active": true,
    "is_verified": true
  },
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "bearer",
    "expires_in": 1800
  }
}
```

### Registro
```http
POST /auth/register
Content-Type: application/json

{
  "email": "newuser@example.com",
  "password": "password123",
  "first_name": "John",
  "last_name": "Doe",
  "phone": "+5491112345678"
}
```

### Recuperar Contraseña
```http
POST /auth/request-password-reset
Content-Type: application/json

{
  "email": "user@example.com"
}
```

### Confirmar Reset de Contraseña
```http
POST /auth/confirm-password-reset
Content-Type: application/json

{
  "token": "reset_token_12345",
  "new_password": "newpassword123"
}
```

### Verificar Email
```http
POST /auth/verify-email
Content-Type: application/json

{
  "token": "verification_token_12345"
}
```

## 🍷 Gestión de Vinos

### Listar Vinos
```http
GET /wines?page=1&per_page=20&category=red&region=argentina
Authorization: Bearer <token>
```

### Obtener Vino Específico
```http
GET /wines/{wine_id}
Authorization: Bearer <token>
```

### Crear Vino (Admin)
```http
POST /wines
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "Malbec Reserva",
  "winery": "Bodega Catena Zapata",
  "region": "Mendoza",
  "country": "Argentina",
  "category": "red",
  "year": 2018,
  "price": 25.99,
  "description": "Un vino tinto elegante...",
  "alcohol_content": 14.5,
  "rating": 4.5
}
```

### Actualizar Vino (Admin)
```http
PUT /wines/{wine_id}
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "Malbec Reserva Especial",
  "price": 29.99
}
```

### Eliminar Vino (Admin)
```http
DELETE /wines/{wine_id}
Authorization: Bearer <token>
```

## 👥 Gestión de Usuarios

### Obtener Perfil Actual
```http
GET /auth/me
Authorization: Bearer <token>
```

### Actualizar Perfil
```http
PUT /auth/me
Authorization: Bearer <token>
Content-Type: application/json

{
  "first_name": "John",
  "last_name": "Smith",
  "phone": "+5491112345678",
  "address": "Calle Principal 123",
  "city": "Buenos Aires",
  "country": "Argentina"
}
```

### Listar Usuarios (Admin)
```http
GET /users?page=1&per_page=20&role=user&is_active=true
Authorization: Bearer <token>
```

### Estadísticas de Usuarios (Admin)
```http
GET /users/stats/overview
Authorization: Bearer <token>
```

### Acción Masiva de Usuarios (Admin)
```http
POST /users/bulk-action
Authorization: Bearer <token>
Content-Type: application/json

{
  "user_ids": [1, 2, 3],
  "action": "activate"
}
```

### Cambiar Contraseña de Usuario (Admin)
```http
POST /users/{user_id}/change-password
Authorization: Bearer <token>
Content-Type: application/json

{
  "new_password": "newpassword123"
}
```

## 📊 Códigos de Estado HTTP

- `200` - OK: Solicitud exitosa
- `201` - Created: Recurso creado exitosamente
- `400` - Bad Request: Datos inválidos
- `401` - Unauthorized: No autenticado
- `403` - Forbidden: No autorizado
- `404` - Not Found: Recurso no encontrado
- `422` - Unprocessable Entity: Datos de validación incorrectos
- `500` - Internal Server Error: Error del servidor

## 🔒 Seguridad

### Headers de Autenticación
```http
Authorization: Bearer <jwt_token>
```

### Rate Limiting
- **Límite**: 60 requests por minuto por IP
- **Headers de respuesta**:
  - `X-RateLimit-Limit`: Límite de requests
  - `X-RateLimit-Remaining`: Requests restantes
  - `X-RateLimit-Reset`: Tiempo de reset

### Validación de Datos
- Todos los endpoints validan datos de entrada
- Mensajes de error descriptivos
- Sanitización automática de datos

## 📝 Ejemplos de Uso

### Flutter - Login
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<Map<String, dynamic>> login(String email, String password) async {
  final response = await http.post(
    Uri.parse('http://localhost:8000/auth/login'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'email': email,
      'password': password,
    }),
  );

  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    throw Exception('Failed to login');
  }
}
```

### JavaScript - Obtener Vinos
```javascript
const response = await fetch('http://localhost:8000/wines?page=1&per_page=20', {
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  }
});

const wines = await response.json();
```

## 🧪 Testing

### Endpoints de Testing
```http
GET /test - Verificar que la API funciona
GET /health - Health check del sistema
```

### Datos de Prueba
```json
{
  "admin_user": {
    "email": "admin@winetracker.com",
    "password": "admin123"
  },
  "test_user": {
    "email": "test@example.com",
    "password": "test123"
  }
}
```

## 📞 Soporte

Para soporte técnico o preguntas sobre la API:

- **Email**: support@winetracker.com
- **Documentación**: http://localhost:8000/docs
- **GitHub**: https://github.com/winetracker/api

---

**WineTracker API** - Documentación v1.0.0 🍷 