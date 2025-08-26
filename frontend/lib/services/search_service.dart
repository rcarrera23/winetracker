import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class SearchService {
  static String get baseUrl => '${ApiConfig.baseUrl}/search';

  /// Búsqueda avanzada de vinos
  static Future<Map<String, dynamic>?> searchWines({
    String? query,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? country,
    String? region,
    String? grapeVariety,
    int? vintage,
    bool? inStock,
    String? sortBy,
    String? sortOrder,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('🔍 SearchService.searchWines - Realizando búsqueda');
      
      final token = await AuthService().getValidToken();
      
      final body = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (query != null && query.isNotEmpty) body['query'] = query;
      if (categoryId != null) body['category_id'] = categoryId;
      if (minPrice != null) body['min_price'] = minPrice;
      if (maxPrice != null) body['max_price'] = maxPrice;
      if (country != null) body['country'] = country;
      if (region != null) body['region'] = region;
      if (grapeVariety != null) body['grape_variety'] = grapeVariety;
      if (vintage != null) body['vintage'] = vintage;
      if (inStock != null) body['in_stock'] = inStock;
      if (sortBy != null) body['sort_by'] = sortBy;
      if (sortOrder != null) body['sort_order'] = sortOrder;

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.post(
        Uri.parse('$baseUrl/wines'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🔍 SearchService.searchWines - ${data['total'] ?? 0} resultados encontrados');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error en búsqueda');
      }
    } catch (e) {
      print('❌ SearchService.searchWines - Error: $e');
      return {
        'success': false,
        'error': 'Error realizando búsqueda: $e'
      };
    }
  }

  /// Búsqueda simple de vinos (GET)
  static Future<Map<String, dynamic>?> searchWinesSimple({
    String? query,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? country,
    String? region,
    String? grapeVariety,
    int? vintage,
    bool? inStock,
    String? sortBy,
    String? sortOrder,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('🔍 SearchService.searchWinesSimple - Búsqueda simple');
      
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (query != null && query.isNotEmpty) queryParams['query'] = query;
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (country != null) queryParams['country'] = country;
      if (region != null) queryParams['region'] = region;
      if (grapeVariety != null) queryParams['grape_variety'] = grapeVariety;
      if (vintage != null) queryParams['vintage'] = vintage.toString();
      if (inStock != null) queryParams['in_stock'] = inStock.toString();
      if (sortBy != null) queryParams['sort_by'] = sortBy;
      if (sortOrder != null) queryParams['sort_order'] = sortOrder;

      final uri = Uri.parse('$baseUrl/wines/simple').replace(
        queryParameters: queryParams,
      );

      final token = await AuthService().getValidToken();
      final headers = <String, String>{};

      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(uri, headers: headers);

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🔍 SearchService.searchWinesSimple - ${data['total'] ?? 0} resultados');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ SearchService.searchWinesSimple - Error: $e');
      return {
        'success': false,
        'error': 'Error en búsqueda: $e'
      };
    }
  }

  /// Obtener filtros disponibles para búsqueda
  static Future<Map<String, dynamic>?> getAvailableFilters() async {
    try {
      print('🔍 SearchService.getAvailableFilters - Obteniendo filtros');
      
      final response = await http.get(
        Uri.parse('$baseUrl/filters'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🔍 SearchService.getAvailableFilters - Filtros obtenidos');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ SearchService.getAvailableFilters - Error: $e');
      return null;
    }
  }

  /// Obtener búsquedas populares
  static Future<List<String>> getPopularSearches() async {
    try {
      print('🔍 SearchService.getPopularSearches - Obteniendo búsquedas populares');
      
      final response = await http.get(
        Uri.parse('$baseUrl/popular'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> searches = data['popular_searches'] ?? [];
        print('🔍 SearchService.getPopularSearches - ${searches.length} búsquedas obtenidas');
        return searches.cast<String>();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ SearchService.getPopularSearches - Error: $e');
      return [];
    }
  }

  /// Guardar búsqueda en historial (si el usuario está logueado)
  static Future<void> saveSearchToHistory(String query) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) return; // No guardamos si no hay usuario logueado

      print('🔍 SearchService.saveSearchToHistory - Guardando: $query');

      final response = await http.post(
        Uri.parse('$baseUrl/history'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'query': query}),
      );

      if (response.statusCode == 200) {
        print('🔍 SearchService.saveSearchToHistory - Búsqueda guardada');
      }
    } catch (e) {
      print('❌ SearchService.saveSearchToHistory - Error: $e');
      // No es crítico si falla, solo continuamos
    }
  }

  /// Obtener historial de búsquedas del usuario
  static Future<List<String>> getSearchHistory() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) return [];

      print('🔍 SearchService.getSearchHistory - Obteniendo historial');

      final response = await http.get(
        Uri.parse('$baseUrl/history'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> history = data['search_history'] ?? [];
        print('🔍 SearchService.getSearchHistory - ${history.length} búsquedas en historial');
        return history.cast<String>();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ SearchService.getSearchHistory - Error: $e');
      return [];
    }
  }

  /// Limpiar historial de búsquedas
  static Future<bool> clearSearchHistory() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) return false;

      print('🔍 SearchService.clearSearchHistory - Limpiando historial');

      final response = await http.delete(
        Uri.parse('$baseUrl/history'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('🔍 SearchService.clearSearchHistory - Historial limpiado');
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('❌ SearchService.clearSearchHistory - Error: $e');
      return false;
    }
  }

  /// Autocompletar búsqueda
  static Future<List<String>> getSearchSuggestions(String query) async {
    try {
      if (query.length < 2) return [];

      print('🔍 SearchService.getSearchSuggestions - Autocompletando: $query');

      final response = await http.get(
        Uri.parse('$baseUrl/suggestions?q=${Uri.encodeComponent(query)}'),
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> suggestions = data['suggestions'] ?? [];
        print('🔍 SearchService.getSearchSuggestions - ${suggestions.length} sugerencias');
        return suggestions.cast<String>();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ SearchService.getSearchSuggestions - Error: $e');
      return [];
    }
  }

  /// Construir query string para búsqueda
  static String buildSearchQuery({
    String? query,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? country,
    String? region,
    String? grapeVariety,
    int? vintage,
    bool? inStock,
  }) {
    final filters = <String>[];

    if (query != null && query.isNotEmpty) {
      filters.add('q=${Uri.encodeComponent(query)}');
    }
    if (categoryId != null) {
      filters.add('category_id=$categoryId');
    }
    if (minPrice != null) {
      filters.add('min_price=$minPrice');
    }
    if (maxPrice != null) {
      filters.add('max_price=$maxPrice');
    }
    if (country != null) {
      filters.add('country=${Uri.encodeComponent(country)}');
    }
    if (region != null) {
      filters.add('region=${Uri.encodeComponent(region)}');
    }
    if (grapeVariety != null) {
      filters.add('grape_variety=${Uri.encodeComponent(grapeVariety)}');
    }
    if (vintage != null) {
      filters.add('vintage=$vintage');
    }
    if (inStock != null) {
      filters.add('in_stock=$inStock');
    }

    return filters.join('&');
  }
}