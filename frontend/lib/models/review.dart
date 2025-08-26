class Review {
  final String id;
  final String wineId;
  final String userId;
  final String userName;
  final int rating;
  final String comment;
  final String? title;
  final List<String>? tags;
  final bool? wouldRecommend;
  final bool? isVerifiedPurchase;
  final int? helpfulCount;
  final bool? isHelpful;
  final bool? isReported;
  final String? wineName;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.wineId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    this.title,
    this.tags,
    this.wouldRecommend,
    this.isVerifiedPurchase,
    this.helpfulCount,
    this.isHelpful,
    this.isReported,
    this.wineName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      wineId: json['wine_id'] ?? '',
      userId: json['user_id'] ?? '',
      userName: json['user_name'] ?? 'Usuario Anónimo',
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
      title: json['title'],
      tags: json['tags'] != null 
          ? List<String>.from(json['tags']) 
          : null,
      wouldRecommend: json['would_recommend'],
      isVerifiedPurchase: json['is_verified_purchase'],
      helpfulCount: json['helpful_count'],
      isHelpful: json['is_helpful'],
      isReported: json['is_reported'],
      wineName: json['wine_name'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wine_id': wineId,
      'user_id': userId,
      'user_name': userName,
      'rating': rating,
      'comment': comment,
      'title': title,
      'tags': tags,
      'would_recommend': wouldRecommend,
      'is_verified_purchase': isVerifiedPurchase,
      'helpful_count': helpfulCount,
      'is_helpful': isHelpful,
      'is_reported': isReported,
      'wine_name': wineName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Copiar review con nuevos valores
  Review copyWith({
    String? id,
    String? wineId,
    String? userId,
    String? userName,
    int? rating,
    String? comment,
    String? title,
    List<String>? tags,
    bool? wouldRecommend,
    bool? isVerifiedPurchase,
    int? helpfulCount,
    bool? isHelpful,
    bool? isReported,
    String? wineName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Review(
      id: id ?? this.id,
      wineId: wineId ?? this.wineId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      title: title ?? this.title,
      tags: tags ?? this.tags,
      wouldRecommend: wouldRecommend ?? this.wouldRecommend,
      isVerifiedPurchase: isVerifiedPurchase ?? this.isVerifiedPurchase,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isHelpful: isHelpful ?? this.isHelpful,
      isReported: isReported ?? this.isReported,
      wineName: wineName ?? this.wineName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Verificar si el review es válido
  bool get isValid {
    return rating >= 1 && 
           rating <= 5 && 
           comment.trim().isNotEmpty &&
           comment.trim().length >= 10;
  }

  /// Obtener resumen corto del comentario
  String get shortComment {
    if (comment.length <= 100) return comment;
    return '${comment.substring(0, 100).trim()}...';
  }

  /// Obtener etiquetas como string separado por comas
  String get tagsString {
    return tags?.join(', ') ?? '';
  }

  /// Verificar si el review tiene etiquetas
  bool get hasTags {
    return tags != null && tags!.isNotEmpty;
  }
} 