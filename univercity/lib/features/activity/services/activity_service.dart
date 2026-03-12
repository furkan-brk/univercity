import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/activity/models/notification_model.dart';

class ActivityService {
  final ApiClient _api = Get.find<ApiClient>();

  /// Fetch notifications from API, with optional type filter.
  Future<List<AppNotification>> getNotifications({String? type}) async {
    try {
      final params = <String, dynamic>{};
      if (type != null && type != 'all') {
        params['type'] = type;
      }
      final response = await _api.get('/activity/notifications', params: params);
      final data = response.data as Map<String, dynamic>;
      final list = data['notifications'] as List<dynamic>? ?? [];
      return list
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Fetch follower stats (new followers, unfollowed count).
  Future<Map<String, int>> getStats() async {
    try {
      final response = await _api.get('/activity/stats');
      final data = response.data as Map<String, dynamic>;
      return {
        'new_followers': data['new_followers'] as int? ?? 0,
        'unfollowed': data['unfollowed'] as int? ?? 0,
      };
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Mark a notification as read.
  Future<bool> markAsRead(String id) async {
    try {
      await _api.post('/activity/notifications/$id/read');
      return true;
    } on DioException catch (_) {
      // Optimistic update — return true so the UI reflects the read state
      return true;
    }
  }
}
