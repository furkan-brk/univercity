class Comment {
  final String id;
  final String postId;
  final String authorId;
  final String authorUsername;
  final String? authorDisplayName;
  final String? authorAvatarUrl;
  final String content;
  final int likeCount;
  final bool isLiked;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorUsername,
    this.authorDisplayName,
    this.authorAvatarUrl,
    required this.content,
    this.likeCount = 0,
    this.isLiked = false,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      postId: json['post_id'] as String? ?? '',
      authorId: json['author_id'] as String? ?? '',
      authorUsername: json['author_username'] as String? ?? '',
      authorDisplayName: json['author_display_name'] as String?,
      authorAvatarUrl: json['author_avatar_url'] as String?,
      content: json['content'] as String? ?? '',
      likeCount: json['like_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'post_id': postId,
        'author_id': authorId,
        'author_username': authorUsername,
        'author_display_name': authorDisplayName,
        'author_avatar_url': authorAvatarUrl,
        'content': content,
        'like_count': likeCount,
        'is_liked': isLiked,
        'created_at': createdAt.toIso8601String(),
      };

  Comment copyWith({int? likeCount, bool? isLiked}) => Comment(
        id: id,
        postId: postId,
        authorId: authorId,
        authorUsername: authorUsername,
        authorDisplayName: authorDisplayName,
        authorAvatarUrl: authorAvatarUrl,
        content: content,
        likeCount: likeCount ?? this.likeCount,
        isLiked: isLiked ?? this.isLiked,
        createdAt: createdAt,
      );
}
