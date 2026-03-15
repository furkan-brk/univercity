import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/comments/models/comment_model.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Comment.fromJson
  // ---------------------------------------------------------------------------
  group('Comment.fromJson', () {
    test('parses all fields correctly', () {
      final json = <String, dynamic>{
        'id': 'comment-1',
        'post_id': 'post-1',
        'author_id': 'author-1',
        'author_username': 'testuser',
        'author_display_name': 'Test User',
        'author_avatar_url': 'https://example.com/avatar.png',
        'content': 'Great post!',
        'like_count': 5,
        'is_liked': true,
        'created_at': '2026-03-14T12:00:00Z',
      };

      final comment = Comment.fromJson(json);

      expect(comment.id, 'comment-1');
      expect(comment.postId, 'post-1');
      expect(comment.authorId, 'author-1');
      expect(comment.authorUsername, 'testuser');
      expect(comment.authorDisplayName, 'Test User');
      expect(comment.authorAvatarUrl, 'https://example.com/avatar.png');
      expect(comment.content, 'Great post!');
      expect(comment.likeCount, 5);
      expect(comment.isLiked, true);
      expect(comment.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
    });

    test('handles missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'c-min',
        'post_id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'content': 'Hello',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final comment = Comment.fromJson(json);

      expect(comment.authorDisplayName, isNull);
      expect(comment.authorAvatarUrl, isNull);
      expect(comment.likeCount, 0);
      expect(comment.isLiked, false);
    });

    test('handles _id field (MongoDB fallback)', () {
      final json = <String, dynamic>{
        '_id': 'mongo-comment',
        'post_id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'content': 'Hi',
        'created_at': '2026-01-01T00:00:00Z',
      };

      final comment = Comment.fromJson(json);
      expect(comment.id, 'mongo-comment');
    });

    test('handles completely empty JSON without crashing', () {
      final comment = Comment.fromJson(<String, dynamic>{});

      expect(comment.id, '');
      expect(comment.postId, '');
      expect(comment.authorId, '');
      expect(comment.authorUsername, '');
      expect(comment.content, '');
      expect(comment.likeCount, 0);
      expect(comment.isLiked, false);
    });
  });

  // ---------------------------------------------------------------------------
  // Comment.toJson
  // ---------------------------------------------------------------------------
  group('Comment.toJson', () {
    test('round-trips correctly', () {
      final json = <String, dynamic>{
        'id': 'rt-c',
        'post_id': 'p',
        'author_id': 'a',
        'author_username': 'user',
        'author_display_name': 'User',
        'author_avatar_url': null,
        'content': 'Round trip',
        'like_count': 3,
        'is_liked': true,
        'created_at': '2026-03-14T12:00:00.000Z',
      };

      final c1 = Comment.fromJson(json);
      final exported = c1.toJson();
      final c2 = Comment.fromJson(exported);

      expect(c2.id, c1.id);
      expect(c2.postId, c1.postId);
      expect(c2.content, c1.content);
      expect(c2.likeCount, c1.likeCount);
      expect(c2.isLiked, c1.isLiked);
    });
  });

  // ---------------------------------------------------------------------------
  // Comment.copyWith
  // ---------------------------------------------------------------------------
  group('Comment.copyWith', () {
    test('updates like fields only', () {
      final comment = Comment.fromJson(<String, dynamic>{
        'id': 'c-copy',
        'post_id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'content': 'Test',
        'like_count': 0,
        'is_liked': false,
        'created_at': '2026-01-01T00:00:00Z',
      });

      final updated = comment.copyWith(likeCount: 1, isLiked: true);

      expect(updated.likeCount, 1);
      expect(updated.isLiked, true);
      expect(updated.id, comment.id);
      expect(updated.content, comment.content);
      expect(updated.postId, comment.postId);
    });

    test('copyWith with no args returns equivalent values', () {
      final comment = Comment.fromJson(<String, dynamic>{
        'id': 'c',
        'post_id': 'p',
        'author_id': 'a',
        'author_username': 'u',
        'content': 'x',
        'like_count': 5,
        'is_liked': true,
        'created_at': '2026-01-01T00:00:00Z',
      });

      final copy = comment.copyWith();
      expect(copy.id, comment.id);
      expect(copy.likeCount, comment.likeCount);
      expect(copy.isLiked, comment.isLiked);
    });
  });
}
