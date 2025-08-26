# 🍷 WineTracker - Sistema Profesional de Gestión de Vinos

## 📋 Descripción del Proyecto

WineTracker es una aplicación completa para la gestión y seguimiento de vinos, diseñada para profesionales del sector vitivinícola y entusiastas del vino.

## 🏗️ Arquitectura del Proyecto

```
WineTracker/
├── backend/                 # API REST con FastAPI
│   ├── app/
│   │   ├── main.py         # Punto de entrada principal
│   │   ├── main_simple.py  # Versión simplificada para testing
│   │   ├── models/         # Modelos de base de datos
│   │   ├── schemas/        # Esquemas Pydantic
│   │   ├── services/       # Lógica de negocio
│   │   └── routers/        # Endpoints de la API
│   ├── requirements.txt
│   ├── Dockerfile
│   └── docker-compose.yml
├── frontend/               # Aplicación Flutter
│   ├── lib/
│   │   ├── screens/        # Pantallas de la aplicación
│   │   ├── providers/      # Estado de la aplicación
│   │   ├── services/       # Servicios de API
│   │   └── models/         # Modelos de datos
│   ├── pubspec.yaml
│   └── README.md
└── docs/                   # Documentación
```

## 🚀 Tecnologías Utilizadas

### Backend
- **FastAPI**: Framework web moderno y rápido
- **PostgreSQL**: Base de datos principal
- **Redis**: Cache y sesiones
- **Docker**: Containerización
- **SQLAlchemy**: ORM para Python

### Frontend
- **Flutter**: Framework multiplataforma
- **Provider**: Gestión de estado
- **HTTP**: Cliente para API REST
- **SharedPreferences**: Almacenamiento local

## 📦 Instalación y Configuración

### Prerrequisitos
- Docker y Docker Compose
- Flutter SDK
- Python 3.11+

### 1. Clonar el Repositorio
```bash
git clone <repository-url>
cd WineTracker
```

### 2. Iniciar el Backend
```bash
# Construir y ejecutar con Docker
docker-compose up --build -d

# Verificar que esté funcionando
curl http://localhost:8000/
```

### 3. Ejecutar el Frontend
```bash
cd frontend
flutter pub get
flutter run -d chrome
```

## 🔧 Configuración del Entorno

### Variables de Entorno (Backend)
```bash
# .env
DATABASE_URL=postgresql://user:password@localhost:5432/winetracker
REDIS_URL=redis://localhost:6379
SECRET_KEY=your-secret-key
```

### Configuración del Frontend
```dart
// lib/config/api_config.dart
class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';
  static const String apiVersion = '/api/v1';
}
```

## 📱 Funcionalidades Principales

### 🔐 Autenticación
- Registro de usuarios
- Login/Logout
- Recuperación de contraseña
- Verificación de email
- Gestión de sesiones

### 🍷 Gestión de Vinos
- Catálogo de vinos
- Información detallada
- Filtros y búsqueda
- Valoraciones y comentarios

### 👥 Gestión de Usuarios
- Perfiles de usuario
- Roles y permisos
- Preferencias de vino
- Historial de actividades

### 📊 Analytics
- Estadísticas de consumo
- Recomendaciones personalizadas
- Reportes y métricas

## 🧪 Testing

### Backend
```bash
cd backend
python -m pytest tests/
```

### Frontend
```bash
cd frontend
flutter test
```

## 📚 Documentación de la API

### Endpoints Principales

#### Autenticación
- `POST /auth/register` - Registro de usuario
- `POST /auth/login` - Login de usuario
- `POST /auth/logout` - Logout
- `POST /auth/request-password-reset` - Solicitar reset de contraseña
- `POST /auth/confirm-password-reset` - Confirmar reset de contraseña

#### Vinos
- `GET /wines/` - Listar vinos
- `GET /wines/{id}` - Obtener vino específico
- `POST /wines/` - Crear nuevo vino
- `PUT /wines/{id}` - Actualizar vino
- `DELETE /wines/{id}` - Eliminar vino

#### Usuarios
- `GET /users/me` - Perfil del usuario actual
- `PUT /users/me` - Actualizar perfil
- `GET /users/` - Listar usuarios (admin)

## 🔒 Seguridad

- Autenticación JWT
- Encriptación de contraseñas con bcrypt
- Validación de datos con Pydantic
- CORS configurado
- Rate limiting

## 📈 Monitoreo y Logs

- Logs estructurados
- Métricas de rendimiento
- Health checks
- Error tracking

## 🚀 Despliegue

### Producción
```bash
# Backend
docker-compose -f docker-compose.prod.yml up -d

# Frontend
flutter build web
# Desplegar en servidor web
```

### Desarrollo
```bash
# Backend con hot reload
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Frontend con hot reload
flutter run -d chrome
```

## 🤝 Contribución

1. Fork el proyecto
2. Crear una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.

## 📞 Contacto

- **Desarrollador**: Rodrigo Carrera
- **Email**: rodrigo@winetracker.com
- **Proyecto**: [https://github.com/winetracker](https://github.com/winetracker)

---

**WineTracker** - Tu compañero perfecto en el mundo del vino 🍷
