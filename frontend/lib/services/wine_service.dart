import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wine_tracker_flutter/models/wine.dart';
import 'package:wine_tracker_flutter/services/api_service.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class WineService {
  static const String _baseUrl = '/wines';
  static String get baseUrl => '${ApiConfig.baseUrl}/wines';

  /// Obtener lista de vinos con paginación
  static Future<Map<String, dynamic>?> getWines({
    String? categoryId,
    String? searchQuery,
    int page = 1,
    int limit = 20,
  }) async {
    print('🍷 WineService.getWines - Iniciando llamada');
    print('🍷 WineService.getWines - Parámetros: categoryId=$categoryId, searchQuery=$searchQuery, page=$page, limit=$limit');
    
    try {
      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams['category_id'] = categoryId;
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }

      print('🍷 WineService.getWines - Query params: $queryParams');
      print('🍷 WineService.getWines - Llamando a ApiService.get con endpoint: /wines/');
      
      final response = await ApiService.get('/wines/', queryParams: queryParams);
      
      print('🍷 WineService.getWines - Response recibido: ${response != null}');
      print('🍷 WineService.getWines - Tipo de response: ${response.runtimeType}');
      
      if (response != null) {
        print('🍷 WineService.getWines - Response no es null');
        print('🍷 WineService.getWines - Contenido completo: $response');
        
        if (response is Map<String, dynamic>) {
          print('🍷 WineService.getWines - Response es Map<String, dynamic>');
          print('🍷 WineService.getWines - Claves disponibles: ${response.keys.toList()}');
          
          if (response['wines'] != null) {
            print('🍷 WineService.getWines - wines no es null');
            print('🍷 WineService.getWines - Tipo de wines: ${response['wines'].runtimeType}');
            print('🍷 WineService.getWines - Cantidad de wines: ${response['wines'].length}');
            
            final List<dynamic> winesJson = response['wines'];
            print('🍷 WineService.getWines - winesJson: ${winesJson.runtimeType}');
            print('🍷 WineService.getWines - Primer elemento: ${winesJson.isNotEmpty ? winesJson.first : 'Lista vacía'}');
            
            final wines = winesJson.map((json) {
              try {
                print('🍷 WineService.getWines - Parseando vino: $json');
                return Wine.fromJson(json);
              } catch (e) {
                print('🍷 WineService.getWines - Error parseando vino: $e');
                print('🍷 WineService.getWines - JSON problemático: $json');
                rethrow;
              }
            }).toList();
            
            print('🍷 WineService.getWines - Vinos parseados exitosamente: ${wines.length}');
            
            final total = response['total'] ?? 0;
            final currentPage = response['page'] ?? page;
            final currentLimit = response['limit'] ?? limit;
            
            print('🍷 WineService.getWines - Valores finales: total=$total, page=$currentPage, limit=$currentLimit');
            
            return {
              'wines': wines,
              'total': total,
              'page': currentPage,
              'limit': currentLimit,
            };
          } else {
            print('❌ WineService.getWines - wines ES null en response');
            print('❌ WineService.getWines - Estructura del response: $response');
            return {
              'wines': <Wine>[],
              'total': 0,
              'page': page,
              'limit': limit,
            };
          }
        } else {
          print('❌ WineService.getWines - Response NO es Map<String, dynamic>');
          print('❌ WineService.getWines - Tipo real: ${response.runtimeType}');
          return {
            'wines': <Wine>[],
            'total': 0,
            'page': page,
            'limit': limit,
          };
        }
      } else {
        print('❌ WineService.getWines - Response ES null');
        return {
          'wines': <Wine>[],
          'total': 0,
          'page': page,
          'limit': limit,
        };
      }
    } catch (e) {
      print('❌ WineService.getWines - Error: $e');
      print('❌ WineService.getWines - Stack trace: ${StackTrace.current}');
      // NUNCA devolver null - siempre devolver un array válido
      return {
        'wines': <Wine>[],
        'total': 0,
        'page': page,
        'limit': limit,
      };
    }
  }

  // Obtener vino por ID
  static Future<Wine?> getWineById(String wineId) async {
    try {
      print('🍷 WineService.getWineById - Obteniendo vino: $wineId');
      
      final response = await ApiService.get('$_baseUrl/$wineId');
      
      if (response != null && response is Map<String, dynamic>) {
        final wine = Wine.fromJson(response);
        print('🍷 WineService.getWineById - Vino encontrado: ${wine.name}');
        return wine;
      }
      
      print('🍷 WineService.getWineById - Vino no encontrado');
      // Asegurar que siempre devolvemos un Wine válido
      return Wine(
        id: '',
        name: '',
        description: 'Error al cargar vino',
        price: 0.0,
        stockQuantity: 0,
        category: '',
        variety: '',
        region: '',
        country: '',
        year: null,
        winery: '',
        alcoholContent: null,
        rating: null,
        sku: '',
        barcode: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('🍷 WineService.getWineById - Error: $e');
      // Asegurar que siempre devolvemos un Wine válido
      return Wine(
        id: '',
        name: '',
        description: 'Error al cargar vino',
        price: 0.0,
        stockQuantity: 0,
        category: '',
        variety: '',
        region: '',
        country: '',
        year: null,
        winery: '',
        alcoholContent: null,
        rating: null,
        sku: '',
        barcode: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  // Obtener categorías
  static Future<List<Map<String, dynamic>>?> getCategories() async {
    try {
      print('🍷 WineService.getCategories - Obteniendo categorías');
      
      final response = await ApiService.get('/wines/categories/');
      
      if (response != null && response is List) {
        final categories = (response as List).map((category) => category as Map<String, dynamic>).toList();
        print('🍷 WineService.getCategories - Categorías encontradas: ${categories.length}');
        return categories;
      }
      
      print('🍷 WineService.getCategories - No se encontraron categorías');
      return <Map<String, dynamic>>[];
    } catch (e) {
      print('🍷 WineService.getCategories - Error: $e');
      return <Map<String, dynamic>>[];
    }
  }

  // Crear nuevo vino (admin)
  static Future<Map<String, dynamic>?> createWine(Map<String, dynamic> wineData) async {
    try {
      print('🍷 WineService.createWine - Creando nuevo vino');
      print('🍷 WineService.createWine - Datos recibidos: $wineData');
      print('🍷 WineService.createWine - URL: $_baseUrl');
      
      final response = await ApiService.post(_baseUrl, body: wineData);
      
      print('🍷 WineService.createWine - Response: $response');
      print('🍷 WineService.createWine - Tipo de response: ${response.runtimeType}');
      
      if (response != null) {
        print('🍷 WineService.createWine - Vino creado exitosamente');
        print('🍷 WineService.createWine - Response completo: $response');
        return response;
      }
      
      print('🍷 WineService.createWine - Error al crear vino - Response null');
      return {'success': false, 'error': 'Error al crear vino - Response null'};
    } catch (e) {
      print('🍷 WineService.createWine - Error: $e');
      print('🍷 WineService.createWine - Stack trace: ${StackTrace.current}');
      return {'success': false, 'error': 'Error al crear vino: $e'};
    }
  }

  // Actualizar vino (admin)
  static Future<Map<String, dynamic>?> updateWine(String wineId, Map<String, dynamic> wineData) async {
    try {
      print('🍷 WineService.updateWine - Actualizando vino: $wineId');
      
      final response = await ApiService.put('$_baseUrl/$wineId', body: wineData);
      
      if (response != null) {
        print('🍷 WineService.updateWine - Vino actualizado exitosamente');
        return response;
      }
      
      print('🍷 WineService.updateWine - Error al actualizar vino');
      return {'success': false, 'error': 'Error al actualizar vino'};
    } catch (e) {
      print('🍷 WineService.updateWine - Error: $e');
      return {'success': false, 'error': 'Error al actualizar vino: $e'};
    }
  }

  // Eliminar vino (admin)
  static Future<Map<String, dynamic>?> deleteWine(String wineId) async {
    try {
      print('🍷 WineService.deleteWine - Eliminando vino: $wineId');
      
      final response = await ApiService.delete('$_baseUrl/$wineId');
      
      if (response != null) {
        print('🍷 WineService.deleteWine - Vino eliminado exitosamente');
        return response;
      }
      
      print('🍷 WineService.deleteWine - Error al eliminar vino');
      return {'success': false, 'error': 'Error al eliminar vino'};
    } catch (e) {
      print('🍷 WineService.deleteWine - Error: $e');
      return {'success': false, 'error': 'Error al eliminar vino: $e'};
    }
  }

  // Crear categoría (admin)
  static Future<Map<String, dynamic>?> createCategory(Map<String, dynamic> categoryData) async {
    try {
      print('🍷 WineService.createCategory - Creando nueva categoría');
      
      final response = await ApiService.post('/wines/categories/', body: categoryData);
      
      if (response != null) {
        print('🍷 WineService.createCategory - Categoría creada exitosamente');
        return response;
      }
      
      print('🍷 WineService.createCategory - Error al crear categoría');
      return {'success': false, 'error': 'Error al crear categoría'};
    } catch (e) {
      print('🍷 WineService.createCategory - Error: $e');
      return {'success': false, 'error': 'Error al crear categoría: $e'};
    }
  }

  // ============================================================================
  // 🆕 NUEVAS FUNCIONALIDADES EXPANDIDAS
  // ============================================================================

  /// Obtener vinos populares o destacados
  static Future<List<Wine>?> getFeaturedWines({int limit = 10}) async {
    try {
      print('🍷 WineService.getFeaturedWines - Obteniendo vinos destacados');
      
      final response = await getWines(
        limit: limit,
      );
      
      if (response != null && response['wines'] != null) {
        final wines = response['wines'] as List<Wine>;
        print('🍷 WineService.getFeaturedWines - Encontrados: ${wines.length}');
        return wines;
      }
      
      return [];
    } catch (e) {
      print('🍷 WineService.getFeaturedWines - Error: $e');
      return [];
    }
  }

  /// Buscar vinos por múltiples criterios con operador AND/OR
  static Future<Map<String, dynamic>?> searchWinesAdvanced({
    String? searchTerm,
    List<String>? countries,
    List<String>? regions,
    List<String>? grapeVarieties,
    double? minPrice,
    double? maxPrice,
    int? minVintage,
    int? maxVintage,
    List<String>? categoryIds,
    bool onlyInStock = false,
    String sortBy = 'name',
    String sortOrder = 'asc',
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('🍷 WineService.searchWinesAdvanced - Búsqueda avanzada');
      
      final Map<String, String> queryParams = {};
      
      if (searchTerm != null && searchTerm.isNotEmpty) {
        queryParams['search'] = searchTerm;
      }
      
      if (countries != null && countries.isNotEmpty) {
        queryParams['country'] = countries.join(',');
      }
      
      if (regions != null && regions.isNotEmpty) {
        queryParams['region'] = regions.join(',');
      }
      
      if (grapeVarieties != null && grapeVarieties.isNotEmpty) {
        queryParams['grape_variety'] = grapeVarieties.join(',');
      }
      
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (minVintage != null) queryParams['min_vintage'] = minVintage.toString();
      if (maxVintage != null) queryParams['max_vintage'] = maxVintage.toString();
      
      if (categoryIds != null && categoryIds.isNotEmpty) {
        queryParams['category_id'] = categoryIds.join(',');
      }
      
      if (onlyInStock) queryParams['in_stock'] = 'true';
      
      queryParams['sort_by'] = sortBy;
      queryParams['sort_order'] = sortOrder;
      queryParams['page'] = page.toString();
      queryParams['limit'] = limit.toString();

      // Construir la URL con query parameters
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '$_baseUrl${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await ApiService.get(endpoint);
      
      if (response != null) {
        print('🍷 WineService.searchWinesAdvanced - Búsqueda completada');
        return response;
      }
      
      return {'wines': <Wine>[], 'total': 0, 'page': page, 'limit': limit};
    } catch (e) {
      print('🍷 WineService.searchWinesAdvanced - Error: $e');
      return {'wines': <Wine>[], 'total': 0, 'page': page, 'limit': limit};
    }
  }

  /// Obtener países disponibles en el catálogo
  static Future<List<String>?> getAvailableCountries() async {
    try {
      print('🍷 WineService.getAvailableCountries - Obteniendo países');
      
      final response = await ApiService.get('$_baseUrl/countries');
      
      if (response != null && response is List) {
        final countries = (response as List).map((country) => country.toString()).toList();
        print('🍷 WineService.getAvailableCountries - Países encontrados: ${countries.length}');
        return countries;
      }
      
      return [];
    } catch (e) {
      print('🍷 WineService.getAvailableCountries - Error: $e');
      return [];
    }
  }

  /// Obtener regiones disponibles por país
  static Future<List<String>?> getRegionsByCountry(String country) async {
    try {
      print('🍷 WineService.getRegionsByCountry - Obteniendo regiones para: $country');
      
      final response = await ApiService.get('$_baseUrl/regions?country=${Uri.encodeComponent(country)}');
      
      if (response != null && response is List) {
        final regions = (response as List).map((region) => region.toString()).toList();
        print('🍷 WineService.getRegionsByCountry - Regiones encontradas: ${regions.length}');
        return regions;
      }
      
      return [];
    } catch (e) {
      print('🍷 WineService.getRegionsByCountry - Error: $e');
      return [];
    }
  }

  /// Obtener variedades de uva disponibles
  static Future<List<String>?> getAvailableGrapeVarieties() async {
    try {
      print('🍷 WineService.getAvailableGrapeVarieties - Obteniendo variedades');
      
      final response = await ApiService.get('$_baseUrl/grape-varieties');
      
      if (response != null && response is List) {
        final varieties = (response as List).map((variety) => variety.toString()).toList();
        print('🍷 WineService.getAvailableGrapeVarieties - Variedades encontradas: ${varieties.length}');
        return varieties;
      }
      
      return [];
    } catch (e) {
      print('🍷 WineService.getAvailableGrapeVarieties - Error: $e');
      return [];
    }
  }

  /// Obtener rango de años (vintages) disponibles
  static Future<Map<String, int>?> getVintageRange() async {
    try {
      print('🍷 WineService.getVintageRange - Obteniendo rango de años');
      
      final response = await ApiService.get('$_baseUrl/vintage-range');
      
      if (response != null && response is Map<String, dynamic>) {
        final minYear = response['min_vintage'] as int? ?? 1900;
        final maxYear = response['max_vintage'] as int? ?? DateTime.now().year;
        
        print('🍷 WineService.getVintageRange - Rango: $minYear - $maxYear');
        return {
          'min_vintage': minYear,
          'max_vintage': maxYear,
        };
      }
      
      return {
        'min_vintage': 1900,
        'max_vintage': DateTime.now().year,
      };
    } catch (e) {
      print('🍷 WineService.getVintageRange - Error: $e');
      return {
        'min_vintage': 1900,
        'max_vintage': DateTime.now().year,
      };
    }
  }

  /// Obtener estadísticas del catálogo de vinos
  static Future<Map<String, dynamic>?> getCatalogStats() async {
    try {
      print('🍷 WineService.getCatalogStats - Obteniendo estadísticas');
      
      final response = await ApiService.get('$_baseUrl/stats');
      
      if (response != null) {
        print('🍷 WineService.getCatalogStats - Estadísticas obtenidas');
        return response;
      }
      
      return {'total_wines': 0, 'total_categories': 0, 'avg_price': 0.0};
    } catch (e) {
      print('🍷 WineService.getCatalogStats - Error: $e');
      return {'total_wines': 0, 'total_categories': 0, 'avg_price': 0.0};
    }
  }

  /// Crear múltiples vinos en lote (admin)
  static Future<Map<String, dynamic>?> createWinesBatch(List<Map<String, dynamic>> winesData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🍷 WineService.createWinesBatch - Creando ${winesData.length} vinos');
      
      final response = await http.post(
        Uri.parse('$baseUrl/batch'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'wines': winesData}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('🍷 WineService.createWinesBatch - Lote creado exitosamente');
        return data;
      } else {
        print('🍷 WineService.createWinesBatch - Error ${response.statusCode}: ${response.body}');
        return {'success': false, 'error': 'Error ${response.statusCode}: ${response.body}'};
      }
    } catch (e) {
      print('🍷 WineService.createWinesBatch - Error: $e');
      return {'success': false, 'error': 'Error al crear lote: $e'};
    }
  }

  /// Actualizar stock de un vino (admin)
  static Future<bool> updateWineStock(String wineId, int newStock) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🍷 WineService.updateWineStock - Actualizando stock del vino: $wineId');
      
      final response = await http.patch(
        Uri.parse('$baseUrl/$wineId/stock'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'stock': newStock}),
      );

      if (response.statusCode == 200) {
        print('🍷 WineService.updateWineStock - Stock actualizado exitosamente');
        return true;
      } else {
        print('🍷 WineService.updateWineStock - Error ${response.statusCode}: ${response.body}');
        return false;
      }
    } catch (e) {
      print('🍷 WineService.updateWineStock - Error: $e');
      return false;
    }
  }

  /// Obtener vinos por categoría con paginación
  static Future<Map<String, dynamic>?> getWinesByCategory(
    String categoryId, {
    int page = 1,
    int limit = 20,
    String sortBy = 'name',
    String sortOrder = 'asc',
  }) async {
    try {
      print('🍷 WineService.getWinesByCategory - Categoría: $categoryId');
      
      return await getWines(
        categoryId: categoryId,
        page: page,
        limit: limit,
      );
    } catch (e) {
      print('🍷 WineService.getWinesByCategory - Error: $e');
      return {'wines': <Wine>[], 'total': 0, 'page': page, 'limit': limit};
    }
  }

  /// Validar datos de vino antes de crear/actualizar
  static Map<String, dynamic> validateWineData(Map<String, dynamic> wineData) {
    final errors = <String>[];
    
    // Validaciones básicas
    if (wineData['name'] == null || wineData['name'].toString().trim().isEmpty) {
      errors.add('El nombre es requerido');
    }
    
    if (wineData['price'] == null || wineData['price'] <= 0) {
      errors.add('El precio debe ser mayor a 0');
    }
    
    if (wineData['country'] == null || wineData['country'].toString().trim().isEmpty) {
      errors.add('El país es requerido');
    }
    
    if (wineData['grape_variety'] == null || wineData['grape_variety'].toString().trim().isEmpty) {
      errors.add('La variedad de uva es requerida');
    }
    
    if (wineData['vintage'] != null) {
      final vintage = int.tryParse(wineData['vintage'].toString());
      final currentYear = DateTime.now().year;
      if (vintage == null || vintage < 1800 || vintage > currentYear + 1) {
        errors.add('El año debe estar entre 1800 y ${currentYear + 1}');
      }
    }
    
    if (wineData['stock'] != null) {
      final stock = int.tryParse(wineData['stock'].toString());
      if (stock == null || stock < 0) {
        errors.add('El stock debe ser un número positivo');
      }
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Obtener opciones de ordenamiento disponibles
  static List<Map<String, String>> getSortingOptions() {
    return [
      {'value': 'name', 'label': 'Nombre'},
      {'value': 'price', 'label': 'Precio'},
      {'value': 'vintage', 'label': 'Año'},
      {'value': 'rating', 'label': 'Calificación'},
      {'value': 'country', 'label': 'País'},
      {'value': 'grape_variety', 'label': 'Variedad'},
      {'value': 'created_at', 'label': 'Fecha de creación'},
    ];
  }

  /// Obtener rangos de precio predefinidos
  static List<Map<String, dynamic>> getPriceRanges() {
    return [
      {'min': 0, 'max': 20, 'label': 'Menos de \$20'},
      {'min': 20, 'max': 50, 'label': '\$20 - \$50'},
      {'min': 50, 'max': 100, 'label': '\$50 - \$100'},
      {'min': 100, 'max': 200, 'label': '\$100 - \$200'},
      {'min': 200, 'max': null, 'label': 'Más de \$200'},
    ];
  }

  /// Formatear precio para mostrar
  static String formatPrice(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }

  /// Obtener información de un vino con datos adicionales para mostrar
  static Future<Map<String, dynamic>?> getWineDisplayInfo(String wineId) async {
    try {
      final wine = await getWineById(wineId);
      if (wine == null) {
        // Crear un vino por defecto si no se encuentra
        final defaultWine = Wine(
          id: '',
          name: 'Vino no encontrado',
          description: 'Error al cargar vino',
          price: 0.0,
          stockQuantity: 0,
          category: '',
          variety: '',
          region: '',
          country: '',
          year: null,
          winery: '',
          alcoholContent: null,
          rating: null,
          sku: '',
          barcode: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        return {
          'wine': defaultWine,
          'formatted_price': formatPrice(defaultWine.price),
          'age': null,
          'in_stock': false,
          'stock_status': 'out',
        };
      }

      return {
        'wine': wine,
        'formatted_price': formatPrice(wine.price),
        'age': wine.year != null ? DateTime.now().year - wine.year! : null,
        'in_stock': wine.stockQuantity > 0,
        'stock_status': wine.stockQuantity > 10 ? 'high' : wine.stockQuantity > 0 ? 'low' : 'out',
      };
    } catch (e) {
      print('🍷 WineService.getWineDisplayInfo - Error: $e');
      // Devolver información por defecto en caso de error
      final defaultWine = Wine(
        id: '',
        name: 'Error al cargar vino',
        description: 'Error al cargar vino',
        price: 0.0,
        stockQuantity: 0,
        category: '',
        variety: '',
        region: '',
        country: '',
        year: null,
        winery: '',
        alcoholContent: null,
        rating: null,
        sku: '',
        barcode: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      return {
        'wine': defaultWine,
        'formatted_price': formatPrice(defaultWine.price),
        'age': null,
        'in_stock': false,
        'stock_status': 'out',
      };
    }
  }
} 