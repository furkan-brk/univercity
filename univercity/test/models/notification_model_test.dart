import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/activity/models/notification_model.dart';

void main() {
  group('AppNotification.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'notif-1',
        'type': 'like',
        'actor_id': 'user-2',
        'actor_name': 'Ali',
        'actor_avatar': 'https://example.com/avatar.png',
        'target_id': 'post-1',
        'target_preview': 'My awesome post...',
        'created_at': '2026-03-14T12:00:00Z',
        'is_read': false,
      };

      final notif = AppNotification.fromJson(json);

      expect(notif.id, 'notif-1');
      expect(notif.type, NotificationType.like);
      expect(notif.actorId, 'user-2');
      expect(notif.actorName, 'Ali');
      expect(notif.actorAvatar, 'https://example.com/avatar.png');
      expect(notif.targetId, 'post-1');
      expect(notif.targetPreview, 'My awesome post...');
      expect(notif.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
      expect(notif.isRead, false);
    });

    test('parses all notification types', () {
      final types = {
        'like': NotificationType.like,
        'comment': NotificationType.comment,
        'follow': NotificationType.follow,
        'mention': NotificationType.mention,
        'eventInvite': NotificationType.eventInvite,
      };

      for (final entry in types.entries) {
        final json = <String, dynamic>{
          'id': 'n',
          'type': entry.key,
          'actor_id': 'a',
          'actor_name': 'A',
          'created_at': '2026-01-01T00:00:00Z',
        };
        final notif = AppNotification.fromJson(json);
        expect(notif.type, entry.value,
            reason: 'type "${entry.key}" should parse to ${entry.value}');
      }
    });

    test('unknown type defaults to like', () {
      final json = <String, dynamic>{
        'id': 'n',
        'type': 'unknown_type',
        'actor_id': 'a',
        'actor_name': 'A',
        'created_at': '2026-01-01T00:00:00Z',
      };
      final notif = AppNotification.fromJson(json);
      expect(notif.type, NotificationType.like);
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'n-min',
        'type': 'follow',
        'actor_id': 'a',
        'actor_name': 'A',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final notif = AppNotification.fromJson(json);

      expect(notif.actorAvatar, isNull);
      expect(notif.targetId, isNull);
      expect(notif.targetPreview, isNull);
      expect(notif.isRead, false);
    });

    test('handles empty JSON without crashing', () {
      final notif = AppNotification.fromJson(<String, dynamic>{});

      expect(notif.id, '');
      expect(notif.type, NotificationType.like);
      expect(notif.actorId, '');
      expect(notif.actorName, '');
      expect(notif.isRead, false);
    });
  });

  group('AppNotification.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'rt-notif',
        'type': 'comment',
        'actor_id': 'a-1',
        'actor_name': 'Actor',
        'actor_avatar': null,
        'target_id': 'p-1',
        'target_preview': 'Preview text',
        'created_at': '2026-03-14T12:00:00.000Z',
        'is_read': true,
      };

      final n1 = AppNotification.fromJson(json);
      final exported = n1.toJson();
      final n2 = AppNotification.fromJson(exported);

      expect(n2.id, n1.id);
      expect(n2.type, n1.type);
      expect(n2.actorName, n1.actorName);
      expect(n2.targetId, n1.targetId);
      expect(n2.isRead, n1.isRead);
    });
  });

  group('AppNotification.copyWith', () {
    test('marks as read', () {
      final notif = AppNotification.fromJson(<String, dynamic>{
        'id': 'n-copy',
        'type': 'like',
        'actor_id': 'a',
        'actor_name': 'A',
        'is_read': false,
        'created_at': '2026-01-01T00:00:00Z',
      });

      final updated = notif.copyWith(isRead: true);

      expect(updated.isRead, true);
      expect(updated.id, notif.id);
      expect(updated.type, notif.type);
      expect(updated.actorId, notif.actorId);
    });

    test('updates multiple fields', () {
      final notif = AppNotification.fromJson(<String, dynamic>{
        'id': 'n',
        'type': 'like',
        'actor_id': 'a',
        'actor_name': 'Old',
        'created_at': '2026-01-01T00:00:00Z',
      });

      final updated = notif.copyWith(actorName: 'New', isRead: true);

      expect(updated.actorName, 'New');
      expect(updated.isRead, true);
    });
  });
}
