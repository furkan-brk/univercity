import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/features/activity/models/notification_model.dart';

class ActivityService {
  final ApiClient _api = Get.find<ApiClient>();

  /// Fetch notifications from API, with optional type filter.
  /// Falls back to mock data while the endpoint is not ready.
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
    } on DioException catch (_) {
      // API not ready yet — return mock data for development
      return _mockNotifications(type);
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
    } on DioException catch (_) {
      return {'new_followers': 12, 'unfollowed': 3};
    }
  }

  /// Mark a notification as read.
  Future<bool> markAsRead(String id) async {
    try {
      await _api.post('/activity/notifications/$id/read');
      return true;
    } on DioException catch (_) {
      // Optimistic update — return true for mock mode
      return true;
    }
  }

  /// Mock notifications for development while API endpoint is not ready.
  List<AppNotification> _mockNotifications(String? type) {
    final now = DateTime.now();
    final all = <AppNotification>[
      AppNotification(
        id: '1',
        type: NotificationType.like,
        actorId: 'u1',
        actorName: 'Ahmet Yilmaz',
        targetId: 'p1',
        targetPreview: 'Kampuste bugun harika...',
        createdAt: now.subtract(const Duration(minutes: 5)),
        isRead: false,
      ),
      AppNotification(
        id: '2',
        type: NotificationType.comment,
        actorId: 'u2',
        actorName: 'Ayse Kaya',
        targetId: 'p2',
        targetPreview: 'Cok guzel bir paylasim!',
        createdAt: now.subtract(const Duration(minutes: 15)),
        isRead: false,
      ),
      AppNotification(
        id: '3',
        type: NotificationType.follow,
        actorId: 'u3',
        actorName: 'Mehmet Demir',
        createdAt: now.subtract(const Duration(hours: 1)),
        isRead: true,
      ),
      AppNotification(
        id: '4',
        type: NotificationType.mention,
        actorId: 'u4',
        actorName: 'Zeynep Celik',
        targetId: 'p3',
        targetPreview: '@sen bu etkinlige gelmeli...',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
      AppNotification(
        id: '5',
        type: NotificationType.eventInvite,
        actorId: 'u5',
        actorName: 'Emre Sahin',
        targetId: 'e1',
        targetPreview: 'Yazilim Kulubu Bulusmasi',
        createdAt: now.subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      AppNotification(
        id: '6',
        type: NotificationType.like,
        actorId: 'u6',
        actorName: 'Fatma Arslan',
        targetId: 'p4',
        targetPreview: 'Sinav haftasi motivasyon...',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: true,
      ),
      AppNotification(
        id: '7',
        type: NotificationType.comment,
        actorId: 'u7',
        actorName: 'Can Ozturk',
        targetId: 'p5',
        targetPreview: 'Katiliyorum, harika fikir!',
        createdAt: now.subtract(const Duration(hours: 8)),
        isRead: true,
      ),
      AppNotification(
        id: '8',
        type: NotificationType.follow,
        actorId: 'u8',
        actorName: 'Elif Yildiz',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];

    if (type == null || type == 'all') return all;

    final filterType = NotificationType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => NotificationType.like,
    );
    return all.where((n) => n.type == filterType).toList();
  }
}
