import 'dart:io';
import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'api_service.dart';
import 'auth_service.dart';

class PushNotificationService {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  static const String _baseUrl = '/push-notifications';
  static String get baseUrl => '${ApiConfig.baseUrl}/push-notifications';

  // static const FlutterSecureStorage _storage = FlutterSecureStorage();
  FlutterLocalNotificationsPlugin? _localNotifications;

  /// Inicializar el servicio de notificaciones
  Future<void> initialize() async {
    try {
      // Inicializar notificaciones locales
      _localNotifications = FlutterLocalNotificationsPlugin();
      
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      await _localNotifications?.initialize(initSettings);
      
      print('✅ PushNotificationService inicializado correctamente');
    } catch (e) {
      print('❌ Error inicializando PushNotificationService: $e');
    }
  }

  /// Mostrar notificación local
  Future<void> showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'wine_tracker_channel',
      'Wine Tracker Notifications',
      channelDescription: 'Canal para notificaciones de Wine Tracker',
      importance: Importance.high,
      priority: Priority.high,
    );
    
    const iosDetails = DarwinNotificationDetails();
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _localNotifications?.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
    );
  }

  /// Registrar token de dispositivo
  Future<bool> registerDeviceToken(String userId, String token) async {
    try {
      final response = await ApiService.post('/push-notifications/register', body: {
        'user_id': userId,
        'token': token,
        'platform': _getPlatform(),
      });

      if (response != null) {
        print('✅ Token registrado exitosamente');
        return true;
      } else {
        print('❌ Error registrando token');
        return false;
      }
    } catch (e) {
      print('❌ Error registrando token: $e');
      return false;
    }
  }

  /// Desregistrar token de dispositivo
  Future<bool> unregisterDeviceToken(String userId, String token) async {
    try {
      final response = await ApiService.post('/push-notifications/unregister', body: {
        'user_id': userId,
        'token': token,
      });

      if (response != null) {
        print('✅ Token desregistrado exitosamente');
        return true;
      } else {
        print('❌ Error desregistrando token');
        return false;
      }
    } catch (e) {
      print('❌ Error desregistrando token: $e');
      return false;
    }
  }

  /// Enviar notificación de prueba
  Future<bool> sendTestNotification(String userId, String title, String body) async {
    try {
      final response = await ApiService.post('/push-notifications/test', body: {
        'user_id': userId,
        'title': title,
        'body': body,
      });

      if (response != null) {
        print('✅ Notificación de prueba enviada exitosamente');
        return true;
      } else {
        print('❌ Error enviando notificación de prueba');
        return false;
      }
    } catch (e) {
      print('❌ Error enviando notificación de prueba: $e');
      return false;
    }
  }

  /// Verificar si el servicio está inicializado
  bool get isInitialized => _localNotifications != null;

  /// Helper para obtener la plataforma
  String _getPlatform() {
    if (Platform.isIOS) {
      return 'ios';
    } else if (Platform.isAndroid) {
      return 'android';
    } else {
      return 'unknown';
    }
  }

  // ============================================================================
  // 📤 ENVÍO DE NOTIFICACIONES AVANZADAS (ADMIN)
  // ============================================================================

  /// Enviar notificación push individual (solo admin)
  static Future<Map<String, dynamic>?> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
    String? category,
    String? sound,
    bool? badge,
    int? ttl,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📤 PushNotificationService.sendNotification - Enviando notificación');
      
      final notificationData = <String, dynamic>{
        'user_id': userId,
        'title': title,
        'body': body,
      };
      
      if (data != null) notificationData['data'] = data;
      if (imageUrl != null) notificationData['image_url'] = imageUrl;
      if (actionUrl != null) notificationData['action_url'] = actionUrl;
      if (category != null) notificationData['category'] = category;
      if (sound != null) notificationData['sound'] = sound;
      if (badge != null) notificationData['badge'] = badge;
      if (ttl != null) notificationData['ttl'] = ttl;
      
      final response = await http.post(
        Uri.parse('$baseUrl/send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(notificationData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📤 PushNotificationService.sendNotification - Enviada exitosamente');
        return data;
      } else {
        print('📤 PushNotificationService.sendNotification - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('📤 PushNotificationService.sendNotification - Error: $e');
      return null;
    }
  }

  /// Enviar notificaciones en lote (solo admin)
  static Future<Map<String, dynamic>?> sendBatchNotification({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
    String? category,
    String? sound,
    bool? badge,
    int? ttl,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📤 PushNotificationService.sendBatchNotification - Enviando ${userIds.length} notificaciones');
      
      final batchData = <String, dynamic>{
        'user_ids': userIds,
        'title': title,
        'body': body,
      };
      
      if (data != null) batchData['data'] = data;
      if (imageUrl != null) batchData['image_url'] = imageUrl;
      if (actionUrl != null) batchData['action_url'] = actionUrl;
      if (category != null) batchData['category'] = category;
      if (sound != null) batchData['sound'] = sound;
      if (badge != null) batchData['badge'] = badge;
      if (ttl != null) batchData['ttl'] = ttl;
      
      final response = await http.post(
        Uri.parse('$baseUrl/send-batch'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(batchData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📤 PushNotificationService.sendBatchNotification - Lote enviado exitosamente');
        return data;
      } else {
        print('📤 PushNotificationService.sendBatchNotification - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('📤 PushNotificationService.sendBatchNotification - Error: $e');
      return null;
    }
  }

  /// Enviar notificación de prueba
  static Future<Map<String, dynamic>?> sendTestNotificationAdvanced({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🧪 PushNotificationService.sendTestNotificationAdvanced - Enviando prueba');
      
      final testData = <String, dynamic>{
        'user_id': userId,
        'title': title,
        'body': body,
      };
      
      if (data != null) testData['data'] = data;
      if (imageUrl != null) testData['image_url'] = imageUrl;
      if (actionUrl != null) testData['action_url'] = actionUrl;
      
      final response = await http.post(
        Uri.parse('$baseUrl/test'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(testData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🧪 PushNotificationService.sendTestNotificationAdvanced - Prueba enviada');
        return data;
      } else {
        print('🧪 PushNotificationService.sendTestNotificationAdvanced - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('🧪 PushNotificationService.sendTestNotificationAdvanced - Error: $e');
      return null;
    }
  }

  // ============================================================================
  // 📊 ESTADÍSTICAS Y ANÁLISIS
  // ============================================================================

  /// Obtener estadísticas de notificaciones para un usuario
  static Future<Map<String, dynamic>?> getNotificationStats({
    required String userId,
    String period = 'daily',
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📊 PushNotificationService.getNotificationStats - Obteniendo estadísticas');
      
      final response = await http.get(
        Uri.parse('$baseUrl/stats/$userId?period=$period'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📊 PushNotificationService.getNotificationStats - Estadísticas obtenidas');
        return data;
      } else {
        print('📊 PushNotificationService.getNotificationStats - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('📊 PushNotificationService.getNotificationStats - Error: $e');
      return null;
    }
  }

  /// Obtener estadísticas globales de notificaciones (admin)
  static Future<Map<String, dynamic>?> getGlobalNotificationStats({
    String period = 'daily',
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('📊 PushNotificationService.getGlobalNotificationStats - Obteniendo estadísticas globales');
      
      final queryParams = <String, String>{
        'period': period,
      };
      
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }
      
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      
      final response = await http.get(
        Uri.parse('$baseUrl/stats/global?$queryString'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📊 PushNotificationService.getGlobalNotificationStats - Estadísticas globales obtenidas');
        return data;
      } else {
        print('📊 PushNotificationService.getGlobalNotificationStats - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('📊 PushNotificationService.getGlobalNotificationStats - Error: $e');
      return null;
    }
  }

  // ============================================================================
  // 💬 NOTIFICACIONES ESPECIALIZADAS
  // ============================================================================

  /// Enviar notificación de chat
  static Future<Map<String, dynamic>?> sendChatNotification({
    required String userId,
    required String title,
    required String body,
    required String sessionId,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('💬 PushNotificationService.sendChatNotification - Enviando notificación de chat');
      
      final response = await http.post(
        Uri.parse('$baseUrl/chat-notification'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'user_id': userId,
          'title': title,
          'body': body,
          'session_id': sessionId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('💬 PushNotificationService.sendChatNotification - Notificación de chat enviada');
        return data;
      } else {
        print('💬 PushNotificationService.sendChatNotification - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('💬 PushNotificationService.sendChatNotification - Error: $e');
      return null;
    }
  }

  /// Verificar estado del servicio
  static Future<Map<String, dynamic>?> checkServiceHealth() async {
    try {
      print('🏥 PushNotificationService.checkServiceHealth - Verificando estado del servicio');
      
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🏥 PushNotificationService.checkServiceHealth - Estado: ${data['status']}');
        return data;
      } else {
        print('🏥 PushNotificationService.checkServiceHealth - Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('🏥 PushNotificationService.checkServiceHealth - Error: $e');
      return null;
    }
  }

  // ============================================================================
  // 🎯 NOTIFICACIONES PREDEFINIDAS PARA ECOMMERCE
  // ============================================================================

  /// Enviar notificación de confirmación de pedido
  static Future<bool> sendOrderConfirmationNotification({
    required String userId,
    required String orderId,
    required double total,
  }) async {
    final result = await sendNotification(
      userId: userId,
      title: '🎉 ¡Pedido Confirmado!',
      body: 'Tu pedido #${orderId.substring(0, 8)} por \$${total.toStringAsFixed(2)} ha sido confirmado.',
      data: {
        'type': 'order_confirmation',
        'order_id': orderId,
        'total': total,
      },
      actionUrl: '/orders/$orderId',
      category: 'order_updates',
    );
    
    return result != null && result['success'] == true;
  }

  /// Enviar notificación de actualización de envío
  static Future<bool> sendShippingUpdateNotification({
    required String userId,
    required String orderId,
    required String status,
    String? trackingNumber,
  }) async {
    String title;
    String body;
    
    switch (status.toLowerCase()) {
      case 'shipped':
        title = '📦 ¡Pedido Enviado!';
        body = trackingNumber != null 
            ? 'Tu pedido #${orderId.substring(0, 8)} ha sido enviado. Tracking: $trackingNumber'
            : 'Tu pedido #${orderId.substring(0, 8)} ha sido enviado.';
        break;
      case 'delivered':
        title = '✅ ¡Pedido Entregado!';
        body = 'Tu pedido #${orderId.substring(0, 8)} ha sido entregado exitosamente.';
        break;
      case 'delayed':
        title = '⏰ Retraso en Envío';
        body = 'Tu pedido #${orderId.substring(0, 8)} se ha retrasado. Te notificaremos cuando esté en camino.';
        break;
      default:
        title = '📋 Actualización de Pedido';
        body = 'Tu pedido #${orderId.substring(0, 8)} ha sido actualizado: $status';
    }
    
    final result = await sendNotification(
      userId: userId,
      title: title,
      body: body,
      data: {
        'type': 'shipping_update',
        'order_id': orderId,
        'status': status,
        'tracking_number': trackingNumber,
      },
      actionUrl: '/orders/$orderId/tracking',
      category: 'shipping_updates',
    );
    
    return result != null && result['success'] == true;
  }

  /// Enviar notificación de oferta especial
  static Future<bool> sendSpecialOfferNotification({
    required String userId,
    required String title,
    required String body,
    String? imageUrl,
    String? promoCode,
    double? discountPercent,
  }) async {
    final result = await sendNotification(
      userId: userId,
      title: title,
      body: body,
      data: {
        'type': 'special_offer',
        'promo_code': promoCode,
        'discount_percent': discountPercent,
      },
      imageUrl: imageUrl,
      actionUrl: '/offers',
      category: 'promotions',
    );
    
    return result != null && result['success'] == true;
  }

  /// Enviar recordatorio de review
  static Future<bool> sendReviewReminderNotification({
    required String userId,
    required String orderId,
    required List<String> wineNames,
  }) async {
    final wineList = wineNames.length > 1 
        ? '${wineNames.first} y ${wineNames.length - 1} más'
        : wineNames.first;
    
    final result = await sendNotification(
      userId: userId,
      title: '⭐ ¡Comparte tu Experiencia!',
      body: '¿Qué tal estuvo $wineList? Tu opinión es valiosa para otros amantes del vino.',
      data: {
        'type': 'review_reminder',
        'order_id': orderId,
        'wine_names': wineNames,
      },
      actionUrl: '/orders/$orderId/review',
      category: 'review_reminders',
    );
    
    return result != null && result['success'] == true;
  }

  /// Enviar notificación de stock disponible
  static Future<bool> sendStockAvailableNotification({
    required String userId,
    required String wineId,
    required String wineName,
  }) async {
    final result = await sendNotification(
      userId: userId,
      title: '🍷 ¡Stock Disponible!',
      body: '$wineName ya está disponible nuevamente. ¡No te lo pierdas!',
      data: {
        'type': 'stock_available',
        'wine_id': wineId,
        'wine_name': wineName,
      },
      actionUrl: '/wines/$wineId',
      category: 'stock_alerts',
    );
    
    return result != null && result['success'] == true;
  }

  // ============================================================================
  // 🔧 FUNCIONES DE UTILIDAD
  // ============================================================================

  /// Obtener categorías de notificaciones disponibles
  static List<Map<String, String>> getNotificationCategories() {
    return [
      {'id': 'order_updates', 'name': 'Actualizaciones de Pedidos', 'icon': '🛒'},
      {'id': 'shipping_updates', 'name': 'Actualizaciones de Envío', 'icon': '📦'},
      {'id': 'promotions', 'name': 'Ofertas y Promociones', 'icon': '🎯'},
      {'id': 'review_reminders', 'name': 'Recordatorios de Review', 'icon': '⭐'},
      {'id': 'stock_alerts', 'name': 'Alertas de Stock', 'icon': '🔔'},
      {'id': 'chat_notifications', 'name': 'Notificaciones de Chat', 'icon': '💬'},
      {'id': 'general', 'name': 'General', 'icon': '📱'},
    ];
  }

  /// Obtener períodos de estadísticas disponibles
  static List<Map<String, String>> getStatsPeriods() {
    return [
      {'value': 'hourly', 'label': 'Por Hora'},
      {'value': 'daily', 'label': 'Diario'},
      {'value': 'weekly', 'label': 'Semanal'},
      {'value': 'monthly', 'label': 'Mensual'},
    ];
  }

  /// Validar datos de notificación
  static Map<String, dynamic> validateNotificationData({
    required String title,
    required String body,
    String? imageUrl,
    String? actionUrl,
  }) {
    final errors = <String>[];

    // Validar título
    if (title.trim().isEmpty) {
      errors.add('El título es requerido');
    } else if (title.length > 100) {
      errors.add('El título no puede exceder 100 caracteres');
    }

    // Validar cuerpo
    if (body.trim().isEmpty) {
      errors.add('El mensaje es requerido');
    } else if (body.length > 500) {
      errors.add('El mensaje no puede exceder 500 caracteres');
    }

    // Validar URL de imagen
    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      final urlPattern = RegExp(r'^https?://');
      if (!urlPattern.hasMatch(imageUrl)) {
        errors.add('La URL de imagen debe comenzar con http:// o https://');
      }
    }

    // Validar URL de acción
    if (actionUrl != null && actionUrl.trim().isNotEmpty) {
      if (!actionUrl.startsWith('/') && !actionUrl.startsWith('http')) {
        errors.add('La URL de acción debe ser una ruta válida o URL completa');
      }
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  /// Formatear fecha para estadísticas
  static String formatStatsDate(DateTime date, String period) {
    switch (period) {
      case 'hourly':
        return '${date.day}/${date.month} ${date.hour}:00';
      case 'daily':
        return '${date.day}/${date.month}/${date.year}';
      case 'weekly':
        final weekStart = date.subtract(Duration(days: date.weekday - 1));
        return 'Semana del ${weekStart.day}/${weekStart.month}';
      case 'monthly':
        return '${date.month}/${date.year}';
      default:
        return '${date.day}/${date.month}/${date.year}';
    }
  }

  /// Obtener icono por categoría de notificación
  static String getIconForCategory(String category) {
    switch (category) {
      case 'order_updates': return '🛒';
      case 'shipping_updates': return '📦';
      case 'promotions': return '🎯';
      case 'review_reminders': return '⭐';
      case 'stock_alerts': return '🔔';
      case 'chat_notifications': return '💬';
      default: return '📱';
    }
  }

  /// Generar ID único para notificación
  static String generateNotificationId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 1000).toString().padLeft(3, '0');
    return 'notif_${timestamp}_$random';
  }
} 