class Club {
  final String id;
  final String name;
  final String description;
  final String universityId;
  final String creatorId;
  final String? avatarUrl;
  final int memberCount;
  final bool isMember;
  final DateTime createdAt;

  Club({
    required this.id,
    required this.name,
    required this.description,
    required this.universityId,
    required this.creatorId,
    this.avatarUrl,
    this.memberCount = 0,
    this.isMember = false,
    required this.createdAt,
  });

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      universityId: json['university_id'] as String? ?? '',
      creatorId: json['creator_id'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      memberCount: json['member_count'] as int? ?? 0,
      isMember: json['is_member'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'university_id': universityId,
        'creator_id': creatorId,
        'avatar_url': avatarUrl,
        'member_count': memberCount,
        'is_member': isMember,
        'created_at': createdAt.toIso8601String(),
      };
}

class ClubMember {
  final String userId;
  final String username;
  final String role;
  final String? avatarUrl;
  final DateTime joinedAt;

  ClubMember({
    required this.userId,
    required this.username,
    required this.role,
    this.avatarUrl,
    required this.joinedAt,
  });

  factory ClubMember.fromJson(Map<String, dynamic> json) {
    return ClubMember(
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? 'member',
      avatarUrl: json['avatar_url'] as String?,
      joinedAt: json['joined_at'] != null
          ? DateTime.parse(json['joined_at'] as String)
          : DateTime.now(),
    );
  }
}
