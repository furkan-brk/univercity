import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

class GamificationService {
  final ApiClient _api = Get.find<ApiClient>();

  Future<UserPoints?> getMyPoints() async {
    try {
      final response = await _api.get('/user/gamification/points');
      return UserPoints.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<LeaderboardEntry>> getLeaderboard(
    String universityId, {
    int limit = 20,
  }) async {
    try {
      final response = await _api.get('/user/gamification/leaderboard', params: {
        'university_id': universityId,
        'limit': limit,
      });
      final data = response.data as Map<String, dynamic>;
      final list = data['leaderboard'] as List<dynamic>? ?? [];
      return list
          .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Kullanıcının kendi sıralamasını al (top N'de değilse bile)
  Future<LeaderboardEntry?> getMyRank(String universityId) async {
    try {
      final response = await _api.get('/user/gamification/my-rank', params: {
        'university_id': universityId,
      });
      final data = response.data as Map<String, dynamic>;
      if (data.isEmpty) return null;
      return LeaderboardEntry.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Badge>> getMyBadges() async {
    try {
      final response = await _api.get('/user/gamification/badges');
      final data = response.data as Map<String, dynamic>;
      final list = data['badges'] as List<dynamic>? ?? [];
      return list
          .map((e) => Badge.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
