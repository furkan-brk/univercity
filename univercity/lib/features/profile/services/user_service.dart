import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/shared/models/user_model.dart';

class UserService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<AppUser?> getMe() async {
    try {
      final response = await _api.get('/user/me');
      return AppUser.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AppUser?> getByUsername(String username) async {
    try {
      final response = await _api.get('/user/$username');
      return AppUser.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AppUser?> updateProfile({
    required String displayName,
    required String bio,
    String? avatarUrl,
  }) async {
    try {
      final body = <String, dynamic>{
        'display_name': displayName,
        'bio': bio,
      };
      if (avatarUrl != null) {
        body['avatar_url'] = avatarUrl;
      }
      final response = await _api.put('/user/me', data: body);
      return AppUser.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> follow(String userID) async {
    try {
      await _api.post('/user/$userID/follow');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> unfollow(String userID) async {
    try {
      await _api.delete('/user/$userID/follow');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> isFollowing(String userID) async {
    try {
      final response = await _api.get('/user/$userID/follow');
      final data = response.data as Map<String, dynamic>;
      return data['is_following'] as bool? ?? false;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<AppUser>> searchUsers(String query) async {
    try {
      final response = await _api.get('/user/search', params: {'q': query});
      final data = response.data as Map<String, dynamic>;
      final list = data['users'] as List<dynamic>? ?? [];
      return list.map((e) => AppUser.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (_) {
      return [];
    }
  }
}
