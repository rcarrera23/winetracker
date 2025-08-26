import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class DiscountService {
  static String get baseUrl => '${ApiConfig.baseUrl}/discounts';

  /// Validar un cupón de descuento (público - para checkout)
  static Future<Map<String, dynamic>?> validateCouponPublic({
    required String code,
    required double orderAmount,
  }) async {
    try {
      print('🎫 DiscountService.validateCouponPublic - Validando cupón: $code');
      
      final response = await http.post(
        Uri.parse('$baseUrl/coupons/validate-public'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'code': code,
          'order_amount': orderAmount,
        }),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 DiscountService.validateCouponPublic - Cupón validado exitosamente');
        return data;
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        print('❌ DiscountService.validateCouponPublic - Error: ${error['detail']}');
        return {
          'success': false,
          'error': error['detail'] ?? 'Error validando cupón'
        };
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ DiscountService.validateCouponPublic - Error: $e');
      return {
        'success': false,
        'error': 'Error validando cupón: $e'
      };
    }
  }

  /// Validar un cupón de descuento (admin)
  static Future<Map<String, dynamic>?> validateCoupon({
    required String code,
    required double orderAmount,
  }) async {
    try {
      print('🎫 DiscountService.validateCoupon - Validando cupón: $code');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/coupons/validate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'code': code,
          'order_amount': orderAmount,
        }),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 DiscountService.validateCoupon - Cupón validado exitosamente');
        return data;
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        print('❌ DiscountService.validateCoupon - Error: ${error['detail']}');
        return {
          'success': false,
          'error': error['detail'] ?? 'Error validando cupón'
        };
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ DiscountService.validateCoupon - Error: $e');
      return {
        'success': false,
        'error': 'Error validando cupón: $e'
      };
    }
  }

  /// Obtener cupones disponibles (admin)
  static Future<List<Map<String, dynamic>>> getCoupons({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('🎫 DiscountService.getCoupons - Obteniendo cupones');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        print('❌ DiscountService.getCoupons - Token no disponible');
        throw Exception('Token no disponible');
      }
      
      print('🔐 DiscountService.getCoupons - Token obtenido: ${token.substring(0, 50)}...');
      print('🔐 DiscountService.getCoupons - URL: $baseUrl/coupons/?page=$page&limit=$limit');

      final response = await http.get(
        Uri.parse('$baseUrl/coupons/?page=$page&limit=$limit'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Headers: ${response.headers}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        print('🔍 DiscountService.getCoupons - Response data keys: ${responseData.keys}');
        
        if (responseData['success'] == true && responseData['coupons'] != null) {
          final List<dynamic> coupons = responseData['coupons'];
          print('🎫 DiscountService.getCoupons - ${coupons.length} cupones obtenidos');
          return coupons.cast<Map<String, dynamic>>();
        } else {
          print('🎫 DiscountService.getCoupons - No se encontraron cupones');
          print('🔍 DiscountService.getCoupons - Success: ${responseData['success']}');
          print('🔍 DiscountService.getCoupons - Coupons: ${responseData['coupons']}');
          return [];
        }
      } else {
        print('❌ DiscountService.getCoupons - Error HTTP ${response.statusCode}');
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ DiscountService.getCoupons - Error: $e');
      return [];
    }
  }

  /// Obtener cupón por ID (admin)
  static Future<Map<String, dynamic>?> getCouponById(String couponId) async {
    try {
      print('🎫 DiscountService.getCouponById - Obteniendo cupón: $couponId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/coupons/$couponId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 DiscountService.getCouponById - Cupón obtenido exitosamente');
        return data;
      } else if (response.statusCode == 404) {
        print('❌ DiscountService.getCouponById - Cupón no encontrado');
        return null;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ DiscountService.getCouponById - Error: $e');
      return null;
    }
  }

  /// Crear un nuevo cupón (admin)
  static Future<Map<String, dynamic>?> createCoupon({
    required String code,
    required String name,
    String? description,
    required String discountType, // 'percentage' o 'fixed'
    required double discountValue,
    double minOrderAmount = 0,
    double? maxDiscountAmount,
    int? usageLimit,
    DateTime? validUntil,
    bool isActive = true,
  }) async {
    try {
      print('🎫 DiscountService.createCoupon - Creando cupón: $code');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final body = <String, dynamic>{
        'code': code,
        'name': name,
        'description': description,
        'discount_type': discountType,
        'discount_value': discountValue,
        'min_order_amount': minOrderAmount,
        'is_active': isActive,
      };

      if (validUntil != null) {
        body['valid_until'] = validUntil.toIso8601String();
      }
      if (maxDiscountAmount != null) {
        body['max_discount_amount'] = maxDiscountAmount;
      }
      if (usageLimit != null) {
        body['usage_limit'] = usageLimit;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/coupons/'),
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
        print('🎫 DiscountService.createCoupon - Cupón creado exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error creando cupón');
      }
    } catch (e) {
      print('❌ DiscountService.createCoupon - Error: $e');
      return {
        'success': false,
        'error': 'Error creando cupón: $e'
      };
    }
  }

  /// Actualizar cupón (admin)
  static Future<Map<String, dynamic>?> updateCoupon({
    required String couponId,
    String? name,
    String? description,
    String? discountType,
    double? discountValue,
    double? minOrderAmount,
    double? maxDiscountAmount,
    int? usageLimit,
    DateTime? validUntil,
    bool? isActive,
  }) async {
    try {
      print('🎫 DiscountService.updateCoupon - Actualizando cupón: $couponId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final body = <String, dynamic>{};
      
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (discountType != null) body['discount_type'] = discountType;
      if (discountValue != null) body['discount_value'] = discountValue;
      if (minOrderAmount != null) body['min_order_amount'] = minOrderAmount;
      if (maxDiscountAmount != null) body['max_discount_amount'] = maxDiscountAmount;
      if (usageLimit != null) body['usage_limit'] = usageLimit;
      if (validUntil != null) body['valid_until'] = validUntil.toIso8601String();
      if (isActive != null) body['is_active'] = isActive;

      final response = await http.put(
        Uri.parse('$baseUrl/coupons/$couponId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 DiscountService.updateCoupon - Cupón actualizado exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error actualizando cupón');
      }
    } catch (e) {
      print('❌ DiscountService.updateCoupon - Error: $e');
      return {
        'success': false,
        'error': 'Error actualizando cupón: $e'
      };
    }
  }

  /// Eliminar cupón (admin)
  static Future<Map<String, dynamic>?> deleteCoupon(String couponId) async {
    try {
      print('🎫 DiscountService.deleteCoupon - Eliminando cupón: $couponId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/coupons/$couponId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 DiscountService.deleteCoupon - Cupón eliminado exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error eliminando cupón');
      }
    } catch (e) {
      print('❌ DiscountService.deleteCoupon - Error: $e');
      return {
        'success': false,
        'error': 'Error eliminando cupón: $e'
      };
    }
  }

  /// Obtener promociones activas
  static Future<List<Map<String, dynamic>>> getPromotions() async {
    try {
      print('🎫 DiscountService.getPromotions - Obteniendo promociones');
      
      final response = await http.get(
        Uri.parse('$baseUrl/promotions/'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('🎫 DiscountService.getPromotions - ${data.length} promociones obtenidas');
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ DiscountService.getPromotions - Error: $e');
      return [];
    }
  }

  /// Calcular descuentos para un pedido
  static Future<Map<String, dynamic>?> calculateOrderDiscounts({
    required List<Map<String, dynamic>> orderItems,
    String? couponCode,
  }) async {
    try {
      print('🎫 DiscountService.calculateOrderDiscounts - Calculando descuentos');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/calculate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'order_items': orderItems,
          'coupon_code': couponCode,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 DiscountService.calculateOrderDiscounts - Descuentos calculados exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error calculando descuentos');
      }
    } catch (e) {
      print('❌ DiscountService.calculateOrderDiscounts - Error: $e');
      return {
        'success': false,
        'error': 'Error calculando descuentos: $e'
      };
    }
  }

  /// Aplicar descuento a un monto (método local)
  static Map<String, dynamic> applyDiscount({
    required double originalAmount,
    required String discountType,
    required double discountValue,
    double? minimumAmount,
    double? maxDiscountAmount,
  }) {
    try {
      // Verificar monto mínimo
      if (minimumAmount != null && originalAmount < minimumAmount) {
        return {
          'success': false,
          'error': 'Monto mínimo requerido: \$${minimumAmount.toStringAsFixed(2)}'
        };
      }

      double discountAmount = 0;
      
      if (discountType == 'percentage') {
        discountAmount = originalAmount * (discountValue / 100);
        // Aplicar límite máximo de descuento si existe
        if (maxDiscountAmount != null && discountAmount > maxDiscountAmount) {
          discountAmount = maxDiscountAmount;
        }
      } else if (discountType == 'fixed') {
        discountAmount = discountValue;
      }

      // Asegurar que el descuento no sea mayor al monto original
      if (discountAmount > originalAmount) {
        discountAmount = originalAmount;
      }

      final finalAmount = originalAmount - discountAmount;

      return {
        'success': true,
        'original_amount': originalAmount,
        'discount_amount': discountAmount,
        'final_amount': finalAmount,
        'savings_percentage': (discountAmount / originalAmount * 100).toStringAsFixed(1),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Error aplicando descuento: $e'
      };
    }
  }

  /// Formatear cupón para mostrar
  static String formatCouponDisplay(Map<String, dynamic> coupon) {
    final discountType = coupon['discount_type'] ?? 'percentage';
    final discountValue = coupon['discount_value'] ?? 0.0;
    
    if (discountType == 'percentage') {
      return '${discountValue.toStringAsFixed(0)}% OFF';
    } else {
      return '\$${discountValue.toStringAsFixed(2)} OFF';
    }
  }

  /// Verificar si un cupón está activo
  static bool isCouponActive(Map<String, dynamic> coupon) {
    final isActive = coupon['is_active'] ?? false;
    final validUntil = coupon['valid_until'];
    
    if (!isActive) return false;
    
    if (validUntil != null) {
      try {
        final expiryDate = DateTime.parse(validUntil);
        if (DateTime.now().isAfter(expiryDate)) return false;
      } catch (e) {
        print('❌ Error parseando fecha de expiración: $e');
        return false;
      }
    }
    
    return true;
  }

  /// Obtener cupones de prueba para desarrollo
  static List<Map<String, dynamic>> getTestCoupons() {
    return [
      {
        'code': 'DESCUENTO20',
        'name': 'Descuento del 20%',
        'description': 'Cupón de prueba para 20% de descuento',
        'discount_type': 'percentage',
        'discount_value': 20.0,
        'min_order_amount': 50.0,
        'is_active': true,
        'valid_until': '2025-12-31T23:59:59',
      },
      {
        'code': 'FIXO10',
        'name': 'Descuento fijo de \$10',
        'description': 'Cupón de prueba para \$10 de descuento fijo',
        'discount_type': 'fixed',
        'discount_value': 10.0,
        'min_order_amount': 30.0,
        'is_active': true,
        'valid_until': '2025-12-31T23:59:59',
      },
      {
        'code': 'SUPER30',
        'name': 'Super descuento del 30%',
        'description': 'Cupón especial con 30% de descuento',
        'discount_type': 'percentage',
        'discount_value': 30.0,
        'min_order_amount': 100.0,
        'is_active': true,
        'valid_until': '2025-12-31T23:59:59',
      },
    ];
  }

  /// Validar cupón de prueba localmente
  static Map<String, dynamic>? validateTestCoupon({
    required String code,
    required double orderAmount,
  }) {
    final testCoupons = getTestCoupons();
    final coupon = testCoupons.firstWhere(
      (c) => c['code'] == code,
      orElse: () => {},
    );

    if (coupon.isEmpty) {
      return {
        'success': false,
        'error': 'Cupón no encontrado'
      };
    }

    if (!isCouponActive(coupon)) {
      return {
        'success': false,
        'error': 'Cupón inactivo o expirado'
      };
    }

    final minAmount = (coupon['min_order_amount'] ?? 0.0).toDouble();
    if (orderAmount < minAmount) {
      return {
        'success': false,
        'error': 'Monto mínimo requerido: \$${minAmount.toStringAsFixed(2)}'
      };
    }

    final discountType = coupon['discount_type'];
    final discountValue = (coupon['discount_value'] ?? 0.0).toDouble();
    
    double discountAmount = 0;
    if (discountType == 'percentage') {
      discountAmount = orderAmount * (discountValue / 100);
    } else if (discountType == 'fixed') {
      discountAmount = discountValue;
    }

    final finalAmount = orderAmount - discountAmount;

    return {
      'is_valid': true,
      'discount_amount': discountAmount,
      'final_amount': finalAmount,
      'message': 'Cupón aplicado exitosamente',
      'coupon': coupon,
    };
  }
}