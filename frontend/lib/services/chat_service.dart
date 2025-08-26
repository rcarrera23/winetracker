import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../models/chat.dart';
import 'api_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  static const String baseUrl = 'http://localhost:8000';
  
  // static const FlutterSecureStorage _storage = FlutterSecureStorage();
  // ApiService es estático, no necesitamos instancia
  
  WebSocketChannel? _channel;
  String? _currentSessionId;
  String? _currentUserId;
  // String? _currentToken;
  
  // Callbacks
  Function(ChatMessage)? onMessageReceived;
  Function(String)? onError;
  Function()? onConnectionClosed;
  Function()? onConnectionEstablished;

  /// Conectar al WebSocket
  Future<void> connect(String sessionId, String userId, String token) async {
    try {
      _currentSessionId = sessionId;
      _currentUserId = userId;
      // _currentToken = token;

      final wsUrl = 'ws://localhost:8000/chat/ws/$sessionId';
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      // Escuchar mensajes
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message);
            if (data['type'] == 'message') {
              final chatMessage = ChatMessage.fromJson(data['message']);
              onMessageReceived?.call(chatMessage);
            }
          } catch (e) {
            onError?.call('Error procesando mensaje: $e');
          }
        },
        onError: (error) {
          onError?.call('Error en WebSocket: $error');
        },
        onDone: () {
          onConnectionClosed?.call();
        },
      );

      onConnectionEstablished?.call();
    } catch (e) {
      onError?.call('Error conectando al WebSocket: $e');
    }
  }

  /// Desconectar del WebSocket
  void disconnect() {
    _channel?.sink.close(status.goingAway);
    _channel = null;
  }

  /// Enviar mensaje
  Future<void> sendMessage(String content) async {
    if (_channel != null) {
      final message = {
        'type': 'message',
        'content': content,
        'user_id': _currentUserId,
        'session_id': _currentSessionId,
        // 'token': _currentToken,
      };
      _channel!.sink.add(jsonEncode(message));
    }
  }

  /// Obtener sesiones de chat del usuario
  Future<List<dynamic>?> getUserSessions() async {
    try {
      final response = await ApiService.get('/chat/sessions');

      if (response != null) {
        print('✅ Sesiones de chat obtenidas exitosamente');
        return response['sessions'] ?? [];
      } else {
        print('❌ Error obteniendo sesiones de chat');
        return null;
      }
    } catch (e) {
      print('❌ Error obteniendo sesiones de chat: $e');
      return null;
    }
  }

  /// Crear una nueva sesión de chat
  Future<Map<String, dynamic>?> createChatSession({
    required String subject,
    required String category,
    required String priority,
  }) async {
    try {
      final response = await ApiService.post('/chat/sessions', body: {
        'subject': subject,
        'category': category,
        'priority': priority,
      });

      if (response != null) {
        print('✅ Sesión de chat creada exitosamente');
        return response;
      } else {
        print('❌ Error creando sesión de chat');
        return null;
      }
    } catch (e) {
      print('❌ Error creando sesión de chat: $e');
      return null;
    }
  }

  Future<List<ChatMessage>?> getSessionMessages(String sessionId) async {
    try {
      final response = await ApiService.get('/chat/sessions/$sessionId/messages');
      if (response != null && response['messages'] != null) {
        return (response['messages'] as List)
            .map((message) => ChatMessage.fromJson(message))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo mensajes: $e');
      return null;
    }
  }

  Future<bool> updateSessionStatus(String sessionId, String status) async {
    try {
      final response = await ApiService.put('/chat/sessions/$sessionId/status', body: {
        'status': status,
      });
      return response != null;
    } catch (e) {
      print('Error actualizando estado: $e');
      return false;
    }
  }

  Future<bool> sendAgentMessage(String sessionId, String content) async {
    try {
      final response = await ApiService.post('/chat/sessions/$sessionId/messages', body: {
        'content': content,
        'sender_type': 'agent',
      });
      return response != null;
    } catch (e) {
      print('Error enviando mensaje de agente: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getChatStats() async {
    try {
      return await ApiService.get('/chat/stats');
    } catch (e) {
      print('Error obteniendo estadísticas: $e');
      return null;
    }
  }

  Future<List<ChatSession>?> getActiveSessions() async {
    try {
      final response = await ApiService.get('/chat/sessions/active');
      if (response != null && response['sessions'] != null) {
        return (response['sessions'] as List)
            .map((session) => ChatSession.fromJson(session))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo sesiones activas: $e');
      return null;
    }
  }

  Future<List<ChatSession>?> getSessionsByStatus(String status) async {
    try {
      final response = await ApiService.get('/chat/sessions?status=$status');
      if (response != null && response['sessions'] != null) {
        return (response['sessions'] as List)
            .map((session) => ChatSession.fromJson(session))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo sesiones por estado: $e');
      return null;
    }
  }
} 