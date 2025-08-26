# 🍷 WineTracker Frontend

## 📋 Descripción

Aplicación móvil y web desarrollada con Flutter para la gestión y seguimiento de vinos.

## 🏗️ Arquitectura

```
frontend/
├── lib/
│   ├── main.dart              # Punto de entrada
│   ├── config/                # Configuraciones
│   │   ├── api_config.dart    # Configuración de API
│   │   └── app_config.dart    # Configuración de la app
│   ├── models/                # Modelos de datos
│   │   ├── user.dart          # Modelo de usuario
│   │   └── wine.dart          # Modelo de vino
│   ├── screens/               # Pantallas de la aplicación
│   │   ├── auth/              # Pantallas de autenticación
│   │   ├── home/              # Pantallas principales
│   │   └── profile/           # Pantallas de perfil
│   ├── providers/             # Gestión de estado
│   │   ├── auth_provider.dart # Estado de autenticación
│   │   └── wine_provider.dart # Estado de vinos
│   ├── services/              # Servicios de API
│   │   └── api_service.dart   # Cliente HTTP
│   ├── widgets/               # Widgets reutilizables
│   └── utils/                 # Utilidades
├── assets/                    # Recursos estáticos
├── pubspec.yaml              # Dependencias
└── README.md                 # Documentación
```

## 🚀 Tecnologías

- **Flutter**: Framework multiplataforma
- **Provider**: Gestión de estado
- **HTTP**: Cliente para API REST
- **SharedPreferences**: Almacenamiento local
- **Dart**: Lenguaje de programación

## 📦 Instalación

### Prerrequisitos
- Flutter SDK 3.0+
- Dart 3.0+
- Android Studio / VS Code
- Git

### 1. Clonar el Repositorio
```bash
git clone <repository-url>
cd WineTracker/frontend
```

### 2. Instalar Dependencias
```bash
flutter pub get
```

### 3. Configurar Variables de Entorno
```bash
# Editar lib/config/api_config.dart
# Cambiar la URL de la API según tu entorno
```

### 4. Ejecutar la Aplicación

#### Web
```bash
flutter run -d chrome
```

#### Android
```bash
flutter run -d android
```

#### iOS
```bash
flutter run -d ios
```

## 🔧 Configuración

### Configuración de API
```dart
// lib/config/api_config.dart
class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';
  static const String apiVersion = '/api/v1';
  // ... más configuraciones
}
```

### Configuración de la Aplicación
```dart
// lib/config/app_config.dart
class AppConfig {
  static const String appName = 'WineTracker';
  static const Color primaryColor = Color(0xFF8B0000);
  // ... más configuraciones
}
```

## 📱 Funcionalidades

### 🔐 Autenticación
- Login con email y contraseña
- Registro de nuevos usuarios
- Recuperación de contraseña
- Verificación de email
- Gestión de sesiones

### 🍷 Gestión de Vinos
- Catálogo de vinos
- Información detallada
- Filtros y búsqueda
- Valoraciones y comentarios
- Favoritos

### 👥 Perfil de Usuario
- Información personal
- Preferencias de vino
- Historial de actividades
- Configuración de cuenta

### 📊 Analytics
- Estadísticas de consumo
- Recomendaciones personalizadas
- Reportes y métricas

## 🎨 Diseño

### Colores Principales
- **Primario**: Rojo vino (#8B0000)
- **Secundario**: Dorado (#D4AF37)
- **Acento**: Marrón oscuro (#2E1A1A)
- **Fondo**: Gris claro (#F5F5F5)

### Tipografía
- **Títulos**: Roboto Bold
- **Cuerpo**: Roboto Regular
- **Botones**: Roboto Medium

### Iconografía
- **Material Design Icons**
- **Custom Wine Icons**

## 🧪 Testing

### Ejecutar Tests
```bash
# Todos los tests
flutter test

# Tests específicos
flutter test test/widget_test.dart

# Con coverage
flutter test --coverage
```

### Widget Testing
```dart
testWidgets('Login screen test', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  // ... tests
});
```

## 📦 Build

### Web
```bash
flutter build web
```

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🔒 Seguridad

### Almacenamiento Seguro
- Tokens JWT en SharedPreferences
- Encriptación de datos sensibles
- Limpieza automática de sesiones

### Validación de Datos
- Validación en tiempo real
- Mensajes de error descriptivos
- Sanitización de inputs

### Autenticación
- Tokens de acceso y refresh
- Renovación automática de tokens
- Logout automático por inactividad

## 📈 Performance

### Optimizaciones
- Lazy loading de imágenes
- Cache de datos
- Compresión de assets
- Paginación en listas

### Métricas
- Tiempo de carga de pantallas
- Uso de memoria
- Tamaño de la aplicación
- Rendimiento de animaciones

## 🚀 Despliegue

### Web
```bash
# Build para producción
flutter build web --release

# Desplegar en servidor web
# Copiar build/web/ a tu servidor
```

### Android
```bash
# Generar APK
flutter build apk --release

# Generar App Bundle
flutter build appbundle --release
```

### iOS
```bash
# Build para iOS
flutter build ios --release

# Archivar para App Store
# Usar Xcode para generar .ipa
```

## 📞 Soporte

- **Email**: support@winetracker.com
- **Documentación**: https://docs.winetracker.com
- **GitHub**: https://github.com/winetracker/frontend

## 🤝 Contribución

1. Fork el proyecto
2. Crear rama feature (`git checkout -b feature/AmazingFeature`)
3. Commit cambios (`git commit -m 'Add AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir Pull Request

---

**WineTracker Frontend** - v1.0.0 🍷
