import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/feed/models/post_model.dart';

class PostService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<Post>> getFeed({
    required String scope, // 'in_university' | 'between'
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _api.get('/content/posts/feed', params: {
        'scope': scope,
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

  Future<List<Post>> getUserPosts(String userID, {int limit = 20, int offset = 0}) async {
    try {
      final response = await _api.get('/content/posts/user/$userID', params: {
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

  Future<Post?> getPost(String id) async {
    try {
      final response = await _api.get('/content/posts/$id');
      return Post.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<({bool liked, int likeCount})> likePost(String postID) async {
    try {
      final response = await _api.post('/content/posts/$postID/like');
      final data = response.data as Map<String, dynamic>;
      return (
        liked: data['liked'] as bool? ?? false,
        likeCount: data['like_count'] as int? ?? 0,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Post?> createPost({
    required String content,
    String type = 'tweet',
    String scope = 'in_university',
    List<String> tags = const [],
    double? latitude,
    double? longitude,
    String? locationName,
    String? imageUrl,
  }) async {
    try {
      final body = <String, dynamic>{
        'content': content,
        'type': type,
        'scope': scope,
        'tags': tags,
      };
      if (imageUrl != null) body['image_url'] = imageUrl;
      if (latitude != null && longitude != null) {
        body['latitude'] = latitude;
        body['longitude'] = longitude;
        if (locationName != null) body['location_name'] = locationName;
      }
      final response = await _api.post('/content/posts', data: body);
      return Post.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
