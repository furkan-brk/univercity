import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/blog/models/blog.dart';

class BlogService {
  final ApiClient _api = Get.find<ApiClient>();

  /// Fetch paginated blogs with optional filters.
  Future<List<Blog>> getBlogs({
    String? category,
    String? universityId,
    String? authorId,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final params = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };
      if (category != null && category.isNotEmpty) {
        params['category'] = category;
      }
      if (universityId != null) params['university_id'] = universityId;
      if (authorId != null) params['author_id'] = authorId;

      final response = await _api.get('/content/blogs', params: params);
      final data = response.data as Map<String, dynamic>;
      final list = data['blogs'] as List<dynamic>? ?? [];
      return list
          .map((e) => Blog.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Get a single blog by ID.
  Future<Blog> getBlogById(String id) async {
    try {
      final response = await _api.get('/content/blogs/$id');
      return Blog.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Create a new blog post.
  Future<Blog> createBlog({
    required String title,
    required String content,
    String? summary,
    String? category,
    List<String>? tags,
    String? coverImageUrl,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title,
        'content': content,
      };
      if (summary != null && summary.isNotEmpty) body['summary'] = summary;
      if (category != null && category.isNotEmpty) body['category'] = category;
      if (tags != null && tags.isNotEmpty) body['tags'] = tags;
      if (coverImageUrl != null && coverImageUrl.isNotEmpty) {
        body['cover_image_url'] = coverImageUrl;
      }

      final response = await _api.post('/content/blogs', data: body);
      return Blog.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Update an existing blog.
  Future<Blog> updateBlog(
    String id, {
    String? title,
    String? content,
    String? summary,
    String? category,
    List<String>? tags,
    String? coverImageUrl,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (content != null) body['content'] = content;
      if (summary != null) body['summary'] = summary;
      if (category != null) body['category'] = category;
      if (tags != null) body['tags'] = tags;
      if (coverImageUrl != null) body['cover_image_url'] = coverImageUrl;

      final response = await _api.put('/content/blogs/$id', data: body);
      return Blog.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Delete a blog.
  Future<void> deleteBlog(String id) async {
    try {
      await _api.delete('/content/blogs/$id');
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Toggle like on a blog. Returns liked status and new like count.
  Future<({bool liked, int likeCount})> toggleLike(String id) async {
    try {
      final response = await _api.post('/content/blogs/$id/like');
      final data = response.data as Map<String, dynamic>;
      return (
        liked: data['liked'] as bool? ?? false,
        likeCount: data['like_count'] as int? ?? 0,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Toggle save on a blog. Returns saved status and new save count.
  Future<({bool saved, int saveCount})> toggleSave(String id) async {
    try {
      final response = await _api.post('/content/blogs/$id/save');
      final data = response.data as Map<String, dynamic>;
      return (
        saved: data['saved'] as bool? ?? false,
        saveCount: data['save_count'] as int? ?? 0,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Get featured/popular blogs.
  Future<List<Blog>> getFeaturedBlogs({int limit = 10}) async {
    try {
      final response = await _api.get('/content/blogs/featured', params: {
        'limit': limit,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['blogs'] as List<dynamic>? ?? [];
      return list
          .map((e) => Blog.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
