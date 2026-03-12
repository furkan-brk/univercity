class Club {
  final String id;
  final String name;
  final String description;
  final String? universityId;
  final String? ownerId;
  final String? category;
  final String? logoUrl;
  final bool isOrgAdmin;
  final bool isVerified;
  final int memberCount;
  final bool isMember;
  final DateTime createdAt;

  Club({
    required this.id,
    required this.name,
    required this.description,
    this.universityId,
    this.ownerId,
    this.category,
    this.logoUrl,
    this.isOrgAdmin = false,
    this.isVerified = false,
    this.memberCount = 0,
    this.isMember = false,
    required this.createdAt,
  });

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      universityId: json['university_id'] as String?,
      ownerId: json['owner_id'] as String?,
      category: json['category'] as String?,
      logoUrl: json['logo_url'] as String?,
      isOrgAdmin: json['is_org_admin'] as bool? ?? false,
      isVerified: json['is_verified'] as bool? ?? false,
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
        'owner_id': ownerId,
        'category': category,
        'logo_url': logoUrl,
        'is_org_admin': isOrgAdmin,
        'is_verified': isVerified,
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
