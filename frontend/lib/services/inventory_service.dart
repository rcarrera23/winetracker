import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class InventoryService {
  static String get baseUrl => '${ApiConfig.baseUrl}/inventory';

  /// Obtener vista general del inventario
  static Future<Map<String, dynamic>> getInventoryOverview() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/overview'),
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
      print('❌ Error en getInventoryOverview: $e');
      rethrow;
    }
  }

  /// Obtener alertas de stock bajo
  static Future<Map<String, dynamic>> getLowStockAlerts({int threshold = 10}) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/low-stock-alerts?threshold=$threshold'),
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
      print('❌ Error en getLowStockAlerts: $e');
      rethrow;
    }
  }

  /// Obtener rotación de inventario
  static Future<Map<String, dynamic>> getInventoryTurnover({int periodDays = 30}) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/inventory-turnover?period_days=$periodDays'),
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
      print('❌ Error en getInventoryTurnover: $e');
      rethrow;
    }
  }

  /// Obtener movimientos de stock
  static Future<Map<String, dynamic>> getStockMovements({
    String? wineId,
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

      if (wineId != null) queryParams['wine_id'] = wineId;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String().split('T')[0];

      final uri = Uri.parse('$baseUrl/stock-movements').replace(queryParameters: queryParams);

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
      print('❌ Error en getStockMovements: $e');
      rethrow;
    }
  }

  /// Ajustar stock de un producto
  static Future<Map<String, dynamic>> adjustStock({
    required String wineId,
    required int quantityChange,
    required String movementType,
    required String reason,
    String? referenceId,
    String? notes,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/adjust-stock'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'wine_id': wineId,
          'quantity_change': quantityChange,
          'movement_type': movementType,
          'reason': reason,
          'reference_id': referenceId,
          'notes': notes,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['detail'] ?? 'Error desconocido');
      }
    } catch (e) {
      print('❌ Error en adjustStock: $e');
      rethrow;
    }
  }

  /// Crear movimiento de stock por venta
  static Future<Map<String, dynamic>> createSaleMovement({
    required String wineId,
    required int quantitySold,
    required String orderId,
    String? notes,
  }) async {
    return adjustStock(
      wineId: wineId,
      quantityChange: -quantitySold, // Negativo porque es una venta
      movementType: 'sale',
      reason: 'Venta de producto',
      referenceId: orderId,
      notes: notes,
    );
  }

  /// Crear movimiento de stock por compra
  static Future<Map<String, dynamic>> createPurchaseMovement({
    required String wineId,
    required int quantityPurchased,
    required String purchaseOrderId,
    String? notes,
  }) async {
    return adjustStock(
      wineId: wineId,
      quantityChange: quantityPurchased, // Positivo porque es una compra
      movementType: 'purchase',
      reason: 'Compra de producto',
      referenceId: purchaseOrderId,
      notes: notes,
    );
  }

  /// Crear movimiento de stock por ajuste manual
  static Future<Map<String, dynamic>> createAdjustmentMovement({
    required String wineId,
    required int quantityChange,
    required String reason,
    String? notes,
  }) async {
    return adjustStock(
      wineId: wineId,
      quantityChange: quantityChange,
      movementType: 'adjustment',
      reason: reason,
      notes: notes,
    );
  }

  /// Crear movimiento de stock por devolución
  static Future<Map<String, dynamic>> createReturnMovement({
    required String wineId,
    required int quantityReturned,
    required String orderId,
    String? notes,
  }) async {
    return adjustStock(
      wineId: wineId,
      quantityChange: quantityReturned, // Positivo porque es una devolución
      movementType: 'return',
      reason: 'Devolución de producto',
      referenceId: orderId,
      notes: notes,
    );
  }

  /// Crear movimiento de stock por daño
  static Future<Map<String, dynamic>> createDamageMovement({
    required String wineId,
    required int quantityDamaged,
    required String reason,
    String? notes,
  }) async {
    return adjustStock(
      wineId: wineId,
      quantityChange: -quantityDamaged, // Negativo porque se pierde stock
      movementType: 'damage',
      reason: reason,
      notes: notes,
    );
  }

  /// Crear movimiento de stock por transferencia
  static Future<Map<String, dynamic>> createTransferMovement({
    required String wineId,
    required int quantityTransferred,
    required String fromLocation,
    required String toLocation,
    String? notes,
  }) async {
    return adjustStock(
      wineId: wineId,
      quantityChange: quantityTransferred,
      movementType: 'transfer',
      reason: 'Transferencia de $fromLocation a $toLocation',
      notes: notes,
    );
  }

  /// Obtener estadísticas de inventario para un período específico
  static Future<Map<String, dynamic>> getInventoryStats({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      // Obtener movimientos del período
      final movements = await getStockMovements(
        startDate: startDate,
        endDate: endDate,
        limit: 1000, // Obtener todos los movimientos del período
      );

      // Calcular estadísticas
      final movementsList = movements['movements'] as List;
      int totalMovements = movementsList.length;
      int salesMovements = 0;
      int purchaseMovements = 0;
      int adjustmentMovements = 0;
      int returnMovements = 0;
      int damageMovements = 0;
      int transferMovements = 0;

      for (var movement in movementsList) {
        switch (movement['movement_type']) {
          case 'sale':
            salesMovements++;
            break;
          case 'purchase':
            purchaseMovements++;
            break;
          case 'adjustment':
            adjustmentMovements++;
            break;
          case 'return':
            returnMovements++;
            break;
          case 'damage':
            damageMovements++;
            break;
          case 'transfer':
            transferMovements++;
            break;
        }
      }

      return {
        'success': true,
        'period': {
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
        },
        'statistics': {
          'total_movements': totalMovements,
          'sales_movements': salesMovements,
          'purchase_movements': purchaseMovements,
          'adjustment_movements': adjustmentMovements,
          'return_movements': returnMovements,
          'damage_movements': damageMovements,
          'transfer_movements': transferMovements,
        },
        'movements': movementsList,
      };
    } catch (e) {
      print('❌ Error en getInventoryStats: $e');
      rethrow;
    }
  }

  /// Exportar datos de inventario
  static Future<String> exportInventoryData({
    required String format,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('No se pudo obtener token de autenticación');
      }

      // Por ahora solo retornamos un mensaje de éxito
      // En el futuro se implementaría la exportación real
      return 'Datos de inventario exportados exitosamente en formato $format';
    } catch (e) {
      print('❌ Error en exportInventoryData: $e');
      rethrow;
    }
  }
} 