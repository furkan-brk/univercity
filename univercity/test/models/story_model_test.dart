import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/story/models/story_model.dart';

void main() {
  group('Story.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'story-1',
        'author_id': 'author-1',
        'author_username': 'testuser',
        'author_avatar_url': 'https://example.com/avatar.png',
        'author_level': 'popular',
        'university_id': 'uni-1',
        'media_url': 'https://example.com/story.mp4',
        'type': 'video',
        'view_count': 150,
        'is_viewed': true,
        'expires_at': '2026-03-15T12:00:00Z',
        'created_at': '2026-03-14T12:00:00Z',
      };

      final story = Story.fromJson(json);

      expect(story.id, 'story-1');
      expect(story.authorId, 'author-1');
      expect(story.authorUsername, 'testuser');
      expect(story.authorAvatarUrl, 'https://example.com/avatar.png');
      expect(story.authorLevel, 'popular');
      expect(story.universityId, 'uni-1');
      expect(story.mediaUrl, 'https://example.com/story.mp4');
      expect(story.type, 'video');
      expect(story.viewCount, 150);
      expect(story.isViewed, true);
      expect(story.expiresAt, DateTime.utc(2026, 3, 15, 12, 0, 0));
      expect(story.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('handles missing optional fields with defaults', () {
      final json = <String, dynamic>{
        'id': 'story-min',
        'author_id': 'a',
        'author_username': 'u',
        'media_url': 'https://example.com/img.jpg',
        'type': 'image',
        'expires_at': '2026-03-15T12:00:00Z',
        'created_at': '2026-03-14T12:00:00Z',
      };

      final story = Story.fromJson(json);

      expect(story.authorAvatarUrl, isNull);
      expect(story.authorLevel, 'newcomer');
      expect(story.universityId, isNull);
      expect(story.viewCount, 0);
      expect(story.isViewed, false);
    });

    test('handles empty JSON without crashing', () {
      final story = Story.fromJson(<String, dynamic>{});

      expect(story.id, '');
      expect(story.authorId, '');
      expect(story.authorUsername, '');
      expect(story.mediaUrl, '');
      expect(story.type, 'image');
      expect(story.authorLevel, 'newcomer');
      expect(story.viewCount, 0);
      expect(story.isViewed, false);
    });
  });

  group('Story.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'rt-story',
        'author_id': 'a',
        'author_username': 'u',
        'author_avatar_url': null,
        'author_level': 'active',
        'university_id': 'uni-1',
        'media_url': 'https://example.com/img.jpg',
        'type': 'image',
        'view_count': 10,
        'is_viewed': false,
        'expires_at': '2026-03-15T12:00:00.000Z',
        'created_at': '2026-03-14T12:00:00.000Z',
      };

      final s1 = Story.fromJson(json);
      final exported = s1.toJson();
      final s2 = Story.fromJson(exported);

      expect(s2.id, s1.id);
      expect(s2.authorLevel, s1.authorLevel);
      expect(s2.mediaUrl, s1.mediaUrl);
      expect(s2.viewCount, s1.viewCount);
      expect(s2.isViewed, s1.isViewed);
    });
  });
}
