import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/activity/models/notification_model.dart';
import 'package:unipp/features/activity/services/activity_service.dart';
import 'package:unipp/features/profile/services/user_service.dart';
import 'package:unipp/shared/models/user_model.dart';

/// Activity / Notifications controller.
/// Tracks follower stats, follow suggestions, and the notification feed.
class ActivityController extends GetxController {
  final UserService _userService = Get.find<UserService>();
  final ActivityService _activityService = Get.find<ActivityService>();

  // ── Existing state ──────────────────────────────────────────────────────
  final RxInt newFollowers = 0.obs;
  final RxInt unfollowed = 0.obs;
  final RxList<AppUser> suggestions = <AppUser>[].obs;
  final RxBool isLoading = false.obs;

  // ── Notification state ──────────────────────────────────────────────────
  final RxList<AppNotification> notifications = <AppNotification>[].obs;
  final RxList<AppNotification> filteredNotifications = <AppNotification>[].obs;
  final RxString activeTab = 'all'.obs;
  final RxBool notificationsLoading = false.obs;
  final Rxn<String> notificationsError = Rxn<String>();

  @override
  void onInit() {
    super.onInit();
    refreshData();
  }

  Future<void> refreshData() async {
    await Future.wait([
      _loadStats(),
      _loadSuggestions(),
      _loadNotifications(),
    ]);
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _activityService.getStats();
      newFollowers.value = stats['new_followers'] ?? 0;
      unfollowed.value = stats['unfollowed'] ?? 0;
    } on ApiException catch (e) {
      debugPrint('ActivityController._loadStats API error: $e');
      newFollowers.value = 0;
      unfollowed.value = 0;
    } catch (e) {
      debugPrint('ActivityController._loadStats unexpected error: $e');
      newFollowers.value = 0;
      unfollowed.value = 0;
    }
  }

  Future<void> _loadSuggestions() async {
    isLoading.value = true;
    try {
      final results = await _userService.searchUsers('');
      suggestions.assignAll(results);
    } on ApiException catch (e) {
      debugPrint('ActivityController._loadSuggestions API error: $e');
      suggestions.clear();
    } catch (e) {
      debugPrint('ActivityController._loadSuggestions unexpected error: $e');
      suggestions.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadNotifications() async {
    notificationsLoading.value = true;
    notificationsError.value = null;
    try {
      final result = await _activityService.getNotifications();
      notifications.assignAll(result);
      _applyFilter();
    } on ApiException catch (e) {
      notificationsError.value = e.message;
    } catch (e) {
      debugPrint('ActivityController._loadNotifications unexpected error: $e');
      notificationsError.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      notificationsLoading.value = false;
    }
  }

  /// Switch between tabs: 'all', 'like', 'comment', 'follow'
  void switchTab(String tab) {
    activeTab.value = tab;
    _applyFilter();
  }

  void _applyFilter() {
    if (activeTab.value == 'all') {
      filteredNotifications.assignAll(notifications);
    } else {
      final filterType = NotificationType.values.firstWhere(
        (e) => e.name == activeTab.value,
        orElse: () => NotificationType.like,
      );
      filteredNotifications.assignAll(
        notifications.where((n) => n.type == filterType).toList(),
      );
    }
  }

  /// Mark a single notification as read.
  Future<void> markAsRead(String id) async {
    try {
      final success = await _activityService.markAsRead(id);
      if (success) {
        final idx = notifications.indexWhere((n) => n.id == id);
        if (idx != -1) {
          notifications[idx] = notifications[idx].copyWith(isRead: true);
          _applyFilter();
        }
      }
    } catch (_) {
      // Mark-as-read is non-critical; silently ignore
    }
  }

  /// Count of unread notifications.
  int get unreadCount => notifications.where((n) => !n.isRead).length;
}
