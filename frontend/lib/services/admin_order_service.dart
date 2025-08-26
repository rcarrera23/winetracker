import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/wine.dart';
import '../models/order.dart';
import '../models/user.dart';
import 'api_service.dart';

class AdminOrderService {
  static String get baseUrl => ApiConfig.baseUrl;

  // Obtener todas las órdenes con paginación
  static Future<Map<String, dynamic>> getOrders({
    int page = 1,
    int limit = 20,
    String? status,
    String? searchQuery,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }

      final response = await ApiService.get(
        '/orders/',
        queryParams: queryParams,
      );

      if (response != null && response is Map<String, dynamic>) {
        return response;
      }

      return {'orders': [], 'total': 0, 'page': page, 'limit': limit};
    } catch (e) {
      print('❌ AdminOrderService.getOrders - Error: $e');
      return {'orders': [], 'total': 0, 'page': page, 'limit': limit, 'error': e.toString()};
    }
  }

  // Obtener una orden específica por ID
  static Future<Map<String, dynamic>?> getOrderById(String orderId) async {
    try {
      final response = await ApiService.get('/orders/$orderId/');
      return response;
    } catch (e) {
      print('❌ AdminOrderService.getOrderById - Error: $e');
      return null;
    }
  }

  // Crear una nueva orden como admin
  static Future<Map<String, dynamic>> createOrder({
    required String customerId,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    String? notes,
    String status = 'pending',
    bool isGuestCustomer = false,
    String? guestCustomerName,
    String? guestCustomerEmail,
  }) async {
    try {
      final orderData = {
        'customer_id': customerId,
        'items': items,
        'total_amount': totalAmount,
        'status': status,
        'notes': notes ?? '',
        'created_by_admin': true,
        'is_guest_customer': isGuestCustomer,
        'guest_customer_name': guestCustomerName,
        'guest_customer_email': guestCustomerEmail,
      };

      final response = await ApiService.post('/orders/', body: orderData);
      
      if (response != null && response is Map<String, dynamic>) {
        return response;
      }

      return {'error': 'Error al crear la orden'};
    } catch (e) {
      print('❌ AdminOrderService.createOrder - Error: $e');
      return {'error': e.toString()};
    }
  }

  // Actualizar el estado de una orden
  static Future<Map<String, dynamic>> updateOrderStatus({
    required String orderId,
    required String newStatus,
    String? notes,
  }) async {
    try {
      final updateData = {
        'status': newStatus,
        'notes': notes ?? '',
        'updated_by_admin': true,
      };

      final response = await ApiService.put('/orders/$orderId/', body: updateData);
      
      if (response != null && response is Map<String, dynamic>) {
        return response;
      }

      return {'error': 'Error al actualizar la orden'};
    } catch (e) {
      print('❌ AdminOrderService.updateOrderStatus - Error: $e');
      return {'error': e.toString()};
    }
  }

  // Eliminar una orden (solo si está en estado 'pending')
  static Future<Map<String, dynamic>> deleteOrder(String orderId) async {
    try {
      final response = await ApiService.delete('/orders/$orderId/');
      
      if (response != null && response is Map<String, dynamic>) {
        return response;
      }

      return {'error': 'Error al eliminar la orden'};
    } catch (e) {
      print('❌ AdminOrderService.deleteOrder - Error: $e');
      return {'error': e.toString()};
    }
  }

  // Obtener estadísticas de órdenes
  static Future<Map<String, dynamic>> getOrderStats() async {
    try {
      final response = await ApiService.get('/orders/stats/');
      
      if (response != null && response is Map<String, dynamic>) {
        return response;
      }

      return {
        'total_orders': 0,
        'pending_orders': 0,
        'completed_orders': 0,
        'cancelled_orders': 0,
        'total_revenue': 0.0,
      };
    } catch (e) {
      print('❌ AdminOrderService.getOrderStats - Error: $e');
      return {
        'total_orders': 0,
        'pending_orders': 0,
        'completed_orders': 0,
        'cancelled_orders': 0,
        'total_revenue': 0.0,
        'error': e.toString(),
      };
    }
  }

  // Obtener clientes registrados para crear órdenes
  static Future<List<User>> getCustomers() async {
    try {
      final response = await ApiService.get('/users/customers/');
      
      if (response != null && response is Map<String, dynamic>) {
        final customersData = response['customers'] as List<dynamic>? ?? [];
        return customersData.map((customer) => User.fromJson(customer)).toList();
      }

      return [];
    } catch (e) {
      print('❌ AdminOrderService.getCustomers - Error: $e');
      return [];
    }
  }

  // Crear un cliente invitado temporal
  static Future<Map<String, dynamic>> createGuestCustomer({
    required String name,
    required String email,
    String? phone,
  }) async {
    try {
      final guestData = {
        'name': name,
        'email': email,
        'phone': phone,
        'is_guest': true,
        'role': 'guest',
      };

      final response = await ApiService.post('/users/guest/', body: guestData);
      
      if (response != null && response is Map<String, dynamic>) {
        return response;
      }

      return {'error': 'Error al crear cliente invitado'};
    } catch (e) {
      print('❌ AdminOrderService.createGuestCustomer - Error: $e');
      return {'error': e.toString()};
    }
  }

  // Obtener productos disponibles para agregar a la orden
  static Future<List<Wine>> getAvailableProducts() async {
    try {
      final response = await ApiService.get('/wines/');
      
      if (response != null && response is Map<String, dynamic>) {
        final winesData = response['wines'] as List<dynamic>? ?? [];
        return winesData.map((wine) => Wine.fromJson(wine)).toList();
      }

      return [];
    } catch (e) {
      print('❌ AdminOrderService.getAvailableProducts - Error: $e');
      return [];
    }
  }

  // Calcular total de la orden
  static double calculateOrderTotal(List<Map<String, dynamic>> items) {
    double total = 0.0;
    for (final item in items) {
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
      total += price * quantity;
    }
    return total;
  }

  // Validar items de la orden
  static Map<String, dynamic> validateOrderItems(List<Map<String, dynamic>> items) {
    final errors = <String>[];
    
    if (items.isEmpty) {
      errors.add('La orden debe tener al menos un producto');
    }

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      
      if (item['wine_id'] == null || item['wine_id'].toString().isEmpty) {
        errors.add('Producto ${i + 1}: ID de vino requerido');
      }
      
      if (item['quantity'] == null || (item['quantity'] as num) <= 0) {
        errors.add('Producto ${i + 1}: Cantidad debe ser mayor a 0');
      }
      
      if (item['price'] == null || (item['price'] as num) <= 0) {
        errors.add('Producto ${i + 1}: Precio debe ser mayor a 0');
      }
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }
} 