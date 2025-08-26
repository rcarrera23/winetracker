import 'package:flutter/material.dart';
import '../services/push_notification_service.dart';
import '../services/api_service.dart';

class PushNotificationTestScreen extends StatefulWidget {
  final String userId;
  final String token;

  const PushNotificationTestScreen({
    Key? key,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  _PushNotificationTestScreenState createState() => _PushNotificationTestScreenState();
}

class _PushNotificationTestScreenState extends State<PushNotificationTestScreen> {
  late PushNotificationService _pushService;
  String _lastResult = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _pushService = PushNotificationService();
    _initializePushService();
  }

  Future<void> _initializePushService() async {
    try {
      await _pushService.initialize();
      
      print('✅ PushNotificationService inicializado correctamente');
    } catch (e) {
      print('❌ Error inicializando PushNotificationService: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Push Notifications'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Token Management
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Token Management',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _registerToken,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Register Token'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _unregisterToken,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Unregister Token'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Test Notifications
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test Notifications',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _sendTestNotification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Send Test Notification'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _sendChatNotification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Send Chat Notification'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _getNotificationStats,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Get Notification Stats'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Results
            if (_lastResult.isNotEmpty)
              Card(
                color: Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Último Resultado:',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_lastResult),
                    ],
                  ),
                ),
              ),
            
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _registerToken() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Registrando token...';
    });

    try {
      final success = await _pushService.registerDeviceToken(
        widget.userId,
        'test-fcm-token-${DateTime.now().millisecondsSinceEpoch}',
      );

      setState(() {
        _lastResult = success 
            ? '✅ Token registrado exitosamente'
            : '❌ Error registrando token';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _unregisterToken() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Desregistrando token...';
    });

    try {
      final success = await _pushService.unregisterDeviceToken(
        widget.userId,
        'test-fcm-token-${DateTime.now().millisecondsSinceEpoch}',
      );

      setState(() {
        _lastResult = success 
            ? '✅ Token desregistrado exitosamente'
            : '❌ Error desregistrando token';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _sendTestNotification() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Enviando notificación de prueba...';
    });

    try {
      final success = await _pushService.sendTestNotification(
        widget.userId,
        'Test Notification',
        'Esta es una notificación de prueba',
      );

      setState(() {
        _lastResult = success 
            ? '✅ Notificación de prueba enviada exitosamente'
            : '❌ Error enviando notificación de prueba';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _sendChatNotification() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Enviando notificación de chat...';
    });

    try {
      final response = await ApiService.post(
        '/push-notifications/chat-notification',
        body: {
          'user_id': widget.userId,
          'title': 'Nuevo mensaje de chat',
          'body': 'Tienes un nuevo mensaje en el chat de soporte',
          'session_id': 'test-session-${DateTime.now().millisecondsSinceEpoch}',
        },
      );

      if (response != null) {
        setState(() {
          _lastResult = '✅ Notificación de chat enviada correctamente';
        });
      } else {
        setState(() {
          _lastResult = '❌ Error enviando notificación de chat';
        });
      }
    } catch (e) {
      setState(() {
        _lastResult = '❌ Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getNotificationStats() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Obteniendo estadísticas...';
    });

    try {
      final response = await ApiService.get('/push-notifications/stats/${widget.userId}');

      if (response != null) {
        final data = response;
        setState(() {
          _lastResult = '📊 Estadísticas:\n'
              'Total enviadas: ${data['total_sent'] ?? 0}\n'
              'Exitosas: ${data['successful'] ?? 0}\n'
              'Fallidas: ${data['failed'] ?? 0}';
        });
      } else {
        setState(() {
          _lastResult = '❌ Error obteniendo estadísticas';
        });
      }
    } catch (e) {
      setState(() {
        _lastResult = '❌ Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
} 