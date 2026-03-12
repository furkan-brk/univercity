import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/story/models/story_model.dart';

class StoryService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<Story>> getActiveStories({String? universityId}) async {
    try {
      final params = <String, dynamic>{};
      if (universityId != null) params['university_id'] = universityId;
      final response = await _api.get('/content/stories', params: params);
      final data = response.data as Map<String, dynamic>;
      final list = data['stories'] as List<dynamic>? ?? [];
      return list.map((e) => Story.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Story?> getStory(String id) async {
    try {
      final response = await _api.get('/content/stories/$id');
      return Story.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Story?> createStory({
    required String mediaUrl,
    String type = 'image',
  }) async {
    try {
      final response = await _api.post('/content/stories', data: {
        'media_url': mediaUrl,
        'type': type,
      });
      return Story.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> viewStory(String id) async {
    try {
      await _api.post('/content/stories/$id/view');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
