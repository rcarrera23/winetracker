import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class EmailService {
  static String get baseUrl => '${ApiConfig.baseUrl}/email';

  // ============================================================================
  // 📧 EMAILS AUTOMÁTICOS PARA ECOMMERCE
  // ============================================================================

  /// Enviar email de confirmación de pedido
  static Future<Map<String, dynamic>?> sendOrderConfirmationEmail({
    required String customerEmail,
    required String customerName,
    required String orderNumber,
    required String orderId,
    required double totalAmount,
    required List<Map<String, dynamic>> orderItems,
    required Map<String, dynamic> shippingAddress,
    required Map<String, dynamic> paymentInfo,
    required String shippingMethod,
    String? couponCode,
    double? discountAmount,
  }) async {
    try {
      print('📧 EmailService.sendOrderConfirmationEmail - Enviando confirmación para pedido: $orderNumber');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'order_confirmation',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'order_number': orderNumber,
        'order_id': orderId,
        'total_amount': totalAmount,
        'order_items': orderItems,
        'shipping_address': shippingAddress,
        'payment_info': paymentInfo,
        'shipping_method': shippingMethod,
        'coupon_code': couponCode,
        'discount_amount': discountAmount,
        'order_date': DateTime.now().toIso8601String(),
        'estimated_delivery': _calculateEstimatedDelivery(shippingMethod),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-order-confirmation'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendOrderConfirmationEmail - Email enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de confirmación enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendOrderConfirmationEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de actualización de envío
  static Future<Map<String, dynamic>?> sendShippingUpdateEmail({
    required String customerEmail,
    required String customerName,
    required String orderNumber,
    required String orderId,
    required String shippingStatus,
    String? trackingNumber,
    String? estimatedDelivery,
    String? currentLocation,
    String? notes,
  }) async {
    try {
      print('📧 EmailService.sendShippingUpdateEmail - Enviando actualización de envío para pedido: $orderNumber');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'shipping_update',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'order_number': orderNumber,
        'order_id': orderId,
        'shipping_status': shippingStatus,
        'tracking_number': trackingNumber,
        'estimated_delivery': estimatedDelivery,
        'current_location': currentLocation,
        'notes': notes,
        'update_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-shipping-update'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendShippingUpdateEmail - Email de envío enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de actualización de envío enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendShippingUpdateEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de pedido entregado
  static Future<Map<String, dynamic>?> sendOrderDeliveredEmail({
    required String customerEmail,
    required String customerName,
    required String orderNumber,
    required String orderId,
    required DateTime deliveryDate,
    String? deliveryNotes,
    String? signatureName,
  }) async {
    try {
      print('📧 EmailService.sendOrderDeliveredEmail - Enviando confirmación de entrega para pedido: $orderNumber');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'order_delivered',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'order_number': orderNumber,
        'order_id': orderId,
        'delivery_date': deliveryDate.toIso8601String(),
        'delivery_notes': deliveryNotes,
        'signature_name': signatureName,
        'delivery_confirmation_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-delivery-confirmation'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendOrderDeliveredEmail - Email de entrega enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de confirmación de entrega enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendOrderDeliveredEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de recordatorio de review
  static Future<Map<String, dynamic>?> sendReviewReminderEmail({
    required String customerEmail,
    required String customerName,
    required String orderNumber,
    required String orderId,
    required List<Map<String, dynamic>> orderItems,
    required DateTime orderDate,
    String? reviewUrl,
  }) async {
    try {
      print('📧 EmailService.sendReviewReminderEmail - Enviando recordatorio de review para pedido: $orderNumber');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'review_reminder',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'order_number': orderNumber,
        'order_id': orderId,
        'order_items': orderItems,
        'order_date': orderDate.toIso8601String(),
        'review_url': reviewUrl ?? '${ApiConfig.baseUrl}/reviews/order/$orderId',
        'reminder_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-review-reminder'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendReviewReminderEmail - Email de recordatorio enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de recordatorio de review enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendReviewReminderEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de oferta especial
  static Future<Map<String, dynamic>?> sendSpecialOfferEmail({
    required String customerEmail,
    required String customerName,
    required String offerTitle,
    required String offerDescription,
    required DateTime expiryDate,
    String? promoCode,
    double? discountPercent,
    String? imageUrl,
    String? offerUrl,
  }) async {
    try {
      print('📧 EmailService.sendSpecialOfferEmail - Enviando oferta especial para: $customerEmail');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'special_offer',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'offer_title': offerTitle,
        'offer_description': offerDescription,
        'expiry_date': expiryDate.toIso8601String(),
        'promo_code': promoCode,
        'discount_percent': discountPercent,
        'image_url': imageUrl,
        'offer_url': offerUrl ?? '${ApiConfig.baseUrl}/offers',
        'offer_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-special-offer'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendSpecialOfferEmail - Email de oferta enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de oferta especial enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendSpecialOfferEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de bienvenida para nuevos usuarios
  static Future<Map<String, dynamic>?> sendWelcomeEmail({
    required String customerEmail,
    required String customerName,
    String? welcomeDiscount,
    String? promoCode,
    String? onboardingUrl,
  }) async {
    try {
      print('📧 EmailService.sendWelcomeEmail - Enviando email de bienvenida para: $customerEmail');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'welcome',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'welcome_discount': welcomeDiscount,
        'promo_code': promoCode,
        'onboarding_url': onboardingUrl ?? '${ApiConfig.baseUrl}/welcome',
        'welcome_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-welcome'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendWelcomeEmail - Email de bienvenida enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de bienvenida enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendWelcomeEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de recuperación de contraseña
  static Future<Map<String, dynamic>?> sendPasswordResetEmail({
    required String customerEmail,
    required String customerName,
    required String resetToken,
    required DateTime expiryDate,
    String? resetUrl,
  }) async {
    try {
      print('📧 EmailService.sendPasswordResetEmail - Enviando email de recuperación para: $customerEmail');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'password_reset',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'reset_token': resetToken,
        'expiry_date': expiryDate.toIso8601String(),
        'reset_url': resetUrl ?? '${ApiConfig.baseUrl}/reset-password?token=$resetToken',
        'reset_request_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-password-reset'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendPasswordResetEmail - Email de recuperación enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de recuperación de contraseña enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendPasswordResetEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Enviar email de verificación de cuenta
  static Future<Map<String, dynamic>?> sendAccountVerificationEmail({
    required String customerEmail,
    required String customerName,
    required String verificationToken,
    required DateTime expiryDate,
    String? verificationUrl,
  }) async {
    try {
      print('📧 EmailService.sendAccountVerificationEmail - Enviando email de verificación para: $customerEmail');
      
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final emailData = {
        'type': 'account_verification',
        'customer_email': customerEmail,
        'customer_name': customerName,
        'verification_token': verificationToken,
        'expiry_date': expiryDate.toIso8601String(),
        'verification_url': verificationUrl ?? '${ApiConfig.baseUrl}/verify-account?token=$verificationToken',
        'verification_request_date': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/send-account-verification'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(emailData),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('📧 EmailService.sendAccountVerificationEmail - Email de verificación enviado exitosamente');
        return {
          'success': true,
          'message': 'Email de verificación de cuenta enviado',
          'email_id': result['email_id'],
        };
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando email');
      }
    } catch (e) {
      print('❌ EmailService.sendAccountVerificationEmail - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando email: $e',
      };
    }
  }

  /// Obtener plantillas de email disponibles
  static Future<List<Map<String, dynamic>>> getEmailTemplates() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/templates'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['templates'] ?? []);
      }
      
      return _getDefaultEmailTemplates();
    } catch (e) {
      print('⚠️ EmailService.getEmailTemplates - Error: $e, usando plantillas por defecto');
      return _getDefaultEmailTemplates();
    }
  }

  /// Obtener plantillas de email por defecto
  static List<Map<String, dynamic>> _getDefaultEmailTemplates() {
    return [
      {
        'id': 'order_confirmation',
        'name': 'Confirmación de Pedido',
        'description': 'Email enviado cuando se confirma un pedido',
        'subject': '🎉 ¡Tu pedido #{{order_number}} ha sido confirmado!',
        'category': 'orders',
        'is_active': true,
      },
      {
        'id': 'shipping_update',
        'name': 'Actualización de Envío',
        'description': 'Email enviado cuando se actualiza el estado del envío',
        'subject': '📦 Actualización de tu envío #{{order_number}}',
        'category': 'shipping',
        'is_active': true,
      },
      {
        'id': 'order_delivered',
        'name': 'Pedido Entregado',
        'description': 'Email enviado cuando se confirma la entrega',
        'subject': '✅ ¡Tu pedido #{{order_number}} ha sido entregado!',
        'category': 'delivery',
        'is_active': true,
      },
      {
        'id': 'review_reminder',
        'name': 'Recordatorio de Review',
        'description': 'Email enviado para recordar dejar una review',
        'subject': '⭐ ¿Cómo fue tu experiencia con el pedido #{{order_number}}?',
        'category': 'reviews',
        'is_active': true,
      },
      {
        'id': 'special_offer',
        'name': 'Oferta Especial',
        'description': 'Email enviado con ofertas y promociones',
        'subject': '🔥 {{offer_title}} - ¡No te lo pierdas!',
        'category': 'promotions',
        'is_active': true,
      },
      {
        'id': 'welcome',
        'name': 'Bienvenida',
        'description': 'Email enviado a nuevos usuarios',
        'subject': '🎉 ¡Bienvenido a WineTracker, {{customer_name}}!',
        'category': 'onboarding',
        'is_active': true,
      },
    ];
  }

  /// Validar datos de email antes de enviar
  static Map<String, dynamic> validateEmailData(Map<String, dynamic> emailData) {
    final errors = <String>[];

    // Validar email del cliente
    if (emailData['customer_email'] == null || emailData['customer_email'].toString().isEmpty) {
      errors.add('Email del cliente es requerido');
    } else {
      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
      if (!emailRegex.hasMatch(emailData['customer_email'])) {
        errors.add('Formato de email inválido');
      }
    }

    // Validar nombre del cliente
    if (emailData['customer_name'] == null || emailData['customer_name'].toString().isEmpty) {
      errors.add('Nombre del cliente es requerido');
    }

    // Validar tipo de email
    if (emailData['type'] == null || emailData['type'].toString().isEmpty) {
      errors.add('Tipo de email es requerido');
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Calcular fecha estimada de entrega
  static String _calculateEstimatedDelivery(String shippingMethod) {
    final now = DateTime.now();
    int daysToAdd;
    
    switch (shippingMethod.toLowerCase()) {
      case 'standard':
        daysToAdd = 7; // 5-7 días hábiles
        break;
      case 'express':
        daysToAdd = 3; // 2-3 días hábiles
        break;
      case 'premium':
        daysToAdd = 2; // 1-2 días hábiles
        break;
      default:
        daysToAdd = 7;
    }
    
    final estimatedDate = now.add(Duration(days: daysToAdd));
    return '${estimatedDate.day.toString().padLeft(2, '0')}/${estimatedDate.month.toString().padLeft(2, '0')}/${estimatedDate.year}';
  }

  /// Obtener estadísticas de emails enviados
  static Future<Map<String, dynamic>?> getEmailStats({
    String? userId,
    String? period,
    String? emailType,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      final queryParams = <String, String>{};
      if (userId != null) queryParams['user_id'] = userId;
      if (period != null) queryParams['period'] = period;
      if (emailType != null) queryParams['email_type'] = emailType;

      final uri = Uri.parse('$baseUrl/stats').replace(queryParameters: queryParams);
      
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error obteniendo estadísticas');
      }
    } catch (e) {
      print('❌ EmailService.getEmailStats - Error: $e');
      return null;
    }
  }



  /// Crear nueva plantilla de email
  static Future<bool> createEmailTemplate(Map<String, dynamic> templateData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/templates');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(templateData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error en createEmailTemplate: $e');
      return false;
    }
  }

  /// Actualizar plantilla de email existente
  static Future<bool> updateEmailTemplate(Map<String, dynamic> templateData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final templateId = templateData['id'];
      final uri = Uri.parse('$baseUrl/templates/$templateId');
      final response = await http.put(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(templateData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updateEmailTemplate: $e');
      return false;
    }
  }

  /// Eliminar plantilla de email
  static Future<bool> deleteEmailTemplate(String templateId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/templates/$templateId');
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 204;
    } catch (e) {
      print('Error en deleteEmailTemplate: $e');
      return false;
    }
  }
} 