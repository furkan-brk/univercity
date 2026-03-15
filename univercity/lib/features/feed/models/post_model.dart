enum PostType { video, photo, tweet, blog }
enum PostScope { personal, inUniversity, between }

class Post {
  final String id;
  final String authorId;
  final String authorUsername;
  final String? authorDisplayName;
  final String? authorAvatarUrl;
  /// Yazarın gamification seviyesi (newcomer / active / popular / leader).
  /// Backend'den gelmezse 'newcomer' varsayılır.
  final String? authorLevel;
  final String? universityId;
  final String? universityName;
  final PostType type;
  final String? content;
  final List<String> mediaUrls;
  final List<String> tags;
  final int likeCount;
  final int commentCount;
  final int saveCount;
  final bool isLiked;
  final bool isSaved;
  final PostScope scope;
  final bool isOrganicFeatured;
  final bool isManualFeatured;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    this.authorDisplayName,
    this.authorAvatarUrl,
    this.authorLevel,
    this.universityId,
    this.universityName,
    required this.type,
    this.content,
    this.mediaUrls = const [],
    this.tags = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.saveCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.scope = PostScope.inUniversity,
    this.isOrganicFeatured = false,
    this.isManualFeatured = false,
    this.latitude,
    this.longitude,
    this.locationName,
    required this.createdAt,
  });

  bool get isFeatured => isOrganicFeatured || isManualFeatured;
  bool get hasLocation => latitude != null && longitude != null;

  Post copyWith({
    String? id,
    String? authorId,
    String? authorUsername,
    String? authorDisplayName,
    String? authorAvatarUrl,
    String? authorLevel,
    String? universityId,
    String? universityName,
    PostType? type,
    String? content,
    List<String>? mediaUrls,
    List<String>? tags,
    int? likeCount,
    int? commentCount,
    int? saveCount,
    bool? isLiked,
    bool? isSaved,
    PostScope? scope,
    bool? isOrganicFeatured,
    bool? isManualFeatured,
    double? latitude,
    double? longitude,
    String? locationName,
    DateTime? createdAt,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorUsername: authorUsername ?? this.authorUsername,
      authorDisplayName: authorDisplayName ?? this.authorDisplayName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      authorLevel: authorLevel ?? this.authorLevel,
      universityId: universityId ?? this.universityId,
      universityName: universityName ?? this.universityName,
      type: type ?? this.type,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      tags: tags ?? this.tags,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      saveCount: saveCount ?? this.saveCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      scope: scope ?? this.scope,
      isOrganicFeatured: isOrganicFeatured ?? this.isOrganicFeatured,
      isManualFeatured: isManualFeatured ?? this.isManualFeatured,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as String? ?? json['_id'] as String? ?? '',
        authorId: json['author_id'] as String? ?? '',
        authorUsername: json['author_username'] as String? ?? '',
        authorDisplayName: json['author_display_name'] as String?,
        authorAvatarUrl: json['author_avatar_url'] as String?,
        authorLevel: json['author_level'] as String?,
        universityId: json['university_id'] as String?,
        universityName: json['university_name'] as String?,
        type: _typeFromString(json['type'] as String? ?? 'tweet'),
        content: json['content'] as String?,
        mediaUrls: (json['media_urls'] as List<dynamic>?)?.cast<String>() ?? [],
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        likeCount: json['like_count'] as int? ?? 0,
        commentCount: json['comment_count'] as int? ?? 0,
        saveCount: json['save_count'] as int? ?? 0,
        isLiked: json['is_liked'] as bool? ?? false,
        isSaved: json['is_saved'] as bool? ?? false,
        scope: _scopeFromString(json['scope'] as String? ?? 'in_university'),
        isOrganicFeatured: json['is_organic_featured'] as bool? ?? false,
        isManualFeatured: json['is_manual_featured'] as bool? ?? false,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        locationName: json['location_name'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );

  static PostType _typeFromString(String s) {
    switch (s) {
      case 'video': return PostType.video;
      case 'photo': return PostType.photo;
      case 'blog': return PostType.blog;
      default: return PostType.tweet;
    }
  }

  static PostScope _scopeFromString(String s) {
    switch (s) {
      case 'in_university': return PostScope.inUniversity;
      case 'between': return PostScope.between;
      default: return PostScope.personal;
    }
  }
}
