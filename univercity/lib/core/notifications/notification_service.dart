import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/routes/app_routes.dart';

/// Push notification service.
///
/// Currently a stub -- full Firebase Cloud Messaging integration requires
/// platform-specific configuration (google-services.json / GoogleService-Info.plist).
/// When Firebase is configured, uncomment the FCM imports and implementation.
class NotificationService extends GetxService {
  final RxString fcmToken = ''.obs;

  /// Initialize the notification service.
  /// Call this after Firebase.initializeApp() in main.dart.
  Future<NotificationService> init() async {
    if (kDebugMode) {
      debugPrint('NotificationService: initialized (FCM stub mode)');
    }
    // TODO: When Firebase is configured:
    // 1. Import firebase_messaging and firebase_core
    // 2. await FirebaseMessaging.instance.requestPermission();
    // 3. final token = await FirebaseMessaging.instance.getToken();
    // 4. if (token != null) await saveTokenToBackend(token);
    // 5. FirebaseMessaging.instance.onTokenRefresh.listen(saveTokenToBackend);
    // 6. FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    // 7. FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
    // 8. Check getInitialMessage() for cold-start tap
    return this;
  }

  /// Get the current FCM token (empty in stub mode).
  Future<String?> getToken() async {
    // TODO: return FirebaseMessaging.instance.getToken();
    return null;
  }

  /// Save FCM token to backend for push delivery.
  Future<void> saveTokenToBackend(String token) async {
    try {
      final api = Get.find<ApiClient>();
      await api.post('/user/fcm-token', data: {
        'token': token,
        'device_type': GetPlatform.isAndroid ? 'android' : 'ios',
      });
      fcmToken.value = token;
    } catch (e) {
      debugPrint('NotificationService: save token failed: $e');
    }
  }

  /// Delete FCM token from backend (call on logout).
  Future<void> deleteTokenFromBackend() async {
    if (fcmToken.value.isEmpty) return;
    try {
      final api = Get.find<ApiClient>();
      await api.delete('/user/fcm-token');
      fcmToken.value = '';
    } catch (e) {
      debugPrint('NotificationService: delete token failed: $e');
    }
  }

  /// Handle notification tap -- navigate to appropriate screen.
  void handleNotificationTap(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    final targetId = data['target_id'] as String?;
    if (type == null) return;

    switch (type) {
      case 'like':
      case 'comment':
        if (targetId != null) {
          Get.toNamed(Routes.postDetail, arguments: targetId);
        }
        break;
      case 'follow':
        if (targetId != null) {
          Get.toNamed(
            Routes.userProfile,
            arguments: {'username': targetId},
          );
        }
        break;
      case 'message':
        if (targetId != null) {
          Get.toNamed(
            Routes.chatDetail,
            arguments: {'conversation_id': targetId},
          );
        }
        break;
      case 'event_invite':
        if (targetId != null) {
          Get.toNamed(Routes.eventDetail, arguments: targetId);
        }
        break;
    }
  }

  // TODO: When Firebase is configured, add these private handlers:
  //
  // void _handleForegroundMessage(RemoteMessage message) {
  //   // Show local notification using flutter_local_notifications
  //   debugPrint('Foreground message: ${message.notification?.title}');
  // }
  //
  // void _handleNotificationTap(RemoteMessage message) {
  //   handleNotificationTap(message.data);
  // }
}
