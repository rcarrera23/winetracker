import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final String sessionId;
  final String userId;
  final String token;

  const ChatScreen({
    Key? key,
    required this.sessionId,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _setupChatService();
    _loadMessages();
    _connectToWebSocket();
  }

  void _setupChatService() {
    _chatService.onMessageReceived = (ChatMessage message) {
      // TODO: Implementar manejo de mensajes
      print('Mensaje recibido: ${message.content}');
    };
    // _chatService.onConnectionStatusChanged = _handleConnectionStatusChanged;
    _chatService.onError = _handleError;
  }

  Future<void> _loadMessages() async {
    try {
      final messagesResponse = await _chatService.getSessionMessages(widget.sessionId);
      
      if (messagesResponse != null) {
        setState(() {
          _messages = messagesResponse; // messagesResponse.messages;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No se pudieron cargar los mensajes';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando mensajes: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _connectToWebSocket() async {
    try {
      // TODO: Implementar conexión WebSocket
      final connected = true; // await _chatService.connectToChat(widget.sessionId, widget.userId, widget.token);
      
      if (connected) {
        setState(() {
          _isConnected = true;
        });
      } else {
        // TODO: Implementar obtención de información de sesión
        // final sessionInfo = await _chatService.getSessionInfo(widget.sessionId);
        // if (sessionInfo != null) {
        //   setState(() {
        //     _isConnected = true;
        //   });
        // }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error conectando al chat: $e';
      });
    }
  }

  void _handleError(String error) {
    setState(() {
      _errorMessage = error;
    });
  }

  // void _handleConnectionStatusChanged(String status) {
  //   setState(() {
  //     _isConnected = status == 'connected';
  //   });
  // }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final message = _messageController.text.trim();
    _messageController.clear();

    // Agregar mensaje localmente
    final chatMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: widget.sessionId,
      senderId: widget.userId,
      senderType: 'user',
      messageType: MessageType.text,
      content: message,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.add(chatMessage);
    });

    _scrollToBottom();

    try {
      // TODO: Implementar envío de mensaje
      // await _chatService.sendMessage(message);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error enviando mensaje: $e';
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat - Sesión ${widget.sessionId}'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isConnected ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _isConnected ? 'Conectado' : 'Desconectado',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Mensajes
          Expanded(
            child: _isLoading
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
                          ],
                        ),
                      )
                    : _messages.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No hay mensajes aún',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[index];
                              final isFromMe = message.senderId == widget.userId;
                              
                              return _buildMessageBubble(message, isFromMe);
                            },
                          ),
          ),
          
          // Input de mensaje
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isFromMe) {
    final isFromSystem = message.senderId == 'system';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: isFromMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isFromMe && !isFromSystem) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey.shade300,
              child: Text(
                message.senderId.isNotEmpty 
                    ? message.senderId.substring(0, 1).toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isFromSystem
                    ? Colors.grey.shade100
                    : isFromMe
                        ? Colors.deepPurple
                        : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isFromMe && !isFromSystem)
                    Text(
                      message.senderId,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: isFromMe ? Colors.white : Colors.grey.shade700,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    message.content,
                    style: TextStyle(
                      color: isFromSystem
                          ? Colors.grey.shade700
                          : isFromMe
                              ? Colors.white
                              : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTimestamp(message.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: isFromSystem
                          ? Colors.grey.shade500
                          : isFromMe
                              ? Colors.white.withValues(alpha: 0.7)
                              : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isFromMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.deepPurple,
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    // _chatService.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
} 