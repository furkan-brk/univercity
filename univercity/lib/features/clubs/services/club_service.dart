import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/clubs/models/club_model.dart';

class ClubService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<List<Club>> getClubs({String? universityId}) async {
    try {
      final params = <String, dynamic>{};
      if (universityId != null) params['university_id'] = universityId;
      final response = await _api.get('/club/clubs', params: params);
      final data = response.data as Map<String, dynamic>;
      final list = data['clubs'] as List<dynamic>? ?? [];
      return list.map((e) => Club.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Club?> getClub(String id) async {
    try {
      final response = await _api.get('/club/clubs/$id');
      return Club.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Club> createClub({
    required String name,
    required String description,
  }) async {
    try {
      final response = await _api.post('/club/clubs', data: {
        'name': name,
        'description': description,
      });
      return Club.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> joinClub(String id) async {
    try {
      await _api.post('/club/clubs/$id/join');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> leaveClub(String id) async {
    try {
      await _api.delete('/club/clubs/$id/join');
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ClubMember>> getMembers(String id) async {
    try {
      final response = await _api.get('/club/clubs/$id/members');
      final data = response.data as Map<String, dynamic>;
      final list = data['members'] as List<dynamic>? ?? [];
      return list
          .map((e) => ClubMember.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
