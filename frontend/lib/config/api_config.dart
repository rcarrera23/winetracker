import 'package:flutter/foundation.dart';
import 'dart:io';

class ApiConfig {
  // Configuración dinámica para diferentes plataformas
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    } else if (Platform.isMacOS) {
      // Para macOS, usar localhost directamente
      return 'http://localhost:8000';
    } else {
      return 'http://localhost:8000';
    }
  }
  
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
} 