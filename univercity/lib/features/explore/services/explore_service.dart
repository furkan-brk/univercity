import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/shared/models/user_model.dart';

class ExploreService {
  final ApiClient _api = Get.find<ApiClient>();

  /// Search users by query string
  Future<List<AppUser>> searchUsers(String query) async {
    try {
      final response = await _api.get('/user/search', params: {'q': query});
      final data = response.data as Map<String, dynamic>;
      final list = data['users'] as List<dynamic>? ?? [];
      return list
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (_) {
      // Search failure shows "no results" rather than an error screen
      return [];
    }
  }

  /// Search posts by query string
  Future<List<Post>> searchPosts(String query, {int limit = 20, int offset = 0}) async {
    try {
      final response = await _api.get('/content/posts/search', params: {
        'q': query,
        'limit': limit,
        'offset': offset,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['posts'] as List<dynamic>? ?? [];
      return list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (_) {
      // Search failure shows "no results" rather than an error screen
      return [];
    }
  }

  /// Fetch trending / popular posts for explore grid
  Future<List<Post>> getTrendingPosts({int limit = 30, int offset = 0}) async {
    try {
      final response = await _api.get('/content/posts/trending', params: {
        'limit': limit,
        'offset': offset,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['posts'] as List<dynamic>? ?? [];
      return list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Fetch list of universities for discovery
  Future<List<University>> getUniversities() async {
    try {
      final response = await _api.get('/user/universities');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((e) => University.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Fetch trending tags/topics
  Future<List<TrendingTag>> getTrendingTags() async {
    try {
      final response = await _api.get('/content/tags/trending');
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((e) => TrendingTag.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

/// Trending tag model
class TrendingTag {
  final String name;
  final int postCount;

  const TrendingTag({required this.name, required this.postCount});

  factory TrendingTag.fromJson(Map<String, dynamic> json) => TrendingTag(
        name: json['name'] as String,
        postCount: json['post_count'] as int? ?? 0,
      );
}
