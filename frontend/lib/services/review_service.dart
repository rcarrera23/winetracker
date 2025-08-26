import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review.dart';
import '../config/api_config.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ReviewService {
  static const String _baseUrl = '/reviews';
  static String get baseUrl => '${ApiConfig.baseUrl}/reviews';

  // ============================================================================
  // 🔍 OBTENER REVIEWS
  // ============================================================================

  /// Obtener reviews de un vino con paginación completa
  static Future<Map<String, dynamic>?> getWineReviews(
    String wineId, {
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('📝 ReviewService.getWineReviews - Obteniendo reviews del vino: $wineId');
      
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      
      final endpoint = '$_baseUrl/wine/$wineId?$queryString';
      final response = await ApiService.get(endpoint);
      
      if (response != null) {
        final reviews = (response['reviews'] as List<dynamic>?)
            ?.map((reviewJson) => Review.fromJson(reviewJson))
            .toList() ?? [];
        
        print('📝 ReviewService.getWineReviews - Reviews encontrados: ${reviews.length}');
        
        return {
          'reviews': reviews,
          'total': response['total'] ?? 0,
          'page': response['page'] ?? page,
          'limit': response['limit'] ?? limit,
          'average_rating': response['average_rating'] ?? 0.0,
          'rating_distribution': response['rating_distribution'] ?? {},
        };
      }
      
      return {
        'reviews': <Review>[],
        'total': 0,
        'page': page,
        'limit': limit,
        'average_rating': 0.0,
        'rating_distribution': {},
      };
    } catch (e) {
      print('📝 ReviewService.getWineReviews - Error: $e');
      return null;
    }
  }

  /// Obtener estadísticas de reviews de un vino
  static Future<Map<String, dynamic>?> getWineReviewStats(String wineId) async {
    try {
      print('📝 ReviewService.getWineReviewStats - Obteniendo estadísticas del vino: $wineId');
      
      final response = await ApiService.get('$_baseUrl/wine/$wineId/stats');
      
      if (response != null) {
        print('📝 ReviewService.getWineReviewStats - Estadísticas obtenidas');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📝 ReviewService.getWineReviewStats - Error: $e');
      return null;
    }
  }

  /// Obtener review específico por ID
  static Future<Review?> getReviewById(String reviewId) async {
    try {
      print('📝 ReviewService.getReviewById - Obteniendo review: $reviewId');
      
      final response = await ApiService.get('$_baseUrl/$reviewId');
      
      if (response != null) {
        final review = Review.fromJson(response);
        print('📝 ReviewService.getReviewById - Review encontrado');
        return review;
      }
      
      return null;
    } catch (e) {
      print('📝 ReviewService.getReviewById - Error: $e');
      return null;
    }
  }

  /// Obtener reviews del usuario actual
  static Future<List<Review>?> getUserReviews({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('📝 ReviewService.getUserReviews - Obteniendo reviews del usuario');
      
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      
      final endpoint = '$_baseUrl/user/me?$queryString';
      final response = await ApiService.get(endpoint);
      
      if (response != null && response is List) {
        final reviews = (response as List)
            .map((reviewJson) => Review.fromJson(reviewJson))
            .toList();
        
        print('📝 ReviewService.getUserReviews - Reviews del usuario: ${reviews.length}');
        return reviews;
      }
      
      return [];
    } catch (e) {
      print('📝 ReviewService.getUserReviews - Error: $e');
      return [];
    }
  }

  // ============================================================================
  // ✏️ CREAR Y MODIFICAR REVIEWS
  // ============================================================================

  /// Crear nueva review
  static Future<Map<String, dynamic>?> createReview({
    required String wineId,
    required int rating,
    required String comment,
    String? title,
    List<String>? tags,
    bool? wouldRecommend,
  }) async {
    try {
      print('📝 ReviewService.createReview - Creando review para vino: $wineId');
      
      final reviewData = {
        'wine_id': wineId,
        'rating': rating,
        'comment': comment,
      };
      
      if (title != null && title.isNotEmpty) {
        reviewData['title'] = title;
      }
      
      if (tags != null && tags.isNotEmpty) {
        reviewData['tags'] = tags;
      }
      
      if (wouldRecommend != null) {
        reviewData['would_recommend'] = wouldRecommend;
      }
      
      final response = await ApiService.post(_baseUrl, body: reviewData);
      
      if (response != null) {
        print('📝 ReviewService.createReview - Review creado exitosamente');
        return response;
      }
      
      return null;
    } catch (e) {
      print('📝 ReviewService.createReview - Error: $e');
      return null;
    }
  }

  /// Actualizar review existente
  static Future<bool> updateReview({
    required String reviewId,
    int? rating,
    String? comment,
    String? title,
    List<String>? tags,
    bool? wouldRecommend,
  }) async {
    try {
      print('📝 ReviewService.updateReview - Actualizando review: $reviewId');
      
      final reviewData = <String, dynamic>{};
      
      if (rating != null) reviewData['rating'] = rating;
      if (comment != null) reviewData['comment'] = comment;
      if (title != null) reviewData['title'] = title;
      if (tags != null) reviewData['tags'] = tags;
      if (wouldRecommend != null) reviewData['would_recommend'] = wouldRecommend;
      
      final response = await ApiService.put('$_baseUrl/$reviewId', body: reviewData);
      
      if (response != null) {
        print('📝 ReviewService.updateReview - Review actualizado exitosamente');
        return true;
      }
      
      return false;
    } catch (e) {
      print('📝 ReviewService.updateReview - Error: $e');
      return false;
    }
  }

  /// Eliminar review
  static Future<bool> deleteReview(String reviewId) async {
    try {
      print('📝 ReviewService.deleteReview - Eliminando review: $reviewId');
      
      final response = await ApiService.delete('$_baseUrl/$reviewId');
      
      if (response != null) {
        print('📝 ReviewService.deleteReview - Review eliminado exitosamente');
        return true;
      }
      
      return false;
    } catch (e) {
      print('📝 ReviewService.deleteReview - Error: $e');
      return false;
    }
  }

  // ============================================================================
  // 👍 INTERACCIONES CON REVIEWS
  // ============================================================================

  /// Marcar review como útil
  static Future<bool> markReviewHelpful(String reviewId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📝 ReviewService.markReviewHelpful - Marcando como útil: $reviewId');
      
      final response = await http.post(
        Uri.parse('$baseUrl/$reviewId/helpful'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('📝 ReviewService.markReviewHelpful - Marcado como útil exitosamente');
        return true;
      } else {
        print('📝 ReviewService.markReviewHelpful - Error ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      print('📝 ReviewService.markReviewHelpful - Error: $e');
      return false;
    }
  }

  /// Reportar review como inapropiado
  static Future<bool> reportReview(String reviewId, String reason) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📝 ReviewService.reportReview - Reportando review: $reviewId');
      
      final response = await http.post(
        Uri.parse('$baseUrl/$reviewId/report'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'reason': reason}),
      );

      if (response.statusCode == 200) {
        print('📝 ReviewService.reportReview - Review reportado exitosamente');
        return true;
      } else {
        print('📝 ReviewService.reportReview - Error ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      print('📝 ReviewService.reportReview - Error: $e');
      return false;
    }
  }

  // ============================================================================
  // 📊 FUNCIONES DE UTILIDAD Y ANÁLISIS
  // ============================================================================

  /// Calcular estadísticas de rating
  static Map<String, dynamic> calculateRatingStats(List<Review> reviews) {
    if (reviews.isEmpty) {
      return {
        'average_rating': 0.0,
        'total_reviews': 0,
        'rating_distribution': {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
        'recommendation_percentage': 0.0,
      };
    }

    final totalRating = reviews.fold(0.0, (sum, review) => sum + review.rating);
    final averageRating = totalRating / reviews.length;

    final ratingDistribution = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    int recommendationCount = 0;

    for (final review in reviews) {
      ratingDistribution[review.rating] = (ratingDistribution[review.rating] ?? 0) + 1;
      if (review.wouldRecommend == true) {
        recommendationCount++;
      }
    }

    final recommendationPercentage = reviews.isNotEmpty 
        ? (recommendationCount / reviews.length) * 100 
        : 0.0;

    return {
      'average_rating': double.parse(averageRating.toStringAsFixed(1)),
      'total_reviews': reviews.length,
      'rating_distribution': ratingDistribution,
      'recommendation_percentage': double.parse(recommendationPercentage.toStringAsFixed(1)),
    };
  }

  /// Validar datos de review
  static Map<String, dynamic> validateReviewData({
    required int rating,
    required String comment,
    String? title,
  }) {
    final errors = <String>[];

    // Validar rating
    if (rating < 1 || rating > 5) {
      errors.add('El rating debe estar entre 1 y 5 estrellas');
    }

    // Validar comentario
    if (comment.trim().isEmpty) {
      errors.add('El comentario es requerido');
    } else if (comment.trim().length < 10) {
      errors.add('El comentario debe tener al menos 10 caracteres');
    } else if (comment.trim().length > 1000) {
      errors.add('El comentario no puede exceder 1000 caracteres');
    }

    // Validar título (opcional)
    if (title != null && title.trim().isNotEmpty) {
      if (title.trim().length < 3) {
        errors.add('El título debe tener al menos 3 caracteres');
      } else if (title.trim().length > 100) {
        errors.add('El título no puede exceder 100 caracteres');
      }
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Obtener etiquetas sugeridas para reviews
  static List<String> getSuggestedTags() {
    return [
      'Excelente',
      'Recomendado',
      'Buen precio',
      'Calidad premium',
      'Para ocasiones especiales',
      'Vino de mesa',
      'Frutado',
      'Seco',
      'Dulce',
      'Suave',
      'Intenso',
      'Equilibrado',
      'Para principiantes',
      'Para expertos',
      'Regalo perfecto',
    ];
  }

  /// Obtener razones de reporte disponibles
  static List<Map<String, String>> getReportReasons() {
    return [
      {'value': 'spam', 'label': 'Spam o contenido comercial'},
      {'value': 'inappropriate', 'label': 'Contenido inapropiado'},
      {'value': 'fake', 'label': 'Review falso'},
      {'value': 'offensive', 'label': 'Lenguaje ofensivo'},
      {'value': 'irrelevant', 'label': 'No relacionado con el producto'},
      {'value': 'other', 'label': 'Otro motivo'},
    ];
  }

  /// Formatear fecha de review para mostrar
  static String formatReviewDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Hoy';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? 'Hace 1 semana' : 'Hace $weeks semanas';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? 'Hace 1 mes' : 'Hace $months meses';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? 'Hace 1 año' : 'Hace $years años';
    }
  }

  /// Generar resumen de review para mostrar en lista
  static String generateReviewSummary(String comment, {int maxLength = 100}) {
    if (comment.length <= maxLength) {
      return comment;
    }
    
    return '${comment.substring(0, maxLength).trim()}...';
  }

  /// Obtener color del rating para UI
  static String getRatingColor(int rating) {
    switch (rating) {
      case 5:
        return '#4CAF50'; // Verde
      case 4:
        return '#8BC34A'; // Verde claro
      case 3:
        return '#FFC107'; // Amarillo
      case 2:
        return '#FF9800'; // Naranja
      case 1:
        return '#F44336'; // Rojo
      default:
        return '#9E9E9E'; // Gris
    }
  }

  /// Verificar si el usuario puede editar/eliminar una review
  static bool canUserModifyReview(Review review, String currentUserId) {
    return review.userId == currentUserId;
  }
} 