import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/comments/models/comment_model.dart';

class CommentService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<Comment>> getComments(
    String postId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _api.get(
        '/content/posts/$postId/comments',
        params: {'limit': limit, 'offset': offset},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['comments'] as List<dynamic>? ?? [];
      return list
          .map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Comment?> addComment(String postId, String content) async {
    try {
      final response = await _api.post(
        '/content/posts/$postId/comments',
        data: {'content': content},
      );
      return Comment.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> likeComment(String postId, String commentId) async {
    try {
      await _api.post('/content/posts/$postId/comments/$commentId/like');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> deleteComment(String postId, String commentId) async {
    try {
      await _api.delete('/content/posts/$postId/comments/$commentId');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
