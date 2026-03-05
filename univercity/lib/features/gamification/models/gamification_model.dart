import 'package:flutter/material.dart';

class UserPoints {
  final String userId;
  final int totalPoints;
  final String level;
  final DateTime updatedAt;

  const UserPoints({
    required this.userId,
    required this.totalPoints,
    required this.level,
    required this.updatedAt,
  });

  factory UserPoints.fromJson(Map<String, dynamic> json) => UserPoints(
        userId: json['user_id'] as String,
        totalPoints: json['total_points'] as int? ?? 0,
        level: json['level'] as String? ?? 'newcomer',
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );

  String get levelTitle {
    switch (level) {
      case 'newcomer':
        return 'Yeni Uye';
      case 'active':
        return 'Aktif';
      case 'popular':
        return 'Populer';
      case 'leader':
        return 'Lider';
      default:
        return 'Yeni Uye';
    }
  }

  Color get levelColor {
    switch (level) {
      case 'newcomer':
        return Colors.grey;
      case 'active':
        return Colors.blue;
      case 'popular':
        return Colors.purple;
      case 'leader':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData get levelIcon {
    switch (level) {
      case 'newcomer':
        return Icons.fiber_new;
      case 'active':
        return Icons.local_fire_department;
      case 'popular':
        return Icons.star;
      case 'leader':
        return Icons.emoji_events;
      default:
        return Icons.fiber_new;
    }
  }

  double get progress {
    if (totalPoints < 100) return totalPoints / 100;
    if (totalPoints < 500) return (totalPoints - 100) / 400;
    if (totalPoints < 1000) return (totalPoints - 500) / 500;
    return 1.0;
  }

  int get pointsToNextLevel {
    if (totalPoints < 100) return 100 - totalPoints;
    if (totalPoints < 500) return 500 - totalPoints;
    if (totalPoints < 1000) return 1000 - totalPoints;
    return 0;
  }

  String get nextLevelTitle {
    if (totalPoints < 100) return 'Aktif';
    if (totalPoints < 500) return 'Populer';
    if (totalPoints < 1000) return 'Lider';
    return 'Maksimum';
  }
}

class Badge {
  final String id;
  final String name;
  final String description;
  final String? iconUrl;
  final String criteriaType;
  final int criteriaValue;
  final bool isEarned;
  final DateTime? earnedAt;
  final int currentProgress;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    this.iconUrl,
    required this.criteriaType,
    required this.criteriaValue,
    required this.isEarned,
    this.earnedAt,
    this.currentProgress = 0,
  });

  factory Badge.fromJson(Map<String, dynamic> json) => Badge(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        iconUrl: json['icon_url'] as String?,
        criteriaType: json['criteria_type'] as String? ?? '',
        criteriaValue: json['criteria_value'] as int? ?? 0,
        isEarned: json['is_earned'] as bool? ?? false,
        earnedAt: json['earned_at'] != null
            ? DateTime.parse(json['earned_at'] as String)
            : null,
        currentProgress: json['current_progress'] as int? ?? 0,
      );

  double get progressRatio =>
      criteriaValue > 0 ? (currentProgress / criteriaValue).clamp(0.0, 1.0) : 0.0;

  IconData get displayIcon {
    switch (criteriaType) {
      case 'post_count':
        return Icons.article;
      case 'like_received':
        return Icons.favorite;
      case 'comment_count':
        return Icons.chat_bubble;
      case 'follower_count':
        return Icons.people;
      case 'login_streak':
        return Icons.calendar_today;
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

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        userId: json['user_id'] as String,
        username: json['username'] as String? ?? '',
        avatarUrl: json['avatar_url'] as String?,
        totalPoints: json['total_points'] as int? ?? 0,
        level: json['level'] as String? ?? 'newcomer',
        rank: json['rank'] as int? ?? 0,
      );

  Color get levelColor {
    switch (level) {
      case 'newcomer':
        return Colors.grey;
      case 'active':
        return Colors.blue;
      case 'popular':
        return Colors.purple;
      case 'leader':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
