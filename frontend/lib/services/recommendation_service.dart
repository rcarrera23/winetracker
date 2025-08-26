import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class RecommendationService {
  static String get baseUrl => '${ApiConfig.baseUrl}/recommendations';

  /// Obtener vinos similares a uno específico
  static Future<Map<String, dynamic>?> getSimilarWines({
    required String wineId,
    int limit = 6,
  }) async {
    try {
      print('🍷 RecommendationService.getSimilarWines - Obteniendo similares a: $wineId');
      
      final response = await http.get(
        Uri.parse('$baseUrl/similar/$wineId?limit=$limit'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService.getSimilarWines - ${data['similar_wines']?.length ?? 0} recomendaciones');
        return data;
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'error': 'No se encontraron vinos similares',
          'similar_wines': []
        };
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ RecommendationService.getSimilarWines - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo recomendaciones: $e',
        'similar_wines': []
      };
    }
  }

  /// Obtener recomendaciones personalizadas para el usuario logueado
  static Future<Map<String, dynamic>?> getPersonalizedRecommendations({
    int limit = 10,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        return await _getDefaultRecommendations(limit: limit);
      }

      print('🍷 RecommendationService.getPersonalizedRecommendations - Para usuario logueado');
      
      final response = await http.get(
        Uri.parse('$baseUrl/personalized?limit=$limit'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService.getPersonalizedRecommendations - ${data['recommendations']?.length ?? 0} recomendaciones');
        return data;
      } else {
        // Si falla, devolver recomendaciones por defecto
        return await _getDefaultRecommendations(limit: limit);
      }
    } catch (e) {
      print('❌ RecommendationService.getPersonalizedRecommendations - Error: $e');
      return await _getDefaultRecommendations(limit: limit);
    }
  }

  /// Obtener recomendaciones por categoría
  static Future<Map<String, dynamic>?> getRecommendationsByCategory({
    required String categoryId,
    int limit = 8,
  }) async {
    try {
      print('🍷 RecommendationService.getRecommendationsByCategory - Categoría: $categoryId');
      
      final response = await http.get(
        Uri.parse('$baseUrl/category/$categoryId?limit=$limit'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService.getRecommendationsByCategory - ${data['recommendations']?.length ?? 0} recomendaciones');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ RecommendationService.getRecommendationsByCategory - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo recomendaciones: $e',
        'recommendations': []
      };
    }
  }

  /// Obtener recomendaciones basadas en el historial de compras
  static Future<Map<String, dynamic>?> getRecommendationsBasedOnPurchases({
    int limit = 8,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        return await _getDefaultRecommendations(limit: limit);
      }

      print('🍷 RecommendationService.getRecommendationsBasedOnPurchases - Basado en compras');
      
      final response = await http.get(
        Uri.parse('$baseUrl/based-on-purchases?limit=$limit'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService.getRecommendationsBasedOnPurchases - ${data['recommendations']?.length ?? 0} recomendaciones');
        return data;
      } else {
        return await _getDefaultRecommendations(limit: limit);
      }
    } catch (e) {
      print('❌ RecommendationService.getRecommendationsBasedOnPurchases - Error: $e');
      return await _getDefaultRecommendations(limit: limit);
    }
  }

  /// Obtener vinos en tendencia
  static Future<Map<String, dynamic>?> getTrendingWines({
    int limit = 10,
    String period = 'week', // 'week', 'month', 'year'
  }) async {
    try {
      print('🍷 RecommendationService.getTrendingWines - Tendencias del $period');
      
      final response = await http.get(
        Uri.parse('$baseUrl/trending?limit=$limit&period=$period'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService.getTrendingWines - ${data['trending_wines']?.length ?? 0} vinos en tendencia');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ RecommendationService.getTrendingWines - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo tendencias: $e',
        'trending_wines': []
      };
    }
  }

  /// Obtener recomendaciones para regalo (por precio)
  static Future<Map<String, dynamic>?> getGiftRecommendations({
    required double minPrice,
    required double maxPrice,
    int limit = 8,
    String? occasion, // 'birthday', 'anniversary', 'holiday', etc.
  }) async {
    try {
      print('🍷 RecommendationService.getGiftRecommendations - Regalos \$${minPrice}-\$${maxPrice}');
      
      final queryParams = {
        'min_price': minPrice.toString(),
        'max_price': maxPrice.toString(),
        'limit': limit.toString(),
      };

      if (occasion != null) {
        queryParams['occasion'] = occasion;
      }

      final uri = Uri.parse('$baseUrl/gifts').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(uri);

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService.getGiftRecommendations - ${data['gift_recommendations']?.length ?? 0} opciones de regalo');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ RecommendationService.getGiftRecommendations - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo recomendaciones de regalo: $e',
        'gift_recommendations': []
      };
    }
  }

  /// Registrar interacción del usuario con una recomendación
  static Future<void> trackRecommendationInteraction({
    required String wineId,
    required String interactionType, // 'view', 'click', 'add_to_cart', 'purchase'
    String? context, // 'similar', 'personalized', 'trending', etc.
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) return;

      print('📊 RecommendationService.trackRecommendationInteraction - $interactionType en $wineId');

      final body = {
        'wine_id': wineId,
        'interaction_type': interactionType,
      };

      if (context != null) {
        body['context'] = context;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/track-interaction'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print('📊 RecommendationService.trackRecommendationInteraction - Interacción registrada');
      }
    } catch (e) {
      print('❌ RecommendationService.trackRecommendationInteraction - Error: $e');
      // No es crítico si falla, solo continuamos
    }
  }

  /// Obtener recomendaciones por defecto (fallback)
  static Future<Map<String, dynamic>?> _getDefaultRecommendations({
    int limit = 10,
  }) async {
    try {
      print('🍷 RecommendationService._getDefaultRecommendations - Recomendaciones por defecto');
      
      final response = await http.get(
        Uri.parse('$baseUrl/default?limit=$limit'),
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🍷 RecommendationService._getDefaultRecommendations - ${data['recommendations']?.length ?? 0} recomendaciones por defecto');
        return data;
      } else {
        // Si tampoco hay recomendaciones por defecto, devolver estructura vacía
        return {
          'success': true,
          'recommendations': [],
          'message': 'No hay recomendaciones disponibles'
        };
      }
    } catch (e) {
      print('❌ RecommendationService._getDefaultRecommendations - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo recomendaciones por defecto: $e',
        'recommendations': []
      };
    }
  }

  /// Obtener métricas de recomendaciones (admin)
  static Future<Map<String, dynamic>?> getRecommendationMetrics() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📊 RecommendationService.getRecommendationMetrics - Obteniendo métricas');
      
      final response = await http.get(
        Uri.parse('$baseUrl/metrics'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📊 RecommendationService.getRecommendationMetrics - Métricas obtenidas');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ RecommendationService.getRecommendationMetrics - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo métricas: $e'
      };
    }
  }
}