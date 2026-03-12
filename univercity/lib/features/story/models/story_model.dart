class Story {
  final String id;
  final String authorId;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String authorLevel;
  final String? universityId;
  final String mediaUrl;
  final String type; // 'image' | 'video'
  final int viewCount;
  final bool isViewed;
  final DateTime expiresAt;
  final DateTime createdAt;

  Story({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    this.authorAvatarUrl,
    this.authorLevel = 'newcomer',
    this.universityId,
    required this.mediaUrl,
    required this.type,
    this.viewCount = 0,
    this.isViewed = false,
    required this.expiresAt,
    required this.createdAt,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'] as String? ?? '',
      authorId: json['author_id'] as String? ?? '',
      authorUsername: json['author_username'] as String? ?? '',
      authorAvatarUrl: json['author_avatar_url'] as String?,
      authorLevel: json['author_level'] as String? ?? 'newcomer',
      universityId: json['university_id'] as String?,
      mediaUrl: json['media_url'] as String? ?? '',
      type: json['type'] as String? ?? 'image',
      viewCount: json['view_count'] as int? ?? 0,
      isViewed: json['is_viewed'] as bool? ?? false,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : DateTime.now().add(const Duration(hours: 24)),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author_id': authorId,
        'author_username': authorUsername,
        'author_avatar_url': authorAvatarUrl,
        'author_level': authorLevel,
        'university_id': universityId,
        'media_url': mediaUrl,
        'type': type,
        'view_count': viewCount,
        'is_viewed': isViewed,
        'expires_at': expiresAt.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };
}
