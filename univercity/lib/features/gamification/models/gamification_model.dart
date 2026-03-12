import 'package:flutter/material.dart';

/// Backend'den gelen seviye eşik konfigürasyonu.
/// Sabit kodlamak yerine dinamik olarak yüklenebilir.
class LevelThreshold {
  final String key;
  final String title;
  final int minPoints;
  final Color color;
  final IconData icon;

  const LevelThreshold({
    required this.key,
    required this.title,
    required this.minPoints,
    required this.color,
    required this.icon,
  });

  factory LevelThreshold.fromJson(Map<String, dynamic> json) => LevelThreshold(
        key: json['key'] as String,
        title: json['title'] as String? ?? '',
        minPoints: json['min_points'] as int? ?? 0,
        color: Color(json['color'] as int? ?? 0xFF9CA3AF),
        icon: _iconFromString(json['icon'] as String? ?? 'spa'),
      );

  static IconData _iconFromString(String name) {
    switch (name) {
      case 'fire':
        return Icons.local_fire_department;
      case 'star':
        return Icons.star_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      default:
        return Icons.spa_outlined;
    }
  }
}

/// Varsayılan seviye eşikleri — backend'den gelmezse bunlar kullanılır.
class LevelConfig {
  static const List<LevelThreshold> defaults = [
    LevelThreshold(
      key: 'newcomer',
      title: 'Yeni Üye',
      minPoints: 0,
      color: Color(0xFF9CA3AF),
      icon: Icons.spa_outlined,
    ),
    LevelThreshold(
      key: 'active',
      title: 'Aktif',
      minPoints: 100,
      color: Color(0xFF60A5FA),
      icon: Icons.local_fire_department,
    ),
    LevelThreshold(
      key: 'popular',
      title: 'Popüler',
      minPoints: 500,
      color: Color(0xFFA78BFA),
      icon: Icons.star_rounded,
    ),
    LevelThreshold(
      key: 'leader',
      title: 'Lider',
      minPoints: 1000,
      color: Color(0xFFFBBF24),
      icon: Icons.emoji_events_rounded,
    ),
  ];

  final List<LevelThreshold> thresholds;

  const LevelConfig({this.thresholds = defaults});

  factory LevelConfig.fromJson(List<dynamic> json) {
    if (json.isEmpty) return const LevelConfig();
    return LevelConfig(
      thresholds: json
          .map((e) => LevelThreshold.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.minPoints.compareTo(b.minPoints)),
    );
  }

  LevelThreshold getThreshold(String levelKey) {
    return thresholds.firstWhere(
      (t) => t.key == levelKey,
      orElse: () => thresholds.first,
    );
  }

  LevelThreshold? getNextThreshold(int currentPoints) {
    for (final t in thresholds) {
      if (t.minPoints > currentPoints) return t;
    }
    return null;
  }

  double getProgress(int totalPoints) {
    LevelThreshold? current;
    LevelThreshold? next;

    for (int i = 0; i < thresholds.length; i++) {
      if (i + 1 < thresholds.length &&
          totalPoints >= thresholds[i].minPoints &&
          totalPoints < thresholds[i + 1].minPoints) {
        current = thresholds[i];
        next = thresholds[i + 1];
        break;
      }
    }

    if (current == null || next == null) {
      // Maksimum seviyede
      return 1.0;
    }

    final range = next.minPoints - current.minPoints;
    if (range <= 0) return 1.0;
    return ((totalPoints - current.minPoints) / range).clamp(0.0, 1.0);
  }
}

class UserPoints {
  final String userId;
  final int totalPoints;
  final String level;
  final int streakDays;
  final DateTime updatedAt;

  const UserPoints({
    required this.userId,
    required this.totalPoints,
    required this.level,
    this.streakDays = 0,
    required this.updatedAt,
  });

  factory UserPoints.fromJson(Map<String, dynamic> json) {
    final total = json['total_points'] as int? ?? 0;
    // Backend returns level as int (1-5); derive frontend level key from points.
    final levelKey = _levelKeyFromPoints(total);
    return UserPoints(
      userId: json['user_id'] as String? ?? '',
      totalPoints: total,
      level: levelKey,
      streakDays: json['streak_days'] as int? ?? 0,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  /// Maps totalPoints to a frontend LevelConfig threshold key.
  static String _levelKeyFromPoints(int pts) {
    if (pts >= 1000) return 'leader';
    if (pts >= 500) return 'popular';
    if (pts >= 100) return 'active';
    return 'newcomer';
  }

  /// Dinamik config ile seviye bilgilerini al
  String levelTitle([LevelConfig config = const LevelConfig()]) {
    return config.getThreshold(level).title;
  }

  Color levelColor([LevelConfig config = const LevelConfig()]) {
    return config.getThreshold(level).color;
  }

  IconData levelIcon([LevelConfig config = const LevelConfig()]) {
    return config.getThreshold(level).icon;
  }

  double progress([LevelConfig config = const LevelConfig()]) {
    return config.getProgress(totalPoints);
  }

  int pointsToNextLevel([LevelConfig config = const LevelConfig()]) {
    final next = config.getNextThreshold(totalPoints);
    if (next == null) return 0;
    return next.minPoints - totalPoints;
  }

  String nextLevelTitle([LevelConfig config = const LevelConfig()]) {
    final next = config.getNextThreshold(totalPoints);
    if (next == null) return 'Maksimum';
    return next.title;
  }
}

class Badge {
  final String id;
  final String name;
  final String description;
  final String iconUrl;

  /// Backend v2: 'level' | 'içerik' | 'sosyal' | 'streak' | 'general'
  final String category;

  /// Points required to earn this badge.
  final int requiredPoints;

  final bool isEarned;
  final DateTime? earnedAt;

  /// Placeholder for future per-action tracking (not yet from backend).
  final int currentProgress;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    this.iconUrl = '',
    required this.category,
    required this.requiredPoints,
    required this.isEarned,
    this.earnedAt,
    this.currentProgress = 0,
  });

  factory Badge.fromJson(Map<String, dynamic> json) => Badge(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        iconUrl: json['icon_url'] as String? ?? '',
        // Support both old (criteria_type) and new (category) field names
        category: (json['category'] ?? json['criteria_type']) as String? ?? 'general',
        // Support both old (criteria_value) and new (required_points) field names
        requiredPoints:
            (json['required_points'] ?? json['criteria_value']) as int? ?? 0,
        isEarned: json['is_earned'] as bool? ?? false,
        earnedAt: json['earned_at'] != null
            ? DateTime.parse(json['earned_at'] as String)
            : null,
        currentProgress: json['current_progress'] as int? ?? 0,
      );

  double get progressRatio =>
      requiredPoints > 0
          ? (currentProgress / requiredPoints).clamp(0.0, 1.0)
          : 0.0;

  /// Keep old accessor as alias for backward compatibility with BadgesScreen.
  int get criteriaValue => requiredPoints;

  IconData get displayIcon {
    switch (category) {
      case 'içerik':
      case 'post_count':
        return Icons.article;
      case 'sosyal':
      case 'like_received':
        return Icons.favorite;
      case 'comment_count':
        return Icons.chat_bubble;
      case 'follower_count':
        return Icons.people;
      case 'streak':
      case 'login_streak':
        return Icons.local_fire_department;
      case 'level':
        return Icons.emoji_events_rounded;
      default:
        return Icons.military_tech;
    }
  }
}

class LeaderboardEntry {
  final String userId;
  final String username;
  final String? avatarUrl;
  final int totalPoints;
  final String level;
  final int rank;

  const LeaderboardEntry({
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.totalPoints,
    required this.level,
    required this.rank,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    final total = json['total_points'] as int? ?? 0;
    // Backend returns level as int; derive frontend key from points.
    final levelKey = UserPoints._levelKeyFromPoints(total);
    return LeaderboardEntry(
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      totalPoints: total,
      level: levelKey,
      rank: json['rank'] as int? ?? 0,
    );
  }

  Color get levelColor {
    switch (level) {
      case 'newcomer':
        return const Color(0xFF9CA3AF);
      case 'active':
        return const Color(0xFF60A5FA);
      case 'popular':
        return const Color(0xFFA78BFA);
      case 'leader':
        return const Color(0xFFFBBF24);
      default:
        return const Color(0xFF9CA3AF);
    }
  }
}
