import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class ChatSessionsScreen extends StatefulWidget {
  final String userId;
  final String token;

  const ChatSessionsScreen({
    Key? key,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  State<ChatSessionsScreen> createState() => _ChatSessionsScreenState();
}

class _ChatSessionsScreenState extends State<ChatSessionsScreen> {
  final ChatService _chatService = ChatService();
  List<ChatSession> _sessions = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final sessions = await _chatService.getUserSessions();

      if (sessions != null) {
        setState(() {
          _sessions = sessions.map((session) => ChatSession.fromJson(session)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error cargando sesiones';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _createNewSession() async {
    final subjectController = TextEditingController();
    String selectedCategory = 'general';
    PriorityLevel selectedPriority = PriorityLevel.medium;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Sesión de Chat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(
                labelText: 'Asunto',
                hintText: 'Describe tu consulta...',
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General')),
                DropdownMenuItem(value: 'technical', child: Text('Técnico')),
                DropdownMenuItem(value: 'billing', child: Text('Facturación')),
                DropdownMenuItem(value: 'support', child: Text('Soporte')),
              ],
              onChanged: (value) {
                if (value != null) selectedCategory = value;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<PriorityLevel>(
              value: selectedPriority,
              decoration: const InputDecoration(labelText: 'Prioridad'),
              items: const [
                DropdownMenuItem(value: PriorityLevel.low, child: Text('Baja')),
                DropdownMenuItem(value: PriorityLevel.medium, child: Text('Media')),
                DropdownMenuItem(value: PriorityLevel.high, child: Text('Alta')),
                DropdownMenuItem(value: PriorityLevel.urgent, child: Text('Urgente')),
              ],
              onChanged: (value) {
                if (value != null) selectedPriority = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (subjectController.text.trim().isNotEmpty) {
                Navigator.of(context).pop();
                await _createSession(
                  subjectController.text.trim(),
                  selectedCategory,
                  selectedPriority,
                );
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  Future<void> _createSession(String subject, String category, PriorityLevel priority) async {
    try {
      // TODO: Implementar creación de sesión
      final newSession = await _chatService.createChatSession(
        subject: subject,
        category: category,
        priority: priority.toString().split('.').last,
      );

      if (newSession != null) {
        // Navegar a la nueva sesión
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                sessionId: newSession['id'] ?? 'test-session',
                userId: widget.userId,
                token: widget.token,
                // sessionInfo: newSession,
              ),
            ),
          );
        }

        // Recargar sesiones
        _loadSessions();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creando sesión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Chats'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSessions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadSessions,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _sessions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No tienes chats aún',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Crea una nueva sesión para comenzar',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _sessions.length,
                      itemBuilder: (context, index) {
                        final session = _sessions[index];
                        return _buildSessionCard(session);
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewSession,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSessionCard(ChatSession session) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(session.status),
          child: Icon(
            _getStatusIcon(session.status),
            color: Colors.white,
          ),
        ),
        title: Text(
          session.subject,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(session.category),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(session.priority),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getPriorityText(session.priority),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(session.createdAt),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.grey.shade400,
          size: 16,
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                sessionId: session.id,
                userId: widget.userId,
                token: widget.token,
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(ChatStatus status) {
    switch (status) {
      case ChatStatus.open:
        return Colors.blue;
      case ChatStatus.waiting:
        return Colors.orange;
      case ChatStatus.inProgress:
        return Colors.green;
      case ChatStatus.resolved:
        return Colors.grey;
      case ChatStatus.closed:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(ChatStatus status) {
    switch (status) {
      case ChatStatus.open:
        return Icons.chat_bubble_outline;
      case ChatStatus.waiting:
        return Icons.schedule;
      case ChatStatus.inProgress:
        return Icons.support_agent;
      case ChatStatus.resolved:
        return Icons.check_circle;
      case ChatStatus.closed:
        return Icons.close;
    }
  }

  Color _getPriorityColor(PriorityLevel priority) {
    switch (priority) {
      case PriorityLevel.low:
        return Colors.green;
      case PriorityLevel.medium:
        return Colors.orange;
      case PriorityLevel.high:
        return Colors.red;
      case PriorityLevel.urgent:
        return Colors.purple;
    }
  }

  String _getPriorityText(PriorityLevel priority) {
    switch (priority) {
      case PriorityLevel.low:
        return 'Baja';
      case PriorityLevel.medium:
        return 'Media';
      case PriorityLevel.high:
        return 'Alta';
      case PriorityLevel.urgent:
        return 'Urgente';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Ahora';
    }
  }
} 