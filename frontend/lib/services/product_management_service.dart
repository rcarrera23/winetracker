import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';
import 'api_service.dart';

class ProductManagementService {
  static String get baseUrl => '${ApiConfig.baseUrl}/wines';

  /// Obtener lista de productos con paginación y filtros
  static Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      // Construir query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (minPrice != null) {
        queryParams['min_price'] = minPrice.toString();
      }
      if (maxPrice != null) {
        queryParams['max_price'] = maxPrice.toString();
      }
      if (sortBy != null && sortBy.isNotEmpty) {
        queryParams['sort_by'] = sortBy;
      }
      if (sortOrder != null && sortOrder.isNotEmpty) {
        queryParams['sort_order'] = sortOrder;
      }

      final response = await ApiService.get('/wines/', queryParams: queryParams);
      
      print('🏭 ProductManagementService.getProducts - Response: $response');
      print('🏭 ProductManagementService.getProducts - Tipo: ${response.runtimeType}');
      print('🏭 ProductManagementService.getProducts - Es null: ${response == null}');
      print('🏭 ProductManagementService.getProducts - Es lista vacía: ${response == []}');
      print('🏭 ProductManagementService.getProducts - Es Map: ${response is Map<String, dynamic>}');
      
      if (response != null && response != [] && response is Map<String, dynamic>) {
        print('🏭 ProductManagementService.getProducts - ✅ Respuesta válida, devolviendo');
        return response;
      } else {
        print('🏭 ProductManagementService.getProducts - ❌ Respuesta inválida, lanzando excepción');
        throw Exception('Respuesta inválida del servidor');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Obtener un producto específico por ID
  static Future<Map<String, dynamic>> getProduct(String productId) async {
    try {
      final response = await ApiService.get('/wines/$productId/');
      
      if (response != null && response != [] && response is Map<String, dynamic>) {
        return response;
      } else {
        throw Exception('Respuesta inválida del servidor');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Crear un nuevo producto
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required String category,
    String? vintage,
    String? region,
    String? country,
    String? grapeVariety,
    String? imageUrl,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final productData = {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category': category,
        'vintage': vintage,
        'region': region,
        'country': country,
        'grape_variety': grapeVariety,
        'image_url': imageUrl,
      };

      final response = await ApiService.post('/wines/', body: productData);
      return response ?? {};
    } catch (e) {
      rethrow;
    }
  }

  /// Actualizar un producto existente
  static Future<Map<String, dynamic>> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    String? vintage,
    String? region,
    String? country,
    String? grapeVariety,
    String? imageUrl,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (description != null) updateData['description'] = description;
      if (price != null) updateData['price'] = price;
      if (stock != null) updateData['stock'] = stock;
      if (category != null) updateData['category'] = category;
      if (vintage != null) updateData['vintage'] = vintage;
      if (region != null) updateData['region'] = region;
      if (country != null) updateData['country'] = country;
      if (grapeVariety != null) updateData['grape_variety'] = grapeVariety;
      if (imageUrl != null) updateData['image_url'] = imageUrl;

      final response = await ApiService.put('/wines/$productId/', body: updateData);
      return response ?? {};
    } catch (e) {
      rethrow;
    }
  }

  /// Eliminar un producto
  static Future<Map<String, dynamic>> deleteProduct(String productId) async {
    try {
      final response = await ApiService.delete('/wines/$productId/');
      return response ?? {};
    } catch (e) {
      rethrow;
    }
  }

  /// Obtener historial de stock
  static Future<Map<String, dynamic>> getStockHistory({
    String? productId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (productId != null) {
        queryParams['product_id'] = productId;
      }
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/inventory/stock-history')
          .replace(queryParameters: queryParams);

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
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['detail'] ?? 'Error desconocido');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Subir imagen del producto
  static Future<String> _uploadImage(File imageFile, String token) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/upload/image'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseData);
        return jsonResponse['image_url'];
      } else {
        throw Exception('Error subiendo imagen');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Ajustar stock de un producto
  static Future<Map<String, dynamic>> adjustStock({
    required String productId,
    required int quantity,
    required String reason,
    String? notes,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final stockData = {
        'quantity': quantity,
        'reason': reason,
        'notes': notes,
      };

      final response = await ApiService.post('/inventory/adjust-stock/$productId', body: stockData);
      return response ?? {};
    } catch (e) {
      rethrow;
    }
  }

  /// Obtener categorías disponibles
  static Future<List<String>> getCategories() async {
    try {
      print('🏭 ProductManagementService.getCategories - Obteniendo categorías');
      
      final response = await ApiService.get('/wines/categories/');
      
      print('🏭 ProductManagementService.getCategories - Response: $response');
      print('🏭 ProductManagementService.getCategories - Tipo: ${response.runtimeType}');
      
      if (response != null && response is Map<String, dynamic>) {
        // Con el hardcodeo, ahora recibimos {'data': [], 'count': 0}
        if (response['data'] != null) {
          final categories = List<String>.from(response['data']);
          print('🏭 ProductManagementService.getCategories - Categorías encontradas: ${categories.length}');
          return categories;
        }
      }
      
      print('🏭 ProductManagementService.getCategories - No se encontraron categorías');
      return <String>[];
    } catch (e) {
      print('🏭 ProductManagementService.getCategories - Error: $e');
      return <String>[];
    }
  }
} 