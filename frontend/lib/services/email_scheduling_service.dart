import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class EmailSchedulingService {
  static String get baseUrl => '${ApiConfig.baseUrl}/email-scheduling';

  // ============================================================================
  // 📧 EMAILS PROGRAMADOS
  // ============================================================================

  /// Obtener todos los emails programados
  static Future<List<Map<String, dynamic>>> getScheduledEmails() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/scheduled-emails');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo emails programados: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getScheduledEmails: $e');
      // Retornar datos de ejemplo para desarrollo
      return _getMockScheduledEmails();
    }
  }

  /// Programar un email para envío futuro
  static Future<bool> scheduleEmail(Map<String, dynamic> emailData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/scheduled-emails');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(emailData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error en scheduleEmail: $e');
      return false;
    }
  }

  /// Actualizar un email programado
  static Future<bool> updateScheduledEmail(String emailId, Map<String, dynamic> emailData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/scheduled-emails/$emailId');
      final response = await http.put(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(emailData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updateScheduledEmail: $e');
      return false;
    }
  }

  /// Cancelar un email programado
  static Future<bool> cancelScheduledEmail(String emailId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/scheduled-emails/$emailId/cancel');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en cancelScheduledEmail: $e');
      return false;
    }
  }

  /// Eliminar un email programado
  static Future<bool> deleteScheduledEmail(String emailId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/scheduled-emails/$emailId');
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 204;
    } catch (e) {
      print('Error en deleteScheduledEmail: $e');
      return false;
    }
  }

  // ============================================================================
  // 📢 CAMPAÑAS DE EMAIL
  // ============================================================================

  /// Obtener todas las campañas de email
  static Future<List<Map<String, dynamic>>> getEmailCampaigns() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/campaigns');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo campañas: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getEmailCampaigns: $e');
      // Retornar datos de ejemplo para desarrollo
      return _getMockEmailCampaigns();
    }
  }

  /// Crear una nueva campaña de email
  static Future<bool> createEmailCampaign(Map<String, dynamic> campaignData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/campaigns');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(campaignData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error en createEmailCampaign: $e');
      return false;
    }
  }

  /// Actualizar una campaña existente
  static Future<bool> updateEmailCampaign(String campaignId, Map<String, dynamic> campaignData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/campaigns/$campaignId');
      final response = await http.put(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(campaignData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updateEmailCampaign: $e');
      return false;
    }
  }

  /// Pausar una campaña activa
  static Future<bool> pauseEmailCampaign(String campaignId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/campaigns/$campaignId/pause');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en pauseEmailCampaign: $e');
      return false;
    }
  }

  /// Reanudar una campaña pausada
  static Future<bool> resumeEmailCampaign(String campaignId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/campaigns/$campaignId/resume');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en resumeEmailCampaign: $e');
      return false;
    }
  }

  /// Eliminar una campaña
  static Future<bool> deleteEmailCampaign(String campaignId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/campaigns/$campaignId');
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 204;
    } catch (e) {
      print('Error en deleteEmailCampaign: $e');
      return false;
    }
  }

  // ============================================================================
  // 🔄 FLUJOS AUTOMATIZADOS
  // ============================================================================

  /// Obtener todos los flujos automatizados
  static Future<List<Map<String, dynamic>>> getAutomatedFlows() async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/automated-flows');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo flujos automatizados: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getAutomatedFlows: $e');
      // Retornar datos de ejemplo para desarrollo
      return _getMockAutomatedFlows();
    }
  }

  /// Crear un nuevo flujo automatizado
  static Future<bool> createAutomatedFlow(Map<String, dynamic> flowData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/automated-flows');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(flowData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error en createAutomatedFlow: $e');
      return false;
    }
  }

  /// Actualizar un flujo existente
  static Future<bool> updateAutomatedFlow(String flowId, Map<String, dynamic> flowData) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/automated-flows/$flowId');
      final response = await http.put(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(flowData),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en updateAutomatedFlow: $e');
      return false;
    }
  }

  /// Activar un flujo automatizado
  static Future<bool> activateAutomatedFlow(String flowId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/automated-flows/$flowId/activate');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en activateAutomatedFlow: $e');
      return false;
    }
  }

  /// Desactivar un flujo automatizado
  static Future<bool> deactivateAutomatedFlow(String flowId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/automated-flows/$flowId/deactivate');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en deactivateAutomatedFlow: $e');
      return false;
    }
  }

  /// Eliminar un flujo automatizado
  static Future<bool> deleteAutomatedFlow(String flowId) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final uri = Uri.parse('$baseUrl/automated-flows/$flowId');
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 204;
    } catch (e) {
      print('Error en deleteAutomatedFlow: $e');
      return false;
    }
  }

  // ============================================================================
  // 📊 ESTADÍSTICAS Y REPORTES
  // ============================================================================

  /// Obtener estadísticas de programación
  static Future<Map<String, dynamic>?> getSchedulingStats({
    String? period,
    String? type,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final queryParams = <String, String>{};
      if (period != null) queryParams['period'] = period;
      if (type != null) queryParams['type'] = type;

      final uri = Uri.parse('$baseUrl/stats').replace(queryParameters: queryParams);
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
        throw Exception('Error obteniendo estadísticas: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getSchedulingStats: $e');
      return null;
    }
  }

  /// Obtener historial de envíos programados
  static Future<List<Map<String, dynamic>>> getSchedulingHistory({
    String? emailId,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final token = await AuthService().getValidToken();
      if (token == null) {
        throw Exception('Token de autenticación no válido');
      }

      final queryParams = <String, String>{};
      if (emailId != null) queryParams['email_id'] = emailId;
      if (status != null) queryParams['status'] = status;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final uri = Uri.parse('$baseUrl/history').replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Error obteniendo historial: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getSchedulingHistory: $e');
      return [];
    }
  }

  // ============================================================================
  // 🧪 DATOS DE EJEMPLO PARA DESARROLLO
  // ============================================================================

  static List<Map<String, dynamic>> _getMockScheduledEmails() {
    return [
      {
        'id': 'scheduled_001',
        'subject': '🎉 ¡Tu pedido #WT001 ha sido confirmado!',
        'recipient_count': 1,
        'status': 'scheduled',
        'type': 'one_time',
        'scheduled_date': DateTime.now().add(Duration(hours: 2)).toIso8601String(),
        'template_id': 'order_confirmation',
        'recipients': ['cliente1@email.com'],
      },
      {
        'id': 'scheduled_002',
        'subject': '📦 Actualización de tu envío #WT002',
        'recipient_count': 1,
        'status': 'scheduled',
        'type': 'one_time',
        'scheduled_date': DateTime.now().add(Duration(hours: 4)).toIso8601String(),
        'template_id': 'shipping_update',
        'recipients': ['cliente2@email.com'],
      },
      {
        'id': 'scheduled_003',
        'subject': '⭐ ¿Cómo fue tu experiencia con el pedido #WT003?',
        'recipient_count': 1,
        'status': 'scheduled',
        'type': 'recurring',
        'scheduled_date': DateTime.now().add(Duration(days: 7)).toIso8601String(),
        'template_id': 'review_reminder',
        'recipients': ['cliente3@email.com'],
      },
      {
        'id': 'scheduled_004',
        'subject': '🔥 20% OFF en Vinos Tintos - ¡No te lo pierdas!',
        'recipient_count': 150,
        'status': 'sent',
        'type': 'campaign',
        'scheduled_date': DateTime.now().subtract(Duration(hours: 6)).toIso8601String(),
        'template_id': 'special_offer',
        'recipients': ['cliente4@email.com', 'cliente5@email.com'],
      },
    ];
  }

  static List<Map<String, dynamic>> _getMockEmailCampaigns() {
    return [
      {
        'id': 'campaign_001',
        'name': 'Campaña de Bienvenida',
        'description': 'Emails de bienvenida para nuevos usuarios',
        'status': 'active',
        'progress': 0.75,
        'target_audience': 45,
        'sent_count': 34,
        'open_rate': 0.68,
        'click_rate': 0.23,
        'created_at': DateTime.now().subtract(Duration(days: 3)).toIso8601String(),
      },
      {
        'id': 'campaign_002',
        'name': 'Ofertas de Verano',
        'description': 'Promociones especiales para la temporada',
        'status': 'paused',
        'progress': 0.45,
        'target_audience': 200,
        'sent_count': 90,
        'open_rate': 0.72,
        'click_rate': 0.31,
        'created_at': DateTime.now().subtract(Duration(days: 7)).toIso8601String(),
      },
      {
        'id': 'campaign_003',
        'name': 'Recordatorios de Review',
        'description': 'Solicitar reviews de productos comprados',
        'status': 'completed',
        'progress': 1.0,
        'target_audience': 78,
        'sent_count': 78,
        'open_rate': 0.58,
        'click_rate': 0.19,
        'created_at': DateTime.now().subtract(Duration(days: 14)).toIso8601String(),
      },
    ];
  }

  static List<Map<String, dynamic>> _getMockAutomatedFlows() {
    return [
      {
        'id': 'flow_001',
        'name': 'Flujo de Bienvenida',
        'trigger': 'user_registration',
        'status': 'active',
        'email_count': 23,
        'steps': [
          {'delay': 0, 'template': 'welcome'},
          {'delay': 24, 'template': 'first_purchase_guide'},
          {'delay': 72, 'template': 'product_recommendations'},
        ],
        'created_at': DateTime.now().subtract(Duration(days: 30)).toIso8601String(),
      },
      {
        'id': 'flow_002',
        'name': 'Flujo de Abandono de Carrito',
        'trigger': 'abandoned_cart',
        'status': 'active',
        'email_count': 67,
        'steps': [
          {'delay': 1, 'template': 'cart_reminder'},
          {'delay': 24, 'template': 'cart_discount'},
          {'delay': 72, 'template': 'final_reminder'},
        ],
        'created_at': DateTime.now().subtract(Duration(days: 15)).toIso8601String(),
      },
      {
        'id': 'flow_003',
        'name': 'Flujo de Cumpleaños',
        'trigger': 'birthday',
        'status': 'inactive',
        'email_count': 12,
        'steps': [
          {'delay': 0, 'template': 'birthday_greeting'},
          {'delay': 24, 'template': 'birthday_offer'},
        ],
        'created_at': DateTime.now().subtract(Duration(days: 60)).toIso8601String(),
      },
    ];
  }
} 