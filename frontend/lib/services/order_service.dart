import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/order.dart';
import 'api_service.dart';
import 'auth_service.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();
  
  static String get baseUrl => '${ApiConfig.baseUrl}/orders';

  // Callbacks
  Function(Cart)? onCartUpdated;
  Function(String)? onError;

  /// Obtener carrito del usuario
  Future<Cart?> getCart() async {
    try {
      final response = await ApiService.get('/orders/cart/');
      
      if (response != null) {
        final cart = Cart.fromJson(response);
        onCartUpdated?.call(cart);
        return cart;
      } else {
        onError?.call('Error obteniendo carrito');
        return null;
      }
    } catch (e) {
      onError?.call('Error obteniendo carrito: $e');
      return null;
    }
  }

  /// Agregar item al carrito
  Future<bool> addToCart(String wineId, int quantity) async {
    try {
      final response = await ApiService.post('/orders/cart/add', body: {
        'wine_id': wineId,
        'quantity': quantity,
      });

      if (response != null) {
        // Actualizar carrito después de agregar item
        await getCart();
        return true;
      } else {
        onError?.call('Error agregando item al carrito');
        return false;
      }
    } catch (e) {
      onError?.call('Error agregando item al carrito: $e');
      return false;
    }
  }

  /// Actualizar cantidad de item en carrito
  Future<bool> updateCartItemQuantity(String itemId, int quantity) async {
    try {
      final response = await ApiService.put('/orders/cart/$itemId?quantity=$quantity');

      if (response != null) {
        // Actualizar carrito después de modificar item
        await getCart();
        return true;
      } else {
        onError?.call('Error actualizando cantidad');
        return false;
      }
    } catch (e) {
      onError?.call('Error actualizando cantidad: $e');
      return false;
    }
  }

  /// Remover item del carrito
  Future<bool> removeFromCart(String itemId) async {
    try {
      final response = await ApiService.delete('/orders/cart/$itemId');

      if (response != null) {
        // Actualizar carrito después de remover item
        await getCart();
        return true;
      } else {
        onError?.call('Error removiendo item del carrito');
        return false;
      }
    } catch (e) {
      onError?.call('Error removiendo item del carrito: $e');
      return false;
    }
  }

  /// Vaciar carrito
  Future<bool> clearCart() async {
    try {
      final response = await ApiService.delete('/orders/cart/');

      if (response != null) {
        // Actualizar carrito después de vaciarlo
        await getCart();
        return true;
      } else {
        onError?.call('Error vaciando carrito');
        return false;
      }
    } catch (e) {
      onError?.call('Error vaciando carrito: $e');
      return false;
    }
  }

  /// Obtener pedidos del usuario
  Future<List<Order>> getUserOrders({int page = 1, int limit = 20}) async {
    try {
      final response = await ApiService.get('/orders?page=$page&limit=$limit');
      if (response != null && response['orders'] != null) {
        final ordersList = (response['orders'] as List<dynamic>)
            .map((orderJson) => Order.fromJson(orderJson))
            .toList();
        return ordersList;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtener pedido por ID
  Future<Order?> getOrderById(String orderId) async {
    try {
      final response = await ApiService.get('/orders/$orderId');
      if (response != null) {
        return Order.fromJson(response);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Crear nuevo pedido
  Future<Map<String, dynamic>?> createOrder({
    required String shippingAddress,
    String? billingAddress,
    required PaymentMethod paymentMethod,
    String? notes,
  }) async {
    try {
      final response = await ApiService.post('/orders/', body: {
        'shipping_address': shippingAddress,
        'billing_address': billingAddress,
        'payment_method': paymentMethod.name,
        'notes': notes,
      });

      if (response != null) {
        // Vaciar carrito después de crear pedido
        await clearCart();
        return response;
      } else {
        onError?.call('Error creando pedido');
        return null;
      }
    } catch (e) {
      onError?.call('Error creando pedido: $e');
      return null;
    }
  }

  /// Actualizar estado del pedido (solo admin)
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final response = await ApiService.put(
        '/orders/$orderId/status',
        body: {
          'status': newStatus,
        },
      );
      
      if (response != null) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Obtener métodos de pago disponibles
  static List<PaymentMethod> _getAvailablePaymentMethods() {
    return PaymentMethod.values;
  }

  /// Obtener estados de pedido disponibles
  List<OrderStatus> getAvailableOrderStatuses() {
    return OrderStatus.values;
  }

  /// Calcular total del carrito
  double calculateCartTotal(List<CartItem> items) {
    return items.fold(0.0, (total, item) => total + item.totalPrice);
  }

  /// Calcular cantidad total de items en carrito
  int calculateCartItemCount(List<CartItem> items) {
    return items.fold(0, (total, item) => total + item.quantity);
  }

  /// Verificar si el carrito está vacío
  bool isCartEmpty(List<CartItem> items) {
    return items.isEmpty;
  }

  /// Obtener item del carrito por ID de vino
  CartItem? getCartItemByWineId(List<CartItem> items, String wineId) {
    try {
      return items.firstWhere((item) => item.wineId == wineId);
    } catch (e) {
      return null;
    }
  }

  /// Verificar si un vino ya está en el carrito
  bool isWineInCart(List<CartItem> items, String wineId) {
    return items.any((item) => item.wineId == wineId);
  }

  /// Obtener cantidad de un vino en el carrito
  int getWineQuantityInCart(List<CartItem> items, String wineId) {
    final item = getCartItemByWineId(items, wineId);
    return item?.quantity ?? 0;
  }

  /// Formatear precio para mostrar
  String formatPrice(dynamic price) {
    double numericPrice;
    if (price is String) {
      numericPrice = double.tryParse(price) ?? 0.0;
    } else if (price is int) {
      numericPrice = price.toDouble();
    } else if (price is double) {
      numericPrice = price;
    } else {
      numericPrice = 0.0;
    }
    return '\$${numericPrice.toStringAsFixed(2)}';
  }

  /// Formatear fecha para mostrar
  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  /// Formatear fecha y hora para mostrar
  String formatDateTime(DateTime date) {
    return '${formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Crear pedido con cupón y información de envío
  static Future<Map<String, dynamic>?> createOrderWithDetails({
    required List<Map<String, dynamic>> items,
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
    String? couponCode,
    String? shippingMethod,
    Map<String, dynamic>? billingAddress,
    String? notes,
  }) async {
    try {
      print('🛒 OrderService.createOrderWithDetails - Creando pedido con detalles');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final body = {
        'items': items,
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod,
      };

      if (couponCode != null && couponCode.isNotEmpty) {
        body['coupon_code'] = couponCode;
      }

      if (shippingMethod != null) {
        body['shipping_method'] = shippingMethod;
      }

      if (billingAddress != null) {
        body['billing_address'] = billingAddress;
      }

      if (notes != null && notes.isNotEmpty) {
        body['notes'] = notes;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/create-with-details'),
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
        print('🛒 OrderService.createOrderWithDetails - Pedido creado exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error creando pedido');
      }
    } catch (e) {
      print('❌ OrderService.createOrderWithDetails - Error: $e');
      return {
        'success': false,
        'error': 'Error creando pedido: $e'
      };
    }
  }

  /// Obtener detalles de envío de un pedido
  static Future<List<Map<String, dynamic>>> getOrderShippingDetails(String orderId) async {
    try {
      print('📦 OrderService.getOrderShippingDetails - Obteniendo envíos del pedido: $orderId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/$orderId/shipping'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('📦 OrderService.getOrderShippingDetails - ${data.length} envíos encontrados');
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ OrderService.getOrderShippingDetails - Error: $e');
      return [];
    }
  }

  /// Aplicar cupón a pedido
  static Future<Map<String, dynamic>?> applyCouponToOrder({
    required String orderId,
    required String couponCode,
  }) async {
    try {
      print('🎫 OrderService.applyCouponToOrder - Aplicando cupón $couponCode al pedido $orderId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/$orderId/apply-coupon'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'coupon_code': couponCode,
        }),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🎫 OrderService.applyCouponToOrder - Cupón aplicado exitosamente');
        return data;
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'error': error['detail'] ?? 'Error aplicando cupón'
        };
      }
    } catch (e) {
      print('❌ OrderService.applyCouponToOrder - Error: $e');
      return {
        'success': false,
        'error': 'Error aplicando cupón: $e'
      };
    }
  }

  /// Calcular resumen de pedido con impuestos y envío
  static Map<String, dynamic> calculateOrderSummary({
    required List<Map<String, dynamic>> items,
    double? shippingCost,
    double? discountAmount,
    double taxRate = 0.0, // Tasa de impuesto (ej: 0.21 para 21%)
  }) {
    try {
      double subtotal = 0.0;
      
      // Calcular subtotal
      for (var item in items) {
        final price = (item['price'] ?? 0.0).toDouble();
        final quantity = (item['quantity'] ?? 0).toInt();
        subtotal += price * quantity;
      }

      // Aplicar descuento
      final discount = discountAmount ?? 0.0;
      final subtotalAfterDiscount = subtotal - discount;

      // Calcular impuestos
      final taxes = subtotalAfterDiscount * taxRate;

      // Agregar costo de envío
      final shipping = shippingCost ?? 0.0;

      // Total final
      final total = subtotalAfterDiscount + taxes + shipping;

      return {
        'subtotal': subtotal,
        'discount': discount,
        'subtotal_after_discount': subtotalAfterDiscount,
        'taxes': taxes,
        'shipping': shipping,
        'total': total,
        'tax_rate': taxRate,
        'item_count': items.length,
        'total_quantity': items.fold(0, (sum, item) => sum + ((item['quantity'] ?? 0) as int)),
      };
    } catch (e) {
      print('❌ OrderService.calculateOrderSummary - Error: $e');
      return {
        'error': 'Error calculando resumen: $e',
        'subtotal': 0.0,
        'discount': 0.0,
        'subtotal_after_discount': 0.0,
        'taxes': 0.0,
        'shipping': 0.0,
        'total': 0.0,
      };
    }
  }

  /// Validar datos de pedido antes de crear
  static Map<String, dynamic> validateOrderData({
    required List<Map<String, dynamic>> items,
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
  }) {
    final errors = <String>[];

    // Validar items
    if (items.isEmpty) {
      errors.add('El carrito no puede estar vacío');
    }

    for (var item in items) {
      if (item['wine_id'] == null || item['wine_id'].toString().isEmpty) {
        errors.add('ID de vino faltante en item');
      }
      if (item['quantity'] == null || item['quantity'] <= 0) {
        errors.add('Cantidad inválida en item');
      }
      if (item['price'] == null || item['price'] <= 0) {
        errors.add('Precio inválido en item');
      }
    }

    // Validar dirección de envío
    final requiredAddressFields = ['name', 'address', 'city', 'state', 'country', 'postal_code'];
    for (var field in requiredAddressFields) {
      if (shippingAddress[field] == null || shippingAddress[field].toString().isEmpty) {
        errors.add('$field es requerido en la dirección de envío');
      }
    }

    // Validar método de pago
    if (paymentMethod.isEmpty) {
      errors.add('Método de pago es requerido');
    }

    final allowedPaymentMethods = ['credit_card', 'debit_card', 'paypal', 'bank_transfer', 'cash_on_delivery'];
    if (!allowedPaymentMethods.contains(paymentMethod)) {
      errors.add('Método de pago no válido');
    }

    return {
      'is_valid': errors.isEmpty,
      'errors': errors,
    };
  }

  // ============================================================================
  // 🛒 CHECKOUT COMPLETO - NUEVOS MÉTODOS
  // ============================================================================

  /// Iniciar proceso de checkout
  static Future<Map<String, dynamic>?> initiateCheckout({
    required String userId,
    List<Map<String, dynamic>>? items,
  }) async {
    try {
      print('🛒 OrderService.initiateCheckout - Iniciando checkout para usuario: $userId');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      // Si no se proporcionan items, obtener del carrito
      List<Map<String, dynamic>> checkoutItems = items ?? [];
      if (checkoutItems.isEmpty) {
        final cartResponse = await http.get(
          Uri.parse('$baseUrl/cart/'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        if (cartResponse.statusCode == 200) {
          final cartData = jsonDecode(cartResponse.body);
          checkoutItems = List<Map<String, dynamic>>.from(cartData['items'] ?? []);
        }
      }

      if (checkoutItems.isEmpty) {
        return {
          'success': false,
          'error': 'El carrito está vacío',
        };
      }

      // Calcular resumen del pedido
      final summary = calculateOrderSummary(items: checkoutItems);
      
      // Obtener métodos de envío disponibles
      final shippingMethods = await getAvailableShippingMethods();
      
      // Obtener métodos de pago disponibles
      final paymentMethods = _getAvailablePaymentMethods();

      return {
        'success': true,
        'items': checkoutItems,
        'summary': summary,
        'shipping_methods': shippingMethods,
        'payment_methods': paymentMethods,
        'checkout_id': 'checkout_${DateTime.now().millisecondsSinceEpoch}',
      };
    } catch (e) {
      print('❌ OrderService.initiateCheckout - Error: $e');
      return {
        'success': false,
        'error': 'Error iniciando checkout: $e',
      };
    }
  }

  /// Validar dirección de envío
  static Map<String, dynamic> validateShippingAddress(Map<String, dynamic> address) {
    final errors = <String>[];
    final warnings = <String>[];

    // Validaciones obligatorias
    final requiredFields = ['name', 'address', 'city', 'state', 'country', 'postal_code'];
    for (var field in requiredFields) {
      if (address[field] == null || address[field].toString().trim().isEmpty) {
        errors.add('${_getFieldDisplayName(field)} es requerido');
      }
    }

    // Validaciones de formato
    if (address['email'] != null && address['email'].toString().isNotEmpty) {
      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
      if (!emailRegex.hasMatch(address['email'])) {
        errors.add('Formato de email inválido');
      }
    }

    if (address['phone'] != null && address['phone'].toString().isNotEmpty) {
      final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,15}$');
      if (!phoneRegex.hasMatch(address['phone'])) {
        errors.add('Formato de teléfono inválido');
      }
    }

    // Validaciones de longitud
    if (address['name'] != null && address['name'].toString().length < 2) {
      warnings.add('El nombre parece muy corto');
    }

    if (address['postal_code'] != null && address['postal_code'].toString().length < 4) {
      warnings.add('El código postal parece muy corto');
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
      'warnings': warnings,
    };
  }

  /// Validar información de pago
  static Map<String, dynamic> validatePaymentInfo(Map<String, dynamic> paymentInfo) {
    final errors = <String>[];

    // Validar método de pago
    if (paymentInfo['method'] == null || paymentInfo['method'].toString().isEmpty) {
      errors.add('Método de pago es requerido');
    }

    // Validar información específica según el método
    final method = paymentInfo['method']?.toString().toLowerCase();
    
    switch (method) {
      case 'credit_card':
      case 'debit_card':
        if (paymentInfo['card_number'] == null || paymentInfo['card_number'].toString().isEmpty) {
          errors.add('Número de tarjeta es requerido');
        } else {
          final cardNumber = paymentInfo['card_number'].toString().replaceAll(' ', '');
          if (cardNumber.length < 13 || cardNumber.length > 19) {
            errors.add('Número de tarjeta inválido');
          }
        }
        
        if (paymentInfo['expiry_month'] == null || paymentInfo['expiry_month'].toString().isEmpty) {
          errors.add('Mes de expiración es requerido');
        }
        
        if (paymentInfo['expiry_year'] == null || paymentInfo['expiry_year'].toString().isEmpty) {
          errors.add('Año de expiración es requerido');
        }
        
        if (paymentInfo['cvv'] == null || paymentInfo['cvv'].toString().isEmpty) {
          errors.add('CVV es requerido');
        } else {
          final cvv = paymentInfo['cvv'].toString();
          if (cvv.length < 3 || cvv.length > 4) {
            errors.add('CVV inválido');
          }
        }
        break;
        
      case 'paypal':
        if (paymentInfo['email'] == null || paymentInfo['email'].toString().isEmpty) {
          errors.add('Email de PayPal es requerido');
        }
        break;
        
      case 'bank_transfer':
        if (paymentInfo['account_number'] == null || paymentInfo['account_number'].toString().isEmpty) {
          errors.add('Número de cuenta es requerido');
        }
        break;
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Procesar checkout completo
  static Future<Map<String, dynamic>?> processCheckout({
    required Map<String, dynamic> shippingAddress,
    required Map<String, dynamic> paymentInfo,
    required String shippingMethod,
    String? couponCode,
    String? notes,
    bool sameAsShipping = true,
    Map<String, dynamic>? billingAddress,
  }) async {
    try {
      print('🛒 OrderService.processCheckout - Procesando checkout completo');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      // Obtener items del carrito
      final cartResponse = await http.get(
        Uri.parse('$baseUrl/cart/'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (cartResponse.statusCode != 200) {
        throw Exception('Error obteniendo carrito');
      }

      final cartData = jsonDecode(cartResponse.body);
      final items = List<Map<String, dynamic>>.from(cartData['items'] ?? []);

      if (items.isEmpty) {
        return {
          'success': false,
          'error': 'El carrito está vacío',
        };
      }

      // Validar datos
      final addressValidation = validateShippingAddress(shippingAddress);
      if (!addressValidation['isValid']) {
        return {
          'success': false,
          'error': 'Dirección de envío inválida',
          'details': addressValidation['errors'],
        };
      }

      final paymentValidation = validatePaymentInfo(paymentInfo);
      if (!paymentValidation['isValid']) {
        return {
          'success': false,
          'error': 'Información de pago inválida',
          'details': paymentValidation['errors'],
        };
      }

      // Crear pedido
      final orderData = {
        'shipping_address': shippingAddress,
        'billing_address': sameAsShipping ? shippingAddress : (billingAddress ?? shippingAddress),
        'payment_method': paymentInfo['method'],
        'shipping_method': shippingMethod,
        'notes': notes,
        'items': items,
      };

      if (couponCode != null && couponCode.isNotEmpty) {
        orderData['coupon_code'] = couponCode;
      }

      final orderResponse = await http.post(
        Uri.parse('$baseUrl/checkout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(orderData),
      );

      if (orderResponse.statusCode == 200) {
        final orderResult = jsonDecode(orderResponse.body);
        
        // Vaciar carrito después de crear pedido
        await http.delete(
          Uri.parse('$baseUrl/cart/'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        print('🛒 OrderService.processCheckout - Checkout completado exitosamente');
        return {
          'success': true,
          'order_id': orderResult['order_id'],
          'order_number': orderResult['order_number'],
          'total_amount': orderResult['total_amount'],
          'message': 'Pedido creado exitosamente',
        };
      } else {
        final error = jsonDecode(orderResponse.body);
        throw Exception(error['detail'] ?? 'Error creando pedido');
      }
    } catch (e) {
      print('❌ OrderService.processCheckout - Error: $e');
      return {
        'success': false,
        'error': 'Error procesando checkout: $e',
      };
    }
  }

  /// Obtener métodos de envío disponibles
  static Future<List<Map<String, dynamic>>> getAvailableShippingMethods() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/shipping/methods'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['methods'] ?? []);
      }
      
      return _getDefaultShippingMethods();
    } catch (e) {
      print('⚠️ OrderService.getAvailableShippingMethods - Error: $e, usando métodos por defecto');
      return _getDefaultShippingMethods();
    }
  }

  /// Obtener métodos de envío por defecto
  static List<Map<String, dynamic>> _getDefaultShippingMethods() {
    return [
      {
        'id': 'standard',
        'name': 'Envío Estándar',
        'description': 'Entrega en 5-7 días hábiles',
        'price': 5.99,
        'estimated_days': '5-7 días',
        'icon': '🚚',
      },
      {
        'id': 'express',
        'name': 'Envío Express',
        'description': 'Entrega en 2-3 días hábiles',
        'price': 12.99,
        'estimated_days': '2-3 días',
        'icon': '🚀',
      },
      {
        'id': 'premium',
        'name': 'Envío Premium',
        'description': 'Entrega en 1-2 días hábiles',
        'price': 19.99,
        'estimated_days': '1-2 días',
        'icon': '🚀',
      },
    ];
  }

  /// Calcular costo de envío
  static Future<double> calculateShippingCost({
    required String shippingMethod,
    required Map<String, dynamic> shippingAddress,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final shippingMethods = await getAvailableShippingMethods();
      final method = shippingMethods.firstWhere(
        (m) => m['id'] == shippingMethod,
        orElse: () => {'price': 0.0},
      );
      
      return (method['price'] ?? 0.0).toDouble();
    } catch (e) {
      print('⚠️ OrderService.calculateShippingCost - Error: $e, usando precio por defecto');
      return 5.99; // Precio por defecto
    }
  }

  /// Obtener resumen de checkout
  static Future<Map<String, dynamic>?> getCheckoutSummary({
    required List<Map<String, dynamic>> items,
    required String shippingMethod,
    String? couponCode,
  }) async {
    try {
      // Calcular subtotal
      final subtotal = items.fold(0.0, (sum, item) {
        final price = (item['wine_price'] ?? 0.0).toDouble();
        final quantity = (item['quantity'] ?? 0).toInt();
        return sum + (price * quantity);
      });

      // Calcular envío
      final shippingCost = await calculateShippingCost(
        shippingMethod: shippingMethod,
        shippingAddress: {}, // Se calculará en el checkout real
        items: items,
      );

      // Aplicar cupón si existe
      double discountAmount = 0.0;
      if (couponCode != null && couponCode.isNotEmpty) {
        // Aquí se integraría con el sistema de cupones
        discountAmount = subtotal * 0.1; // 10% de descuento por defecto
      }

      // Calcular impuestos (21% por defecto)
      final taxRate = 0.21;
      final taxableAmount = subtotal - discountAmount;
      final taxes = taxableAmount * taxRate;

      // Total final
      final total = taxableAmount + taxes + shippingCost;

      return {
        'subtotal': subtotal,
        'shipping': shippingCost,
        'discount': discountAmount,
        'taxes': taxes,
        'total': total,
        'tax_rate': taxRate,
        'item_count': items.length,
        'total_quantity': items.fold(0, (sum, item) => sum + ((item['quantity'] ?? 0) as int)),
        'shipping_method': shippingMethod,
        'coupon_applied': couponCode,
      };
    } catch (e) {
      print('❌ OrderService.processCheckout - Error: $e');
      return null;
    }
  }

  /// Helper para obtener nombre de campo
  static String _getFieldDisplayName(String field) {
    switch (field) {
      case 'name': return 'Nombre completo';
      case 'address': return 'Dirección';
      case 'city': return 'Ciudad';
      case 'state': return 'Provincia/Estado';
      case 'postal_code': return 'Código postal';
      case 'phone': return 'Teléfono';
      case 'email': return 'Email';
      default: return field;
    }
  }
} 