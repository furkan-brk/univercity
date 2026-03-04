import 'package:equatable/equatable.dart';

enum PostType { video, photo, tweet, blog }
enum PostScope { personal, inUniversity, between }

class Post extends Equatable {
  final String id;
  final String authorId;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String universityId;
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
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    this.authorAvatarUrl,
    required this.universityId,
    required this.type,
    this.content,
    this.mediaUrls = const [],
    this.tags = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.saveCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.scope = PostScope.personal,
    this.isOrganicFeatured = false,
    this.isManualFeatured = false,
    required this.createdAt,
  });

  bool get isFeatured => isOrganicFeatured || isManualFeatured;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['_id'] as String? ?? json['id'] as String,
        authorId: json['author_id'] as String,
        authorUsername: json['author_username'] as String? ?? '',
        authorAvatarUrl: json['author_avatar_url'] as String?,
        universityId: json['university_id'] as String,
        type: _typeFromString(json['type'] as String),
        content: json['content'] as String?,
        mediaUrls: (json['media_urls'] as List<dynamic>?)?.cast<String>() ?? [],
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        likeCount: json['like_count'] as int? ?? 0,
        commentCount: json['comment_count'] as int? ?? 0,
        saveCount: json['save_count'] as int? ?? 0,
        isLiked: json['is_liked'] as bool? ?? false,
        isSaved: json['is_saved'] as bool? ?? false,
        scope: _scopeFromString(json['scope'] as String? ?? 'personal'),
        isOrganicFeatured: json['is_organic_featured'] as bool? ?? false,
        isManualFeatured: json['is_manual_featured'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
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

  @override
  List<Object?> get props => [id, likeCount, commentCount, isLiked, isSaved];
}
