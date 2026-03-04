import 'package:equatable/equatable.dart';

enum UserRole { user, verified, orgAdmin, superAdmin }

class AppUser extends Equatable {
  final String id;
  final String email;
  final String? uniEmail;
  final bool uniEmailVerified;
  final String username;
  final String displayName;
  final String? bio;
  final String? avatarUrl;
  final String? universityId;
  final String? universityName;
  final String? universityDomain;
  final UserRole role;
  final int followers;
  final int following;
  final int posts;

  const AppUser({
    required this.id,
    required this.email,
    this.uniEmail,
    this.uniEmailVerified = false,
    required this.username,
    required this.displayName,
    this.bio,
    this.avatarUrl,
    this.universityId,
    this.universityName,
    this.universityDomain,
    this.role = UserRole.user,
    this.followers = 0,
    this.following = 0,
    this.posts = 0,
  });

  bool get isEduUser => uniEmailVerified && universityDomain != null;
  bool get canAccessBetween => isEduUser;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      email: json['email'] as String,
      uniEmail: json['uni_email'] as String?,
      uniEmailVerified: json['uni_email_verified'] as bool? ?? false,
      username: json['username'] as String,
      displayName: json['display_name'] as String? ?? json['username'] as String,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      universityId: json['university_id'] as String?,
      universityName: json['university_name'] as String?,
      universityDomain: json['university_domain'] as String?,
      role: _roleFromString(json['role'] as String? ?? 'user'),
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      posts: json['posts'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'uni_email': uniEmail,
        'uni_email_verified': uniEmailVerified,
        'username': username,
        'display_name': displayName,
        'bio': bio,
        'avatar_url': avatarUrl,
        'university_id': universityId,
        'university_name': universityName,
        'university_domain': universityDomain,
        'role': role.name,
        'followers': followers,
        'following': following,
        'posts': posts,
      };

  AppUser copyWith({
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? uniEmail,
    bool? uniEmailVerified,
    String? universityId,
    String? universityName,
    String? universityDomain,
  }) {
    return AppUser(
      id: id,
      email: email,
      uniEmail: uniEmail ?? this.uniEmail,
      uniEmailVerified: uniEmailVerified ?? this.uniEmailVerified,
      username: username,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      universityId: universityId ?? this.universityId,
      universityName: universityName ?? this.universityName,
      universityDomain: universityDomain ?? this.universityDomain,
      role: role,
      followers: followers,
      following: following,
      posts: posts,
    );
  }

  static UserRole _roleFromString(String s) {
    switch (s) {
      case 'verified': return UserRole.verified;
      case 'org_admin': return UserRole.orgAdmin;
      case 'super_admin': return UserRole.superAdmin;
      default: return UserRole.user;
    }
  }

  @override
  List<Object?> get props => [id, email, username, role, universityId];
}

class University {
  final String id;
  final String name;
  final String shortName;
  final String domain;
  final String? city;
  final String? logoUrl;

  const University({
    required this.id,
    required this.name,
    required this.shortName,
    required this.domain,
    this.city,
    this.logoUrl,
  });

  factory University.fromJson(Map<String, dynamic> json) => University(
        id: json['id'] as String,
        name: json['name'] as String,
        shortName: json['short_name'] as String? ?? '',
        domain: json['domain'] as String,
        city: json['city'] as String?,
        logoUrl: json['logo_url'] as String?,
      );

  /// Detect university name from email domain (client-side, no network needed)
  static String? nameFromEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return null;
    return _domainToName[parts[1].toLowerCase()];
  }

  static String? domainFromEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return null;
    final domain = parts[1].toLowerCase();
    return domain.endsWith('.edu.tr') ? domain : null;
  }

  // Client-side domain → university name map (extended on server)
  static const Map<String, String> _domainToName = {
    'isik.edu.tr': 'Işık Üniversitesi',
    'yildiz.edu.tr': 'Yıldız Teknik Üniversitesi',
    'itu.edu.tr': 'İstanbul Teknik Üniversitesi',
    'boun.edu.tr': 'Boğaziçi Üniversitesi',
    'metu.edu.tr': 'Orta Doğu Teknik Üniversitesi',
    'hacettepe.edu.tr': 'Hacettepe Üniversitesi',
    'ankara.edu.tr': 'Ankara Üniversitesi',
    'ege.edu.tr': 'Ege Üniversitesi',
    'deu.edu.tr': 'Dokuz Eylül Üniversitesi',
    'sabanciuniv.edu.tr': 'Sabancı Üniversitesi',
    'ku.edu.tr': 'Koç Üniversitesi',
    'bilkent.edu.tr': 'Bilkent Üniversitesi',
    'gazi.edu.tr': 'Gazi Üniversitesi',
    'marmara.edu.tr': 'Marmara Üniversitesi',
    'istanbul.edu.tr': 'İstanbul Üniversitesi',
    'ogr.itu.edu.tr': 'İstanbul Teknik Üniversitesi',
  };
}
