import 'package:flutter/material.dart';

class AppConfig {
  // Información de la aplicación
  static const String appName = 'WineTracker';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Tu compañero perfecto en el mundo del vino';
  
  // Colores principales - Tema de vino elegante
  static const Color primaryColor = Color(0xFF8B0000); // Rojo vino oscuro
  static const Color secondaryColor = Color(0xFFD4AF37); // Dorado elegante
  static const Color accentColor = Color(0xFF2E1A1A); // Marrón oscuro
  static const Color backgroundColor = Color(0xFFF8F6F3); // Beige claro elegante
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);
  static const Color warningColor = Color(0xFFFFA000);
  static const Color infoColor = Color(0xFF1976D2);
  
  // Colores de vino específicos
  static const Color wineRed = Color(0xFF8B0000); // Rojo vino
  static const Color wineBurgundy = Color(0xFF800020); // Borgoña
  static const Color wineMerlot = Color(0xFF722F37); // Merlot
  static const Color wineCabernet = Color(0xFF5D1B1B); // Cabernet
  static const Color wineRose = Color(0xFFE8B4B8); // Rosé
  static const Color wineWhite = Color(0xFFF5F5DC); // Vino blanco
  static const Color wineChampagne = Color(0xFFF7E7CE); // Champagne
  static const Color wineGold = Color(0xFFD4AF37); // Dorado
  static const Color wineBronze = Color(0xFFCD7F32); // Bronce
  static const Color wineCopper = Color(0xFFB87333); // Cobre
  
  // Colores de texto
  static const Color textPrimaryColor = Color(0xFF2E1A1A); // Marrón oscuro
  static const Color textSecondaryColor = Color(0xFF5D4037); // Marrón medio
  static const Color textLightColor = Color(0xFF8D6E63); // Marrón claro
  
  // Tamaños de fuente
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 14.0;
  static const double fontSizeLarge = 16.0;
  static const double fontSizeExtraLarge = 18.0;
  static const double fontSizeTitle = 24.0;
  static const double fontSizeHeadline = 32.0;
  
  // Espaciado
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double spacingExtraLarge = 32.0;
  
  // Bordes redondeados
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusExtraLarge = 16.0;
  
  // Sombras elegantes
  static const List<BoxShadow> defaultShadow = [
    BoxShadow(
      color: Color(0x1A2E1A1A),
      offset: Offset(0, 2),
      blurRadius: 4,
    ),
  ];
  
  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Color(0x1A2E1A1A),
      offset: Offset(0, 4),
      blurRadius: 8,
    ),
  ];
  
  // Configuración de animaciones
  static const Duration animationDurationFast = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);
  
  // Configuración de imágenes
  static const String defaultWineImage = 'assets/images/default_wine.png';
  static const String defaultUserImage = 'assets/images/default_user.png';
  static const String appLogo = 'assets/images/logo.png';
  
  // Configuración de validación
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 500;
  
  // Configuración de paginación
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Configuración de cache
  static const Duration cacheDuration = Duration(hours: 1);
  static const int maxCacheSize = 100; // MB
  
  // Configuración de notificaciones
  static const Duration notificationDuration = Duration(seconds: 4);
  
  // Configuración de búsqueda
  static const Duration searchDebounceDuration = Duration(milliseconds: 500);
  static const int minSearchLength = 2;
  
  // Configuración de rating
  static const int maxRating = 5;
  static const double defaultRating = 0.0;
  
  // Configuración de precios
  static const String defaultCurrency = 'USD';
  static const String defaultCurrencySymbol = '\$';
  
  // Configuración de idiomas
  static const String defaultLanguage = 'es';
  static const List<String> supportedLanguages = ['es', 'en'];
  
  // Configuración de temas
  static const bool enableDarkMode = true;
  static const bool enableSystemTheme = true;
  
  // Configuración de analytics
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  
  // Configuración de debug
  static const bool enableDebugMode = true;
  static const bool enablePerformanceOverlay = false;
  
  // URLs de soporte
  static const String supportEmail = 'support@winetracker.com';
  static const String privacyPolicyUrl = 'https://winetracker.com/privacy';
  static const String termsOfServiceUrl = 'https://winetracker.com/terms';
  static const String helpCenterUrl = 'https://help.winetracker.com';
  
  // Configuración de redes sociales
  static const String facebookUrl = 'https://facebook.com/winetracker';
  static const String twitterUrl = 'https://twitter.com/winetracker';
  static const String instagramUrl = 'https://instagram.com/winetracker';
  
  // Configuración de la aplicación
  static const bool enablePushNotifications = true;
  static const bool enableEmailNotifications = true;
  static const bool enableLocationServices = false;
  static const bool enableBiometricAuth = true;
  
  // Configuración de seguridad
  static const bool enableAutoLogout = true;
  static const Duration autoLogoutDuration = Duration(hours: 24);
  static const bool enableSessionTimeout = true;
  static const Duration sessionTimeoutDuration = Duration(minutes: 30);
  
  // Configuración de exportación
  static const List<String> supportedExportFormats = ['pdf', 'csv', 'json'];
  static const int maxExportItems = 1000;
  
  // Configuración de backup
  static const bool enableAutoBackup = true;
  static const Duration backupInterval = Duration(days: 7);
  static const int maxBackupSize = 50; // MB
} 