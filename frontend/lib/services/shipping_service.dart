import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class ShippingService {
  static String get baseUrl => '${ApiConfig.baseUrl}/shipping';

  /// Calcular costo de envío
  static Future<Map<String, dynamic>?> calculateShipping({
    required Map<String, dynamic> originAddress,
    required Map<String, dynamic> destinationAddress,
    required List<Map<String, dynamic>> items,
    String? method,
  }) async {
    try {
      print('🚚 ShippingService.calculateShipping - Calculando envío');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final body = {
        'origin_address': originAddress,
        'destination_address': destinationAddress,
        'items': items,
      };

      if (method != null) {
        body['method'] = method;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/calculate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🚚 ShippingService.calculateShipping - Cálculo exitoso');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error calculando envío');
      }
    } catch (e) {
      print('❌ ShippingService.calculateShipping - Error: $e');
      return {
        'success': false,
        'error': 'Error calculando envío: $e'
      };
    }
  }

  /// Obtener métodos de envío disponibles
  static Future<List<Map<String, dynamic>>> getShippingMethods() async {
    try {
      print('🚚 ShippingService.getShippingMethods - Obteniendo métodos');
      
      final response = await http.get(
        Uri.parse('$baseUrl/methods'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> methods = data['methods'] ?? [];
        print('🚚 ShippingService.getShippingMethods - ${methods.length} métodos obtenidos');
        return methods.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ShippingService.getShippingMethods - Error: $e');
      return [];
    }
  }

  /// Rastrear un envío por número de tracking
  static Future<Map<String, dynamic>?> trackShipment(String trackingNumber) async {
    try {
      print('📦 ShippingService.trackShipment - Rastreando: $trackingNumber');
      
      final response = await http.get(
        Uri.parse('$baseUrl/tracking/$trackingNumber'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 ShippingService.trackShipment - Información obtenida');
        return data;
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'error': 'Número de tracking no encontrado'
        };
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ShippingService.trackShipment - Error: $e');
      return {
        'success': false,
        'error': 'Error rastreando envío: $e'
      };
    }
  }

  /// Obtener envíos de un pedido
  static Future<List<Map<String, dynamic>>> getOrderShipments(String orderId) async {
    try {
      print('📦 ShippingService.getOrderShipments - Obteniendo envíos del pedido: $orderId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/shipments/order/$orderId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('📦 ShippingService.getOrderShipments - ${data.length} envíos obtenidos');
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ShippingService.getOrderShipments - Error: $e');
      return [];
    }
  }

  /// Crear un envío para un pedido (admin)
  static Future<Map<String, dynamic>?> createShipment({
    required String orderId,
    required String method,
    required String carrier,
    required Map<String, dynamic> originAddress,
    required Map<String, dynamic> destinationAddress,
    Map<String, dynamic>? trackingInfo,
  }) async {
    try {
      print('📦 ShippingService.createShipment - Creando envío para pedido: $orderId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final body = {
        'order_id': orderId,
        'method': method,
        'carrier': carrier,
        'origin_address': originAddress,
        'destination_address': destinationAddress,
      };

      if (trackingInfo != null) {
        body['tracking_info'] = trackingInfo;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/shipments/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 ShippingService.createShipment - Envío creado exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error creando envío');
      }
    } catch (e) {
      print('❌ ShippingService.createShipment - Error: $e');
      return {
        'success': false,
        'error': 'Error creando envío: $e'
      };
    }
  }

  /// Actualizar estado de envío (admin)
  static Future<Map<String, dynamic>?> updateShipmentStatus({
    required String shipmentId,
    required String status,
    List<Map<String, dynamic>>? trackingEvents,
  }) async {
    try {
      print('📦 ShippingService.updateShipmentStatus - Actualizando envío: $shipmentId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final body = <String, dynamic>{
        'status': status,
      };

      if (trackingEvents != null) {
        body['tracking_events'] = trackingEvents;
      }

      final response = await http.put(
        Uri.parse('$baseUrl/shipments/$shipmentId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 ShippingService.updateShipmentStatus - Estado actualizado');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error actualizando estado');
      }
    } catch (e) {
      print('❌ ShippingService.updateShipmentStatus - Error: $e');
      return {
        'success': false,
        'error': 'Error actualizando estado: $e'
      };
    }
  }

  /// Obtener estados de envío disponibles
  static Future<List<Map<String, dynamic>>> getShippingStatuses() async {
    try {
      print('🚚 ShippingService.getShippingStatuses - Obteniendo estados');
      
      final response = await http.get(
        Uri.parse('$baseUrl/statuses'),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> statuses = data['statuses'] ?? [];
        print('🚚 ShippingService.getShippingStatuses - ${statuses.length} estados obtenidos');
        return statuses.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ ShippingService.getShippingStatuses - Error: $e');
      return [];
    }
  }

  /// Calcular tiempo estimado de entrega
  static Map<String, dynamic> calculateEstimatedDelivery({
    required String method,
    required String originCountry,
    required String destinationCountry,
  }) {
    try {
      int businessDays = 0;
      
      // Lógica simple para calcular días estimados
      switch (method) {
        case 'same_day':
          businessDays = 0;
          break;
        case 'express':
          businessDays = originCountry == destinationCountry ? 2 : 3;
          break;
        case 'standard':
          businessDays = originCountry == destinationCountry ? 5 : 7;
          break;
        case 'premium':
          businessDays = originCountry == destinationCountry ? 3 : 5;
          break;
        default:
          businessDays = 5;
      }

      final now = DateTime.now();
      final estimatedDate = now.add(Duration(days: businessDays));

      return {
        'success': true,
        'business_days': businessDays,
        'estimated_date': estimatedDate.toIso8601String(),
        'estimated_date_formatted': '${estimatedDate.day}/${estimatedDate.month}/${estimatedDate.year}',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Error calculando tiempo estimado: $e'
      };
    }
  }
}