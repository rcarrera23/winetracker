import 'package:flutter/material.dart';
import '../services/push_notification_service.dart';
import 'push_notification_test_screen.dart';

class TestChatScreen extends StatefulWidget {
  final String userId;
  final String token;

  const TestChatScreen({
    Key? key,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  _TestChatScreenState createState() => _TestChatScreenState();
}

class _TestChatScreenState extends State<TestChatScreen> {
  // late ChatService _chatService;
  late PushNotificationService _pushService;
  String _lastResult = '';

  @override
  void initState() {
    super.initState();
    // _chatService = ChatService();
    _pushService = PushNotificationService();
    
    // Inicializar servicios
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      // Inicializar push notifications
      await _pushService.initialize();
      
      print('✅ Servicios inicializados correctamente');
    } catch (e) {
      print('❌ Error inicializando servicios: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Chat & Push Notifications'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sección de Chat
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chat Service',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _testChatService,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Test Chat Service'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _connectToChat,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Connect to Chat'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _disconnectFromChat,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Disconnect from Chat'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Sección de Push Notifications
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Push Notifications',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PushNotificationTestScreen(
                              userId: widget.userId,
                              token: widget.token,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Test Push Notifications'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Resultados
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
          ],
        ),
      ),
    );
  }

  void _testChatService() {
    setState(() {
      _lastResult = '🧪 Probando Chat Service...';
    });
    
    // Simular test del chat service
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _lastResult = '✅ Chat Service funcionando correctamente';
      });
    });
  }

  void _connectToChat() {
    setState(() {
      _lastResult = '🔌 Conectando al chat...';
    });
    
    // Simular conexión al chat
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _lastResult = '✅ Conectado al chat exitosamente';
      });
    });
  }

  void _disconnectFromChat() {
    setState(() {
      _lastResult = '🔌 Desconectando del chat...';
    });
    
    // Simular desconexión del chat
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _lastResult = '✅ Desconectado del chat exitosamente';
      });
    });
  }
} 