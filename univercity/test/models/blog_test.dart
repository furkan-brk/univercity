import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/features/blog/models/blog.dart';

void main() {
  group('Blog.fromJson', () {
    test('parses a fully-populated JSON correctly', () {
      final json = <String, dynamic>{
        'id': 'blog-123',
        'author_id': 'author-1',
        'author_username': 'testuser',
        'author_display_name': 'Test User',
        'author_avatar_url': 'https://example.com/avatar.png',
        'title': 'Test Blog',
        'content': 'Full test content body',
        'summary': 'A brief summary',
        'cover_image_url': 'https://example.com/cover.png',
        'category': 'software',
        'tags': ['flutter', 'dart'],
        'read_time_minutes': 5,
        'like_count': 10,
        'comment_count': 3,
        'save_count': 2,
        'is_liked': false,
        'is_saved': true,
        'is_published': true,
        'university_id': 'uni-1',
        'university_name': 'Bogazici',
        'created_at': '2026-03-14T12:00:00Z',
        'updated_at': '2026-03-14T13:00:00Z',
      };

      final blog = Blog.fromJson(json);

      expect(blog.id, 'blog-123');
      expect(blog.authorId, 'author-1');
      expect(blog.authorUsername, 'testuser');
      expect(blog.authorDisplayName, 'Test User');
      expect(blog.authorAvatarUrl, 'https://example.com/avatar.png');
      expect(blog.title, 'Test Blog');
      expect(blog.content, 'Full test content body');
      expect(blog.summary, 'A brief summary');
      expect(blog.coverImageUrl, 'https://example.com/cover.png');
      expect(blog.category, 'software');
      expect(blog.tags, ['flutter', 'dart']);
      expect(blog.readTimeMinutes, 5);
      expect(blog.likeCount, 10);
      expect(blog.commentCount, 3);
      expect(blog.saveCount, 2);
      expect(blog.isLiked, false);
      expect(blog.isSaved, true);
      expect(blog.isPublished, true);
      expect(blog.universityId, 'uni-1');
      expect(blog.universityName, 'Bogazici');
      expect(blog.createdAt, DateTime.utc(2026, 3, 14, 12, 0, 0));
      expect(blog.updatedAt, DateTime.utc(2026, 3, 14, 13, 0, 0));
    });

    test('handles missing optional fields with correct defaults', () {
      final json = <String, dynamic>{
        'id': 'blog-minimal',
        'author_id': 'author-1',
        'title': 'Minimal',
        'content': 'Content',
        'created_at': '2026-03-14T12:00:00Z',
        'updated_at': '2026-03-14T12:00:00Z',
      };

      final blog = Blog.fromJson(json);

      expect(blog.id, 'blog-minimal');
      expect(blog.authorUsername, '');
      expect(blog.authorDisplayName, '');
      expect(blog.authorAvatarUrl, isNull);
      expect(blog.summary, isNull);
      expect(blog.coverImageUrl, isNull);
      expect(blog.category, 'general');
      expect(blog.tags, isEmpty);
      expect(blog.readTimeMinutes, 1);
      expect(blog.likeCount, 0);
      expect(blog.commentCount, 0);
      expect(blog.saveCount, 0);
      expect(blog.isLiked, false);
      expect(blog.isSaved, false);
      expect(blog.isPublished, true);
      expect(blog.universityId, isNull);
      expect(blog.universityName, isNull);
    });

    test('handles completely empty JSON without crashing', () {
      final json = <String, dynamic>{};

      final blog = Blog.fromJson(json);

      expect(blog.id, '');
      expect(blog.authorId, '');
      expect(blog.title, '');
      expect(blog.content, '');
      expect(blog.category, 'general');
      expect(blog.tags, isEmpty);
      // createdAt/updatedAt should fall back to DateTime.now()
      expect(blog.createdAt.isBefore(DateTime.now().add(const Duration(seconds: 1))), true);
    });

    test('handles null values for nullable String fields', () {
      final json = <String, dynamic>{
        'id': 'test',
        'author_id': 'a',
        'title': 'T',
        'content': 'C',
        'author_avatar_url': null,
        'summary': null,
        'cover_image_url': null,
        'university_id': null,
        'university_name': null,
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
      };

      final blog = Blog.fromJson(json);

      expect(blog.authorAvatarUrl, isNull);
      expect(blog.summary, isNull);
      expect(blog.coverImageUrl, isNull);
      expect(blog.universityId, isNull);
      expect(blog.universityName, isNull);
    });
  });

  group('Blog.toJson', () {
    test('round-trips via fromJson -> toJson -> fromJson', () {
      final original = <String, dynamic>{
        'id': 'rt-1',
        'author_id': 'author-1',
        'author_username': 'user1',
        'author_display_name': 'User One',
        'author_avatar_url': null,
        'title': 'Round Trip',
        'content': 'Testing round trip',
        'summary': null,
        'cover_image_url': null,
        'category': 'tech',
        'tags': ['test'],
        'read_time_minutes': 3,
        'like_count': 5,
        'comment_count': 1,
        'save_count': 0,
        'is_liked': true,
        'is_saved': false,
        'is_published': true,
        'university_id': null,
        'university_name': null,
        'created_at': '2026-03-14T12:00:00.000Z',
        'updated_at': '2026-03-14T12:00:00.000Z',
      };

      final blog1 = Blog.fromJson(original);
      final exported = blog1.toJson();
      final blog2 = Blog.fromJson(exported);

      expect(blog2.id, blog1.id);
      expect(blog2.title, blog1.title);
      expect(blog2.category, blog1.category);
      expect(blog2.tags, blog1.tags);
      expect(blog2.isLiked, blog1.isLiked);
      expect(blog2.likeCount, blog1.likeCount);
    });
  });

  group('Blog.copyWith', () {
    test('creates copy with updated fields, leaving others unchanged', () {
      final blog = Blog.fromJson(<String, dynamic>{
        'id': 'copy-1',
        'author_id': 'author-1',
        'author_username': 'user1',
        'author_display_name': 'User One',
        'title': 'Original Title',
        'content': 'Original Content',
        'category': 'general',
        'tags': ['tag1'],
        'like_count': 10,
        'is_liked': false,
        'is_saved': false,
        'created_at': '2026-03-14T12:00:00Z',
        'updated_at': '2026-03-14T12:00:00Z',
      });

      final updated = blog.copyWith(isLiked: true, likeCount: 11);

      expect(updated.isLiked, true);
      expect(updated.likeCount, 11);
      // Unchanged fields
      expect(updated.id, blog.id);
      expect(updated.title, blog.title);
      expect(updated.content, blog.content);
      expect(updated.authorId, blog.authorId);
      expect(updated.tags, blog.tags);
      expect(updated.isSaved, blog.isSaved);
    });

    test('copyWith with no arguments returns identical values', () {
      final blog = Blog.fromJson(<String, dynamic>{
        'id': 'copy-2',
        'author_id': 'a',
        'title': 'T',
        'content': 'C',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
      });

      final copy = blog.copyWith();

      expect(copy.id, blog.id);
      expect(copy.title, blog.title);
      expect(copy.content, blog.content);
      expect(copy.likeCount, blog.likeCount);
    });
  });
}
