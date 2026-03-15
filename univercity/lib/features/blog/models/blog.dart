class Blog {
  final String id;
  final String authorId;
  final String authorUsername;
  final String authorDisplayName;
  final String? authorAvatarUrl;
  final String title;
  final String content;
  final String? summary;
  final String? coverImageUrl;
  final String category;
  final List<String> tags;
  final int readTimeMinutes;
  final int likeCount;
  final int commentCount;
  final int saveCount;
  final bool isLiked;
  final bool isSaved;
  final bool isPublished;
  final String? universityId;
  final String? universityName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Blog({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    required this.authorDisplayName,
    this.authorAvatarUrl,
    required this.title,
    required this.content,
    this.summary,
    this.coverImageUrl,
    this.category = 'general',
    this.tags = const [],
    this.readTimeMinutes = 1,
    this.likeCount = 0,
    this.commentCount = 0,
    this.saveCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isPublished = true,
    this.universityId,
    this.universityName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Blog.fromJson(Map<String, dynamic> json) => Blog(
        id: json['id'] as String? ?? '',
        authorId: json['author_id'] as String? ?? '',
        authorUsername: json['author_username'] as String? ?? '',
        authorDisplayName: json['author_display_name'] as String? ?? '',
        authorAvatarUrl: json['author_avatar_url'] as String?,
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        summary: json['summary'] as String?,
        coverImageUrl: json['cover_image_url'] as String?,
        category: json['category'] as String? ?? 'general',
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        readTimeMinutes: json['read_time_minutes'] as int? ?? 1,
        likeCount: json['like_count'] as int? ?? 0,
        commentCount: json['comment_count'] as int? ?? 0,
        saveCount: json['save_count'] as int? ?? 0,
        isLiked: json['is_liked'] as bool? ?? false,
        isSaved: json['is_saved'] as bool? ?? false,
        isPublished: json['is_published'] as bool? ?? true,
        universityId: json['university_id'] as String?,
        universityName: json['university_name'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'author_id': authorId,
        'author_username': authorUsername,
        'author_display_name': authorDisplayName,
        'author_avatar_url': authorAvatarUrl,
        'title': title,
        'content': content,
        'summary': summary,
        'cover_image_url': coverImageUrl,
        'category': category,
        'tags': tags,
        'read_time_minutes': readTimeMinutes,
        'like_count': likeCount,
        'comment_count': commentCount,
        'save_count': saveCount,
        'is_liked': isLiked,
        'is_saved': isSaved,
        'is_published': isPublished,
        'university_id': universityId,
        'university_name': universityName,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  Blog copyWith({
    String? id,
    String? authorId,
    String? authorUsername,
    String? authorDisplayName,
    String? authorAvatarUrl,
    String? title,
    String? content,
    String? summary,
    String? coverImageUrl,
    String? category,
    List<String>? tags,
    int? readTimeMinutes,
    int? likeCount,
    int? commentCount,
    int? saveCount,
    bool? isLiked,
    bool? isSaved,
    bool? isPublished,
    String? universityId,
    String? universityName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Blog(
        id: id ?? this.id,
        authorId: authorId ?? this.authorId,
        authorUsername: authorUsername ?? this.authorUsername,
        authorDisplayName: authorDisplayName ?? this.authorDisplayName,
        authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
        title: title ?? this.title,
        content: content ?? this.content,
        summary: summary ?? this.summary,
        coverImageUrl: coverImageUrl ?? this.coverImageUrl,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        readTimeMinutes: readTimeMinutes ?? this.readTimeMinutes,
        likeCount: likeCount ?? this.likeCount,
        commentCount: commentCount ?? this.commentCount,
        saveCount: saveCount ?? this.saveCount,
        isLiked: isLiked ?? this.isLiked,
        isSaved: isSaved ?? this.isSaved,
        isPublished: isPublished ?? this.isPublished,
        universityId: universityId ?? this.universityId,
        universityName: universityName ?? this.universityName,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
