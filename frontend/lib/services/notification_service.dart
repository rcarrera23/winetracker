import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class NotificationService {
  static String get baseUrl => '${ApiConfig.baseUrl}/notifications';

  /// Obtener notificaciones del usuario
  static Future<Map<String, dynamic>?> getUserNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.getUserNotifications - Obteniendo notificaciones');
      
      final response = await http.get(
        Uri.parse('$baseUrl/?page=$page&limit=$limit'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🔔 NotificationService.getUserNotifications - ${data['total'] ?? 0} notificaciones');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ NotificationService.getUserNotifications - Error: $e');
      return {
        'success': false,
        'error': 'Error obteniendo notificaciones: $e',
        'notifications': [],
        'total': 0,
        'unread_count': 0,
      };
    }
  }

  /// Marcar notificación como leída
  static Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.markNotificationAsRead - Marcando como leída: $notificationId');
      
      final response = await http.put(
        Uri.parse('$baseUrl/$notificationId/read'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('🔔 NotificationService.markNotificationAsRead - Marcada como leída');
        return true;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ NotificationService.markNotificationAsRead - Error: $e');
      return false;
    }
  }

  /// Marcar todas las notificaciones como leídas
  static Future<bool> markAllNotificationsAsRead() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.markAllNotificationsAsRead - Marcando todas como leídas');
      
      final response = await http.put(
        Uri.parse('$baseUrl/read-all'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('🔔 NotificationService.markAllNotificationsAsRead - Todas marcadas como leídas');
        return true;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ NotificationService.markAllNotificationsAsRead - Error: $e');
      return false;
    }
  }

  /// Eliminar notificación
  static Future<bool> deleteNotification(String notificationId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.deleteNotification - Eliminando: $notificationId');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/$notificationId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('🔔 NotificationService.deleteNotification - Notificación eliminada');
        return true;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ NotificationService.deleteNotification - Error: $e');
      return false;
    }
  }

  /// Obtener conteo de notificaciones no leídas
  static Future<int> getUnreadNotificationsCount() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        return 0;
      }

      print('🔔 NotificationService.getUnreadNotificationsCount - Obteniendo conteo');
      
      final response = await http.get(
        Uri.parse('$baseUrl/unread-count'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final count = data['unread_count'] ?? 0;
        print('🔔 NotificationService.getUnreadNotificationsCount - $count no leídas');
        return count;
      } else {
        return 0;
      }
    } catch (e) {
      print('❌ NotificationService.getUnreadNotificationsCount - Error: $e');
      return 0;
    }
  }

  /// Crear notificación (admin)
  static Future<Map<String, dynamic>?> createNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'info',
    Map<String, dynamic>? data,
    DateTime? scheduledFor,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.createNotification - Creando para usuario: $userId');

      final body = <String, dynamic>{
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
      };

      if (data != null) {
        body['data'] = data;
      }

      if (scheduledFor != null) {
        body['scheduled_for'] = scheduledFor.toIso8601String();
      }

      final response = await http.post(
        Uri.parse('$baseUrl/'),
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
        print('🔔 NotificationService.createNotification - Notificación creada');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error creando notificación');
      }
    } catch (e) {
      print('❌ NotificationService.createNotification - Error: $e');
      return {
        'success': false,
        'error': 'Error creando notificación: $e'
      };
    }
  }

  /// Enviar notificación broadcast (admin)
  static Future<Map<String, dynamic>?> sendBroadcastNotification({
    required String title,
    required String message,
    String type = 'info',
    List<String>? userIds,
    Map<String, String>? filters,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.sendBroadcastNotification - Enviando broadcast');

      final body = <String, dynamic>{
        'title': title,
        'message': message,
        'type': type,
      };

      if (userIds != null && userIds.isNotEmpty) {
        body['user_ids'] = userIds;
      }

      if (filters != null && filters.isNotEmpty) {
        body['filters'] = filters;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/broadcast'),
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
        print('🔔 NotificationService.sendBroadcastNotification - Broadcast enviado');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error enviando broadcast');
      }
    } catch (e) {
      print('❌ NotificationService.sendBroadcastNotification - Error: $e');
      return {
        'success': false,
        'error': 'Error enviando broadcast: $e'
      };
    }
  }

  /// Actualizar preferencias de notificación
  static Future<bool> updateNotificationPreferences({
    bool? emailNotifications,
    bool? pushNotifications,
    bool? smsNotifications,
    bool? orderUpdates,
    bool? promotions,
    bool? recommendations,
    bool? newsletter,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.updateNotificationPreferences - Actualizando preferencias');

      final body = <String, dynamic>{};

      if (emailNotifications != null) body['email_notifications'] = emailNotifications;
      if (pushNotifications != null) body['push_notifications'] = pushNotifications;
      if (smsNotifications != null) body['sms_notifications'] = smsNotifications;
      if (orderUpdates != null) body['order_updates'] = orderUpdates;
      if (promotions != null) body['promotions'] = promotions;
      if (recommendations != null) body['recommendations'] = recommendations;
      if (newsletter != null) body['newsletter'] = newsletter;

      final response = await http.put(
        Uri.parse('$baseUrl/preferences'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('🔔 NotificationService.updateNotificationPreferences - Preferencias actualizadas');
        return true;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ NotificationService.updateNotificationPreferences - Error: $e');
      return false;
    }
  }

  /// Obtener preferencias de notificación
  static Future<Map<String, dynamic>?> getNotificationPreferences() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token no disponible');
      }

      print('🔔 NotificationService.getNotificationPreferences - Obteniendo preferencias');
      
      final response = await http.get(
        Uri.parse('$baseUrl/preferences'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🔔 NotificationService.getNotificationPreferences - Preferencias obtenidas');
        return data;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('❌ NotificationService.getNotificationPreferences - Error: $e');
      return null;
    }
  }

  /// Obtener tipos de notificación disponibles
  static List<Map<String, dynamic>> getNotificationTypes() {
    return [
      {
        'type': 'info',
        'name': 'Información',
        'icon': 'info',
        'color': 'blue',
      },
      {
        'type': 'success',
        'name': 'Éxito',
        'icon': 'check_circle',
        'color': 'green',
      },
      {
        'type': 'warning',
        'name': 'Advertencia',
        'icon': 'warning',
        'color': 'orange',
      },
      {
        'type': 'error',
        'name': 'Error',
        'icon': 'error',
        'color': 'red',
      },
      {
        'type': 'order',
        'name': 'Pedido',
        'icon': 'shopping_cart',
        'color': 'purple',
      },
      {
        'type': 'promotion',
        'name': 'Promoción',
        'icon': 'local_offer',
        'color': 'pink',
      },
      {
        'type': 'recommendation',
        'name': 'Recomendación',
        'icon': 'thumb_up',
        'color': 'indigo',
      },
    ];
  }
}