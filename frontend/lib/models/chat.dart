enum MessageType { text, image, file, system }

enum ChatStatus { open, waiting, inProgress, resolved, closed }

enum PriorityLevel { low, medium, high, urgent }

class ChatSession {
  final String id;
  final String userId;
  final String? agentId;
  final ChatStatus status;
  final PriorityLevel priority;
  final String subject;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final int? rating;
  final String? notes;
  final int messageCount;
  final int unreadCount;

  ChatSession({
    required this.id,
    required this.userId,
    this.agentId,
    required this.status,
    required this.priority,
    required this.subject,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
    this.rating,
    this.notes,
    required this.messageCount,
    required this.unreadCount,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'],
      userId: json['user_id'],
      agentId: json['agent_id'],
      status: ChatStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => ChatStatus.open,
      ),
      priority: PriorityLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['priority'],
        orElse: () => PriorityLevel.medium,
      ),
      subject: json['subject'],
      category: json['category'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      resolvedAt: json['resolved_at'] != null 
          ? DateTime.parse(json['resolved_at']) 
          : null,
      rating: json['rating'],
      notes: json['notes'],
      messageCount: json['message_count'] ?? 0,
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'agent_id': agentId,
      'status': status.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'subject': subject,
      'category': category,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'rating': rating,
      'notes': notes,
      'message_count': messageCount,
      'unread_count': unreadCount,
    };
  }
}

class ChatMessage {
  final String id;
  final String sessionId;
  final String senderId;
  final String senderType;
  final MessageType messageType;
  final String content;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime? readAt;

  ChatMessage({
    required this.id,
    required this.sessionId,
    required this.senderId,
    required this.senderType,
    required this.messageType,
    required this.content,
    this.metadata,
    required this.createdAt,
    this.readAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      sessionId: json['session_id'],
      senderId: json['sender_id'],
      senderType: json['sender_type'],
      messageType: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == json['message_type'],
        orElse: () => MessageType.text,
      ),
      content: json['content'],
      metadata: json['metadata'] != null 
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      readAt: json['read_at'] != null 
          ? DateTime.parse(json['read_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'sender_id': senderId,
      'sender_type': senderType,
      'message_type': messageType.toString().split('.').last,
      'content': content,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
    };
  }

  bool get isFromUser => senderType == 'user';
  bool get isFromAgent => senderType == 'agent';
  bool get isFromSystem => senderType == 'system';
  bool get isRead => readAt != null;
}

class ChatSessionCreate {
  final String userId;
  final String subject;
  final String category;
  final PriorityLevel priority;
  final String initialMessage;

  ChatSessionCreate({
    required this.userId,
    required this.subject,
    required this.category,
    this.priority = PriorityLevel.medium,
    required this.initialMessage,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'subject': subject,
      'category': category,
      'priority': priority.toString().split('.').last,
      'initial_message': initialMessage,
    };
  }
}

class ChatMessageCreate {
  final String sessionId;
  final String senderId;
  final String senderType;
  final MessageType messageType;
  final String content;
  final Map<String, dynamic>? metadata;

  ChatMessageCreate({
    required this.sessionId,
    required this.senderId,
    required this.senderType,
    this.messageType = MessageType.text,
    required this.content,
    this.metadata,
  });

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'sender_id': senderId,
      'sender_type': senderType,
      'message_type': messageType.toString().split('.').last,
      'content': content,
      'metadata': metadata,
    };
  }
}

class ChatSessionListResponse {
  final List<ChatSession> sessions;
  final int totalCount;
  final int openCount;
  final int waitingCount;

  ChatSessionListResponse({
    required this.sessions,
    required this.totalCount,
    required this.openCount,
    required this.waitingCount,
  });

  factory ChatSessionListResponse.fromJson(Map<String, dynamic> json) {
    return ChatSessionListResponse(
      sessions: (json['sessions'] as List)
          .map((session) => ChatSession.fromJson(session))
          .toList(),
      totalCount: json['total_count'],
      openCount: json['open_count'],
      waitingCount: json['waiting_count'],
    );
  }
}

class ChatMessageListResponse {
  final List<ChatMessage> messages;
  final int totalCount;
  final ChatSession sessionInfo;

  ChatMessageListResponse({
    required this.messages,
    required this.totalCount,
    required this.sessionInfo,
  });

  factory ChatMessageListResponse.fromJson(Map<String, dynamic> json) {
    return ChatMessageListResponse(
      messages: (json['messages'] as List)
          .map((message) => ChatMessage.fromJson(message))
          .toList(),
      totalCount: json['total_count'],
      sessionInfo: ChatSession.fromJson(json['session_info']),
    );
  }
}

// WebSocket message models
class WebSocketMessage {
  final String type;
  final String? messageId;
  final String? sessionId;
  final String? senderId;
  final String? senderType;
  final String? content;
  final DateTime? timestamp;
  final Map<String, dynamic>? metadata;
  final String? message;
  final String? messageType;
  final String? status;
  final String? agentId;

  WebSocketMessage({
    required this.type,
    this.messageId,
    this.sessionId,
    this.senderId,
    this.senderType,
    this.content,
    this.timestamp,
    this.metadata,
    this.message,
    this.messageType,
    this.status,
    this.agentId,
  });

  factory WebSocketMessage.fromJson(Map<String, dynamic> json) {
    return WebSocketMessage(
      type: json['type'],
      messageId: json['message_id'],
      sessionId: json['session_id'],
      senderId: json['sender_id'],
      senderType: json['sender_type'],
      content: json['content'],
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : null,
      metadata: json['metadata'] != null 
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      message: json['message'],
      messageType: json['message_type'],
      status: json['status'],
      agentId: json['agent_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'message_id': messageId,
      'session_id': sessionId,
      'sender_id': senderId,
      'sender_type': senderType,
      'content': content,
      'timestamp': timestamp?.toIso8601String(),
      'metadata': metadata,
      'message': message,
      'message_type': messageType,
      'status': status,
      'agent_id': agentId,
    };
  }

  bool get isChatMessage => type == 'chat_message';
  bool get isSystemMessage => type == 'system';
  bool get isSystemNotification => type == 'system_message';
  bool get isStatusChange => type == 'session_status_change';
  bool get isError => type == 'error';
} 