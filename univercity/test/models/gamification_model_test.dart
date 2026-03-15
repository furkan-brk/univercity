import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

void main() {
  // ---------------------------------------------------------------------------
  // UserPoints
  // ---------------------------------------------------------------------------
  group('UserPoints.fromJson', () {
    test('parses fields and derives level from points', () {
      final json = <String, dynamic>{
        'user_id': 'user-1',
        'total_points': 250,
        'streak_days': 5,
        'updated_at': '2026-03-14T12:00:00Z',
      };

      final pts = UserPoints.fromJson(json);

      expect(pts.userId, 'user-1');
      expect(pts.totalPoints, 250);
      expect(pts.level, 'active'); // 100-499 => active
      expect(pts.streakDays, 5);
      expect(pts.updatedAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('derives newcomer level for 0 points', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 0,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.level, 'newcomer');
    });

    test('derives active level for 100 points', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 100,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.level, 'active');
    });

    test('derives popular level for 500 points', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 500,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.level, 'popular');
    });

    test('derives leader level for 1000 points', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 1000,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.level, 'leader');
    });

    test('derives leader level for very high points', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 99999,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.level, 'leader');
    });

    test('handles missing optional fields', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.totalPoints, 0);
      expect(pts.streakDays, 0);
      expect(pts.level, 'newcomer');
    });
  });

  group('UserPoints level helpers', () {
    test('levelTitle returns correct title for default config', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 600,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.levelTitle(), 'Popüler');
    });

    test('pointsToNextLevel calculates correctly', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 150,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      // active level, next is popular at 500
      expect(pts.pointsToNextLevel(), 350);
    });

    test('pointsToNextLevel returns 0 at max level', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 5000,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.pointsToNextLevel(), 0);
    });

    test('nextLevelTitle returns Maksimum at max level', () {
      final pts = UserPoints.fromJson(<String, dynamic>{
        'user_id': 'u',
        'total_points': 5000,
        'updated_at': '2026-01-01T00:00:00Z',
      });
      expect(pts.nextLevelTitle(), 'Maksimum');
    });
  });

  group('LevelConfig.getProgress', () {
    test('returns 0 progress at start of newcomer level', () {
      const config = LevelConfig();
      expect(config.getProgress(0), closeTo(0.0, 0.01));
    });

    test('returns mid progress in active level', () {
      const config = LevelConfig();
      // active: 100-499, midpoint ~300 => (300-100)/(500-100)= 200/400=0.5
      expect(config.getProgress(300), closeTo(0.5, 0.01));
    });

    test('returns 1.0 at max level', () {
      const config = LevelConfig();
      expect(config.getProgress(5000), 1.0);
    });
  });

  // ---------------------------------------------------------------------------
  // Badge
  // ---------------------------------------------------------------------------
  group('Badge.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'badge-1',
        'name': 'First Post',
        'description': 'Create your first post',
        'icon_url': 'https://example.com/badge.png',
        'category': 'post_count',
        'required_points': 10,
        'is_earned': true,
        'earned_at': '2026-03-14T12:00:00Z',
        'current_progress': 10,
      };

      final badge = Badge.fromJson(json);

      expect(badge.id, 'badge-1');
      expect(badge.name, 'First Post');
      expect(badge.description, 'Create your first post');
      expect(badge.iconUrl, 'https://example.com/badge.png');
      expect(badge.category, 'post_count');
      expect(badge.requiredPoints, 10);
      expect(badge.isEarned, true);
      expect(badge.earnedAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
      expect(badge.currentProgress, 10);
    });

    test('supports legacy criteria_type and criteria_value fields', () {
      final json = <String, dynamic>{
        'id': 'badge-legacy',
        'name': 'Legacy',
        'description': 'Old format',
        'criteria_type': 'like_received',
        'criteria_value': 50,
        'is_earned': false,
      };

      final badge = Badge.fromJson(json);

      expect(badge.category, 'like_received');
      expect(badge.requiredPoints, 50);
      expect(badge.criteriaValue, 50); // alias
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'b-min',
        'name': 'Min',
        'description': 'Minimal',
        'category': 'general',
        'required_points': 100,
        'is_earned': false,
      };

      final badge = Badge.fromJson(json);

      expect(badge.iconUrl, '');
      expect(badge.earnedAt, isNull);
      expect(badge.currentProgress, 0);
    });

    test('handles empty JSON without crashing', () {
      final badge = Badge.fromJson(<String, dynamic>{});

      expect(badge.id, '');
      expect(badge.name, '');
      expect(badge.category, 'general');
      expect(badge.requiredPoints, 0);
      expect(badge.isEarned, false);
    });
  });

  group('Badge.progressRatio', () {
    test('calculates correct ratio', () {
      final badge = Badge.fromJson(<String, dynamic>{
        'id': 'b',
        'name': 'B',
        'description': 'D',
        'category': 'general',
        'required_points': 100,
        'is_earned': false,
        'current_progress': 50,
      });
      expect(badge.progressRatio, closeTo(0.5, 0.01));
    });

    test('clamps to 1.0 when progress exceeds required', () {
      final badge = Badge.fromJson(<String, dynamic>{
        'id': 'b',
        'name': 'B',
        'description': 'D',
        'category': 'general',
        'required_points': 10,
        'is_earned': true,
        'current_progress': 20,
      });
      expect(badge.progressRatio, 1.0);
    });

    test('returns 0 when requiredPoints is 0', () {
      final badge = Badge.fromJson(<String, dynamic>{
        'id': 'b',
        'name': 'B',
        'description': 'D',
        'category': 'general',
        'required_points': 0,
        'is_earned': false,
        'current_progress': 5,
      });
      expect(badge.progressRatio, 0.0);
    });
  });

  // ---------------------------------------------------------------------------
  // LeaderboardEntry
  // ---------------------------------------------------------------------------
  group('LeaderboardEntry.fromJson', () {
    test('parses fields and derives level from points', () {
      final json = <String, dynamic>{
        'user_id': 'u-1',
        'username': 'leader1',
        'avatar_url': 'https://example.com/avatar.png',
        'total_points': 1500,
        'rank': 1,
      };

      final entry = LeaderboardEntry.fromJson(json);

      expect(entry.userId, 'u-1');
      expect(entry.username, 'leader1');
      expect(entry.avatarUrl, 'https://example.com/avatar.png');
      expect(entry.totalPoints, 1500);
      expect(entry.level, 'leader');
      expect(entry.rank, 1);
    });

    test('handles missing optional fields', () {
      final entry = LeaderboardEntry.fromJson(<String, dynamic>{
        'user_id': 'u',
        'username': 'user',
        'total_points': 50,
        'rank': 10,
      });

      expect(entry.avatarUrl, isNull);
      expect(entry.level, 'newcomer');
    });
  });
}
