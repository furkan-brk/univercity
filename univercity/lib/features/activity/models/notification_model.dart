enum NotificationType { like, comment, follow, mention, eventInvite }

class AppNotification {
  final String id;
  final NotificationType type;
  final String actorId;
  final String actorName;
  final String? actorAvatar;
  final String? targetId;
  final String? targetPreview;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.type,
    required this.actorId,
    required this.actorName,
    this.actorAvatar,
    this.targetId,
    this.targetPreview,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({
    String? id,
    NotificationType? type,
    String? actorId,
    String? actorName,
    String? actorAvatar,
    String? targetId,
    String? targetPreview,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      actorName: actorName ?? this.actorName,
      actorAvatar: actorAvatar ?? this.actorAvatar,
      targetId: targetId ?? this.targetId,
      targetPreview: targetPreview ?? this.targetPreview,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.like,
      ),
      actorId: json['actor_id'] as String? ?? '',
      actorName: json['actor_name'] as String? ?? '',
      actorAvatar: json['actor_avatar'] as String?,
      targetId: json['target_id'] as String?,
      targetPreview: json['target_preview'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'actor_id': actorId,
      'actor_name': actorName,
      'actor_avatar': actorAvatar,
      'target_id': targetId,
      'target_preview': targetPreview,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
    };
  }
}
