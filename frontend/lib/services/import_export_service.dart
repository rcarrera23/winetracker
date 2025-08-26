import 'dart:convert';
import 'dart:html' as html;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';

class ImportExportService {
  /// Importar productos desde archivo CSV
  static Future<Map<String, dynamic>> importFromCSV() async {
    try {
      print('📥 ImportExportService.importFromCSV - Iniciando importación CSV');
      
      // Seleccionar archivo
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result == null) {
        return {
          'success': false,
          'message': 'No se seleccionó ningún archivo',
          'data': null,
        };
      }

      final file = result.files.first;
      print('📥 ImportExportService.importFromCSV - Archivo seleccionado: ${file.name}');

      // Leer contenido del archivo
      final bytes = file.bytes;
      if (bytes == null) {
        return {
          'success': false,
          'message': 'No se pudo leer el archivo',
          'data': null,
        };
      }

      final content = utf8.decode(bytes);
      print('📥 ImportExportService.importFromCSV - Contenido leído: ${content.length} caracteres');

      // Parsear CSV
      final products = _parseCSV(content);
      print('📥 ImportExportService.importFromCSV - Productos parseados: ${products.length}');

      // Guardar en el backend
      final saveResult = await _saveProductsToBackend(products);
      
      return {
        'success': saveResult['success'],
        'message': saveResult['message'],
        'data': saveResult['data'],
      };
    } catch (e) {
      print('📥 ImportExportService.importFromCSV - Error: $e');
      return {
        'success': false,
        'message': 'Error al importar: $e',
        'data': null,
      };
    }
  }

  /// Importar productos desde archivo JSON
  static Future<Map<String, dynamic>> importFromJSON() async {
    try {
      print('📥 ImportExportService.importFromJSON - Iniciando importación JSON');
      
      // Seleccionar archivo
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null) {
        return {
          'success': false,
          'message': 'No se seleccionó ningún archivo',
          'data': null,
        };
      }

      final file = result.files.first;
      print('📥 ImportExportService.importFromJSON - Archivo seleccionado: ${file.name}');

      // Leer contenido del archivo
      final bytes = file.bytes;
      if (bytes == null) {
        return {
          'success': false,
          'message': 'No se pudo leer el archivo',
          'data': null,
        };
      }

      final content = utf8.decode(bytes);
      print('📥 ImportExportService.importFromJSON - Contenido leído: ${content.length} caracteres');

      // Parsear JSON
      final jsonData = jsonDecode(content);
      List<Map<String, dynamic>> products = [];

      if (jsonData is List) {
        products = List<Map<String, dynamic>>.from(jsonData);
      } else if (jsonData is Map && jsonData['products'] != null) {
        products = List<Map<String, dynamic>>.from(jsonData['products']);
      } else {
        return {
          'success': false,
          'message': 'Formato JSON inválido',
          'data': null,
        };
      }

      print('📥 ImportExportService.importFromJSON - Productos parseados: ${products.length}');

      // Guardar en el backend
      final saveResult = await _saveProductsToBackend(products);
      
      return {
        'success': saveResult['success'],
        'message': saveResult['message'],
        'data': saveResult['data'],
      };
    } catch (e) {
      print('📥 ImportExportService.importFromJSON - Error: $e');
      return {
        'success': false,
        'message': 'Error al importar: $e',
        'data': null,
      };
    }
  }

  /// Exportar productos a archivo CSV
  static Future<bool> exportToCSV(List<Map<String, dynamic>> products) async {
    try {
      print('📤 ImportExportService.exportToCSV - Iniciando exportación CSV');
      
      if (products.isEmpty) {
        print('📤 ImportExportService.exportToCSV - No hay productos para exportar');
        return false;
      }

      // Crear contenido CSV
      final csvContent = _createCSV(products);
      print('📤 ImportExportService.exportToCSV - CSV creado: ${csvContent.length} caracteres');

      // Descargar archivo
      final blob = html.Blob([csvContent], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'productos_exportados.csv')
        ..click();
      html.Url.revokeObjectUrl(url);

      print('📤 ImportExportService.exportToCSV - Archivo descargado exitosamente');
      return true;
    } catch (e) {
      print('📤 ImportExportService.exportToCSV - Error: $e');
      return false;
    }
  }

  /// Exportar productos a archivo JSON
  static Future<bool> exportToJSON(List<Map<String, dynamic>> products) async {
    try {
      print('📤 ImportExportService.exportToJSON - Iniciando exportación JSON');
      
      if (products.isEmpty) {
        print('📤 ImportExportService.exportToJSON - No hay productos para exportar');
        return false;
      }

      // Crear contenido JSON
      final jsonData = {
        'export_date': DateTime.now().toIso8601String(),
        'total_products': products.length,
        'products': products,
      };

      final jsonContent = jsonEncode(jsonData);
      print('📤 ImportExportService.exportToJSON - JSON creado: ${jsonContent.length} caracteres');

      // Descargar archivo
      final blob = html.Blob([jsonContent], 'application/json');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'productos_exportados.json')
        ..click();
      html.Url.revokeObjectUrl(url);

      print('📤 ImportExportService.exportToJSON - Archivo descargado exitosamente');
      return true;
    } catch (e) {
      print('📤 ImportExportService.exportToJSON - Error: $e');
      return false;
    }
  }

  /// Guardar productos importados en el backend
  static Future<Map<String, dynamic>> _saveProductsToBackend(List<Map<String, dynamic>> products) async {
    try {
      print('💾 ImportExportService._saveProductsToBackend - Guardando ${products.length} productos en el backend');
      
      int successCount = 0;
      int errorCount = 0;
      List<String> errors = [];

      for (int i = 0; i < products.length; i++) {
        try {
          final product = products[i];
          print('💾 ImportExportService._saveProductsToBackend - Guardando producto ${i + 1}/${products.length}: ${product['name']}');
          
          // Mapear campos del CSV/JSON a los del backend
          final productData = {
            'name': product['name'] ?? '',
            'description': product['description'] ?? '',
            'price': double.tryParse(product['price']?.toString() ?? '0') ?? 0.0,
            'stock_quantity': int.tryParse(product['stock_quantity']?.toString() ?? '0') ?? 0,
            'category_id': 'aaa30ccc-76b5-41d8-b270-71b7a4175ebe', // ID de categoría "Tintos" por defecto
            'vintage': int.tryParse(product['vintage']?.toString() ?? '0') ?? 0,
            'country': product['country'] ?? '',
            'region': product['region'] ?? '',
            'winery': product['winery'] ?? '',
            'grape_variety': product['grape_variety'] ?? '',
            'alcohol_content': double.tryParse(product['alcohol_content']?.toString().replaceAll('%', '') ?? '0') ?? 0.0,
            'image_url': product['image_url'] ?? '',
          };

          // Enviar al backend
          final response = await ApiService.post('/wines/', body: productData);
          
          if (response != null && response['success'] != false) {
            successCount++;
            print('💾 ImportExportService._saveProductsToBackend - ✅ Producto ${i + 1} guardado exitosamente');
          } else {
            errorCount++;
            final errorMsg = 'Producto ${i + 1}: ${response?['message'] ?? 'Error desconocido'}';
            errors.add(errorMsg);
            print('💾 ImportExportService._saveProductsToBackend - ❌ Error guardando producto ${i + 1}: $errorMsg');
          }
        } catch (e) {
          errorCount++;
          final errorMsg = 'Producto ${i + 1}: $e';
          errors.add(errorMsg);
          print('💾 ImportExportService._saveProductsToBackend - ❌ Excepción guardando producto ${i + 1}: $e');
        }
      }

      print('💾 ImportExportService._saveProductsToBackend - Resumen: $successCount exitosos, $errorCount errores');
      
      return {
        'success': errorCount == 0,
        'message': 'Se guardaron $successCount productos exitosamente${errorCount > 0 ? ', $errorCount con errores' : ''}',
        'data': {
          'total': products.length,
          'successful': successCount,
          'errors': errorCount,
          'error_details': errors,
        },
      };
    } catch (e) {
      print('💾 ImportExportService._saveProductsToBackend - Error general: $e');
      return {
        'success': false,
        'message': 'Error al guardar productos: $e',
        'data': null,
      };
    }
  }

  /// Parsear contenido CSV
  static List<Map<String, dynamic>> _parseCSV(String content) {
    final lines = content.split('\n');
    if (lines.length < 2) return [];

    // Obtener headers
    final headers = lines[0].split(',').map((h) => h.trim().replaceAll('"', '')).toList();
    print('📥 ImportExportService._parseCSV - Headers: $headers');

    final products = <Map<String, dynamic>>[];

    // Parsear cada línea
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final values = _parseCSVLine(line);
      if (values.length == headers.length) {
        final product = <String, dynamic>{};
        for (int j = 0; j < headers.length; j++) {
          product[headers[j]] = values[j].trim();
        }
        products.add(product);
      }
    }

    return products;
  }

  /// Parsear línea CSV considerando comas dentro de comillas
  static List<String> _parseCSVLine(String line) {
    final result = <String>[];
    String current = '';
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        result.add(current);
        current = '';
      } else {
        current += char;
      }
    }
    
    result.add(current);
    return result;
  }

  /// Crear contenido CSV
  static String _createCSV(List<Map<String, dynamic>> products) {
    if (products.isEmpty) return '';

    // Obtener headers del primer producto
    final headers = products.first.keys.toList();
    
    // Crear línea de headers
    final csvLines = [headers.map((h) => '"$h"').join(',')];
    
    // Crear líneas de datos
    for (final product in products) {
      final values = headers.map((header) {
        final value = product[header]?.toString() ?? '';
        return '"${value.replaceAll('"', '""')}"';
      }).toList();
      csvLines.add(values.join(','));
    }
    
    return csvLines.join('\n');
  }

  /// Mostrar diálogo de selección de tipo de importación
  static Future<String?> showImportTypeDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Seleccionar tipo de archivo'),
          content: const Text('¿Qué tipo de archivo quieres importar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('csv'),
              child: const Text('CSV'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('json'),
              child: const Text('JSON'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  /// Mostrar diálogo de selección de tipo de exportación
  static Future<String?> showExportTypeDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Seleccionar formato de exportación'),
          content: const Text('¿En qué formato quieres exportar los productos?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('csv'),
              child: const Text('CSV'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('json'),
              child: const Text('JSON'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }
} 