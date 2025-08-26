import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class BulkImportExportService {
  static String get baseUrl => '${ApiConfig.baseUrl}/wines';

  /// Importar productos desde archivo CSV
  static Future<Map<String, dynamic>> importProductsFromCSV(File csvFile) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/bulk-import'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('file', csvFile.path),
      );

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        final errorData = jsonDecode(responseData);
        throw Exception(errorData['detail'] ?? 'Error en la importación');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Exportar productos a archivo CSV
  static Future<File> exportProductsToCSV({
    String? category,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      // Construir query parameters
      final queryParams = <String, String>{};
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (minPrice != null) {
        queryParams['min_price'] = minPrice.toString();
      }
      if (maxPrice != null) {
        queryParams['max_price'] = maxPrice.toString();
      }
      if (inStock != null) {
        queryParams['in_stock'] = inStock.toString();
      }

      final uri = Uri.parse('$baseUrl/export').replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'text/csv',
        },
      );

      if (response.statusCode == 200) {
        // Crear archivo temporal
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/productos_export_${DateTime.now().millisecondsSinceEpoch}.csv');
        await tempFile.writeAsBytes(response.bodyBytes);
        return tempFile;
      } else {
        throw Exception('Error en la exportación');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Obtener template de CSV para importación
  static Future<File> getCSVTemplate() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/import-template'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'text/csv',
        },
      );

      if (response.statusCode == 200) {
        // Crear archivo temporal
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/template_importacion.csv');
        await tempFile.writeAsBytes(response.bodyBytes);
        return tempFile;
      } else {
        throw Exception('Error obteniendo template');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Validar archivo CSV antes de importar
  static Future<Map<String, dynamic>> validateCSV(File csvFile) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/validate-import'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('file', csvFile.path),
      );

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        final errorData = jsonDecode(responseData);
        throw Exception(errorData['detail'] ?? 'Error en la validación');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Obtener historial de importaciones
  static Future<Map<String, dynamic>> getImportHistory({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/wines/import-history?page=$page&limit=$limit'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['detail'] ?? 'Error obteniendo historial');
      }
    } catch (e) {
      rethrow;
    }
  }
}

/// Clase para manejar la estructura de datos CSV
class CSVProductData {
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final String? vintage;
  final String? region;
  final String? winery;
  final double? alcoholContent;
  final String? imageUrl;

  CSVProductData({
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    this.vintage,
    this.region,
    this.winery,
    this.alcoholContent,
    this.imageUrl,
  });

  /// Crear desde mapa (desde CSV)
  factory CSVProductData.fromMap(Map<String, dynamic> map) {
    return CSVProductData(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: double.tryParse(map['price']?.toString() ?? '0') ?? 0.0,
      stock: int.tryParse(map['stock']?.toString() ?? '0') ?? 0,
      category: map['category'] ?? '',
      vintage: map['vintage'],
      region: map['region'],
      winery: map['winery'],
      alcoholContent: double.tryParse(map['alcohol_content']?.toString() ?? ''),
      imageUrl: map['image_url'],
    );
  }

  /// Convertir a mapa (para CSV)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price.toString(),
      'stock': stock.toString(),
      'category': category,
      'vintage': vintage ?? '',
      'region': region ?? '',
      'winery': winery ?? '',
      'alcohol_content': alcoholContent?.toString() ?? '',
      'image_url': imageUrl ?? '',
    };
  }

  /// Validar datos del producto
  List<String> validate() {
    final errors = <String>[];
    
    if (name.trim().isEmpty) {
      errors.add('El nombre es obligatorio');
    }
    
    if (description.trim().isEmpty) {
      errors.add('La descripción es obligatoria');
    }
    
    if (price <= 0) {
      errors.add('El precio debe ser mayor a 0');
    }
    
    if (stock < 0) {
      errors.add('El stock no puede ser negativo');
    }
    
    if (category.trim().isEmpty) {
      errors.add('La categoría es obligatoria');
    }
    
    if (vintage != null && vintage!.isNotEmpty) {
      final year = int.tryParse(vintage!);
      if (year == null || year < 1900 || year > DateTime.now().year + 1) {
        errors.add('El año de cosecha no es válido');
      }
    }
    
    if (alcoholContent != null && (alcoholContent! < 0 || alcoholContent! > 100)) {
      errors.add('El contenido de alcohol debe estar entre 0 y 100%');
    }
    
    return errors;
  }
} 