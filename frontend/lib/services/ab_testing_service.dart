import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class ABTestingService {
  static String get baseUrl => '${ApiConfig.baseUrl}/ab-testing';

  // ============================================================================
  // 📊 TESTS A/B PRINCIPALES
  // ============================================================================

  /// Obtener todos los tests A/B
  static Future<List<Map<String, dynamic>>> getABTests() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo tests A/B: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getABTests: $e');
      // Retornar datos de ejemplo para desarrollo
      return _getMockABTests();
    }
  }

  /// Obtener tests A/B activos
  static Future<List<Map<String, dynamic>>> getActiveABTests() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/active');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo tests activos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getActiveABTests: $e');
      // Retornar datos de ejemplo para desarrollo
      return _getMockABTests().where((test) => test['status'] == 'active').toList();
    }
  }

  /// Obtener tests A/B completados
  static Future<List<Map<String, dynamic>>> getCompletedABTests() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/completed');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo tests completados: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getCompletedABTests: $e');
      // Retornar datos de ejemplo para desarrollo
      return _getMockABTests().where((test) => test['status'] == 'completed').toList();
    }
  }

  /// Crear un nuevo test A/B
  static Future<bool> createABTest(Map<String, dynamic> testData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(testData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error en createABTest: $e');
      return false;
    }
  }

  /// Actualizar un test A/B existente
  static Future<bool> updateABTest(String testId, Map<String, dynamic> testData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId');
      final response = await http.put(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(testData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updateABTest: $e');
      return false;
    }
  }

  /// Pausar un test A/B activo
  static Future<bool> pauseABTest(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/pause');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en pauseABTest: $e');
      return false;
    }
  }

  /// Reanudar un test A/B pausado
  static Future<bool> resumeABTest(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/resume');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en resumeABTest: $e');
      return false;
    }
  }

  /// Finalizar un test A/B
  static Future<bool> endABTest(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/end');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en endABTest: $e');
      return false;
    }
  }

  /// Eliminar un test A/B
  static Future<bool> deleteABTest(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId');
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 204;
    } catch (e) {
      print('Error en deleteABTest: $e');
      return false;
    }
  }

  // ============================================================================
  // 📈 ESTADÍSTICAS Y RESULTADOS
  // ============================================================================

  /// Obtener estadísticas de un test A/B
  static Future<Map<String, dynamic>?> getABTestStats(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/stats');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error obteniendo estadísticas: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getABTestStats: $e');
      return null;
    }
  }

  /// Obtener resultados detallados de un test A/B
  static Future<Map<String, dynamic>?> getABTestResults(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/results');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error obteniendo resultados: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getABTestResults: $e');
      return null;
    }
  }

  /// Obtener análisis estadístico de un test A/B
  static Future<Map<String, dynamic>?> getABTestAnalysis(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/analysis');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error obteniendo análisis: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getABTestAnalysis: $e');
      return null;
    }
  }

  // ============================================================================
  // 🎯 CONFIGURACIÓN Y VARIANTES
  // ============================================================================

  /// Obtener variantes de un test A/B
  static Future<List<Map<String, dynamic>>> getABTestVariants(String testId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/variants');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo variantes: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getABTestVariants: $e');
      return [];
    }
  }

  /// Crear una nueva variante para un test A/B
  static Future<bool> createABTestVariant(String testId, Map<String, dynamic> variantData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/variants');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(variantData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error en createABTestVariant: $e');
      return false;
    }
  }

  /// Actualizar una variante existente
  static Future<bool> updateABTestVariant(String testId, String variantId, Map<String, dynamic> variantData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/tests/$testId/variants/$variantId');
      final response = await http.put(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(variantData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updateABTestVariant: $e');
      return false;
    }
  }

  // ============================================================================
  // 📊 REPORTES Y ANÁLISIS
  // ============================================================================

  /// Obtener reporte de rendimiento de tests A/B
  static Future<Map<String, dynamic>?> getABTestingReport({
    String? period,
    String? metric,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final queryParams = <String, String>{};
      if (period != null) queryParams['period'] = period;
      if (metric != null) queryParams['metric'] = metric;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final uri = Uri.parse('$baseUrl/reports/performance').replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error obteniendo reporte: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getABTestingReport: $e');
      return null;
    }
  }

  /// Obtener insights de optimización
  static Future<List<Map<String, dynamic>>> getOptimizationInsights() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/insights/optimization');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo insights: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getOptimizationInsights: $e');
      return [];
    }
  }

  // ============================================================================
  // 🧪 DATOS DE EJEMPLO PARA DESARROLLO
  // ============================================================================

  static List<Map<String, dynamic>> _getMockABTests() {
    return [
      {
        'id': 'ab_test_001',
        'name': 'Test Asunto Campaña Verano',
        'description': 'Optimizar tasa de apertura de campaña de verano',
        'status': 'active',
        'primary_metric': 'open_rate',
        'progress': 0.65,
        'target_sample_size': 1000,
        'start_date': DateTime.now().subtract(Duration(days: 5)).toIso8601String(),
        'variant_a': {
          'subject': '🔥 20% OFF en Vinos Tintos - ¡No te lo pierdas!',
          'template': 'special_offer',
        },
        'variant_b': {
          'subject': 'Vinos Tintos con 20% de descuento - Oferta limitada',
          'template': 'special_offer',
        },
        'variant_a_stats': {
          'sent': 325,
          'opens': 78,
          'clicks': 23,
          'conversions': 5,
        },
        'variant_b_stats': {
          'sent': 325,
          'opens': 92,
          'clicks': 31,
          'conversions': 8,
        },
      },
      {
        'id': 'ab_test_002',
        'name': 'Test CTA Newsletter',
        'description': 'Optimizar tasa de clic del newsletter mensual',
        'status': 'active',
        'primary_metric': 'click_rate',
        'progress': 0.45,
        'target_sample_size': 800,
        'start_date': DateTime.now().subtract(Duration(days: 3)).toIso8601String(),
        'variant_a': {
          'subject': '📰 Newsletter de Vinos - Marzo 2024',
          'template': 'newsletter',
        },
        'variant_b': {
          'subject': '🍷 Descubre los mejores vinos del mes',
          'template': 'newsletter',
        },
        'variant_a_stats': {
          'sent': 200,
          'opens': 120,
          'clicks': 18,
          'conversions': 2,
        },
        'variant_b_stats': {
          'sent': 200,
          'opens': 135,
          'clicks': 28,
          'conversions': 4,
        },
      },
      {
        'id': 'ab_test_003',
        'name': 'Test Welcome Email',
        'description': 'Optimizar tasa de conversión del email de bienvenida',
        'status': 'completed',
        'primary_metric': 'conversion_rate',
        'progress': 1.0,
        'target_sample_size': 500,
        'start_date': DateTime.now().subtract(Duration(days: 15)).toIso8601String(),
        'end_date': DateTime.now().subtract(Duration(days: 8)).toIso8601String(),
        'winner': 'B',
        'improvement': 15.3,
        'variant_a': {
          'subject': '¡Bienvenido a WineTracker!',
          'template': 'welcome',
        },
        'variant_b': {
          'subject': '🎉 ¡Bienvenido! Tu primera compra con 10% OFF',
          'template': 'welcome',
        },
        'variant_a_stats': {
          'sent': 250,
          'opens': 187,
          'clicks': 45,
          'conversions': 12,
        },
        'variant_b_stats': {
          'sent': 250,
          'opens': 198,
          'clicks': 67,
          'conversions': 19,
        },
      },
      {
        'id': 'ab_test_004',
        'name': 'Test Abandono Carrito',
        'description': 'Optimizar recuperación de carritos abandonados',
        'status': 'draft',
        'primary_metric': 'conversion_rate',
        'progress': 0.0,
        'target_sample_size': 1200,
        'start_date': null,
        'variant_a': {
          'subject': '¿Olvidaste algo en tu carrito?',
          'template': 'cart_reminder',
        },
        'variant_b': {
          'subject': '🔥 Tu carrito te espera - ¡Completa tu compra!',
          'template': 'cart_reminder',
        },
        'variant_a_stats': {
          'sent': 0,
          'opens': 0,
          'clicks': 0,
          'conversions': 0,
        },
        'variant_b_stats': {
          'sent': 0,
          'opens': 0,
          'clicks': 0,
          'conversions': 0,
        },
      },
    ];
  }
} 