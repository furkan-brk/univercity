import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/feed/models/post_model.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Post.fromJson
  // ---------------------------------------------------------------------------
  group('Post.fromJson', () {
    test('parses a fully-populated JSON correctly', () {
      final json = <String, dynamic>{
        'id': 'post-1',
        'author_id': 'author-1',
        'author_username': 'testuser',
        'author_display_name': 'Test User',
        'author_avatar_url': 'https://example.com/avatar.png',
        'author_level': 'active',
        'university_id': 'uni-1',
        'university_name': 'Bogazici',
        'type': 'photo',
        'content': 'Check this out!',
        'media_urls': ['https://example.com/img1.jpg', 'https://example.com/img2.jpg'],
        'tags': ['campus', 'spring'],
        'like_count': 42,
        'comment_count': 7,
        'save_count': 3,
        'is_liked': true,
        'is_saved': false,
        'scope': 'between',
        'is_organic_featured': true,
        'is_manual_featured': false,
        'latitude': 41.0856,
        'longitude': 29.0441,
        'location_name': 'Bogazici Campus',
        'created_at': '2026-03-14T12:00:00Z',
      };

      final post = Post.fromJson(json);

      expect(post.id, 'post-1');
      expect(post.authorId, 'author-1');
      expect(post.authorUsername, 'testuser');
      expect(post.authorDisplayName, 'Test User');
      expect(post.authorAvatarUrl, 'https://example.com/avatar.png');
      expect(post.authorLevel, 'active');
      expect(post.universityId, 'uni-1');
      expect(post.universityName, 'Bogazici');
      expect(post.type, PostType.photo);
      expect(post.content, 'Check this out!');
      expect(post.mediaUrls, hasLength(2));
      expect(post.tags, ['campus', 'spring']);
      expect(post.likeCount, 42);
      expect(post.commentCount, 7);
      expect(post.saveCount, 3);
      expect(post.isLiked, true);
      expect(post.isSaved, false);
      expect(post.scope, PostScope.between);
      expect(post.isOrganicFeatured, true);
      expect(post.isManualFeatured, false);
      expect(post.latitude, closeTo(41.0856, 0.001));
      expect(post.longitude, closeTo(29.0441, 0.001));
      expect(post.locationName, 'Bogazici Campus');
      expect(post.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'post-min',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final post = Post.fromJson(json);

      expect(post.authorDisplayName, isNull);
      expect(post.authorAvatarUrl, isNull);
      expect(post.authorLevel, isNull);
      expect(post.universityId, isNull);
      expect(post.universityName, isNull);
      expect(post.content, isNull);
      expect(post.mediaUrls, isEmpty);
      expect(post.tags, isEmpty);
      expect(post.likeCount, 0);
      expect(post.commentCount, 0);
      expect(post.saveCount, 0);
      expect(post.isLiked, false);
      expect(post.isSaved, false);
      expect(post.scope, PostScope.inUniversity);
      expect(post.latitude, isNull);
      expect(post.longitude, isNull);
      expect(post.locationName, isNull);
    });

    test('handles _id field (MongoDB fallback)', () {
      final json = <String, dynamic>{
        '_id': 'mongo-id',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final post = Post.fromJson(json);
      expect(post.id, 'mongo-id');
    });

    test('prefers id over _id', () {
      final json = <String, dynamic>{
        'id': 'pg-id',
        '_id': 'mongo-id',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final post = Post.fromJson(json);
      expect(post.id, 'pg-id');
    });

    test('parses all PostType values', () {
      final types = {
        'video': PostType.video,
        'photo': PostType.photo,
        'tweet': PostType.tweet,
        'blog': PostType.blog,
      };
      for (final entry in types.entries) {
        final json = <String, dynamic>{
          'id': 'p',
          'author_id': 'a',
          'author_username': 'u',
          'type': entry.key,
          'created_at': '2026-01-01T00:00:00Z',
        };
        final post = Post.fromJson(json);
        expect(post.type, entry.value,
            reason: 'type "${entry.key}" should parse to ${entry.value}');
      }
    });

    test('unknown type defaults to tweet', () {
      final json = <String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'story',
        'created_at': '2026-01-01T00:00:00Z',
      };
      final post = Post.fromJson(json);
      expect(post.type, PostType.tweet);
    });

    test('parses all PostScope values', () {
      final scopes = {
        'personal': PostScope.personal,
        'in_university': PostScope.inUniversity,
        'between': PostScope.between,
      };
      for (final entry in scopes.entries) {
        final json = <String, dynamic>{
          'id': 'p',
          'author_id': 'a',
          'author_username': 'u',
          'type': 'tweet',
          'scope': entry.key,
          'created_at': '2026-01-01T00:00:00Z',
        };
        final post = Post.fromJson(json);
        expect(post.scope, entry.value,
            reason: 'scope "${entry.key}" should parse to ${entry.value}');
      }
    });

    test('unknown scope defaults to personal', () {
      final json = <String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'scope': 'global',
        'created_at': '2026-01-01T00:00:00Z',
      };
      final post = Post.fromJson(json);
      expect(post.scope, PostScope.personal);
    });

    test('handles completely empty JSON', () {
      final post = Post.fromJson(<String, dynamic>{});

      expect(post.id, '');
      expect(post.authorId, '');
      expect(post.authorUsername, '');
      expect(post.type, PostType.tweet);
    });
  });

  // ---------------------------------------------------------------------------
  // Computed properties
  // ---------------------------------------------------------------------------
  group('Post computed properties', () {
    test('isFeatured returns true when organic featured', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'is_organic_featured': true,
        'is_manual_featured': false,
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(post.isFeatured, true);
    });

    test('isFeatured returns true when manual featured', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'is_organic_featured': false,
        'is_manual_featured': true,
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(post.isFeatured, true);
    });

    test('isFeatured returns false when neither', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(post.isFeatured, false);
    });

    test('hasLocation returns true when both lat and lon present', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'latitude': 41.0,
        'longitude': 29.0,
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(post.hasLocation, true);
    });

    test('hasLocation returns false when lat is null', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'longitude': 29.0,
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(post.hasLocation, false);
    });
  });

  // ---------------------------------------------------------------------------
  // Post.copyWith
  // ---------------------------------------------------------------------------
  group('Post.copyWith', () {
    test('updates specified fields only', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'post-copy',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'photo',
        'like_count': 10,
        'is_liked': false,
        'is_saved': false,
        'created_at': '2026-01-01T00:00:00Z',
      });

      final updated = post.copyWith(isLiked: true, likeCount: 11);

      expect(updated.isLiked, true);
      expect(updated.likeCount, 11);
      expect(updated.id, post.id);
      expect(updated.type, post.type);
      expect(updated.isSaved, post.isSaved);
    });

    test('copyWith with no args returns equivalent values', () {
      final post = Post.fromJson(<String, dynamic>{
        'id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'type': 'tweet',
        'created_at': '2026-01-01T00:00:00Z',
      });

      final copy = post.copyWith();
      expect(copy.id, post.id);
      expect(copy.likeCount, post.likeCount);
    });
  });
}
