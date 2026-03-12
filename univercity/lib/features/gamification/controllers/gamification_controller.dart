import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/features/gamification/services/gamification_service.dart';

class GamificationController extends GetxController {
  final GamificationService _service = Get.find<GamificationService>();
  final AuthController _authController = Get.find<AuthController>();

  // ── State ──────────────────────────────────────────────────────────────
  final points = Rxn<UserPoints>();
  final leaderboard = <LeaderboardEntry>[].obs;
  final badges = <Badge>[].obs;
  final levelConfig = const LevelConfig().obs;

  // Kullanıcının kendi sırası (leaderboard'da top N'de değilse bile)
  final myRank = Rxn<LeaderboardEntry>();

  // ── Loading states ─────────────────────────────────────────────────────
  final isLoading = false.obs;
  final leaderboardLoading = false.obs;
  final badgesLoading = false.obs;

  // ── Error states ───────────────────────────────────────────────────────
  final pointsError = RxnString();
  final leaderboardError = RxnString();
  final badgesError = RxnString();

  // ── Leaderboard filter ─────────────────────────────────────────────────
  /// 'all' = global leaderboard, 'university' = scoped to user's university
  final leaderboardFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPoints();
  }

  // ── Points ─────────────────────────────────────────────────────────────
  Future<void> fetchPoints() async {
    isLoading.value = true;
    pointsError.value = null;
    try {
      points.value = await _service.getMyPoints();
    } catch (e) {
      pointsError.value = 'Puanlar yüklenemedi. Tekrar deneyin.';
      Get.snackbar(
        'Bağlantı Hatası',
        'Puan bilgisi yüklenemedi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── Leaderboard ────────────────────────────────────────────────────────
  Future<void> fetchLeaderboard() async {
    final user = _authController.user.value;
    if (user == null) return;

    leaderboardLoading.value = true;
    leaderboardError.value = null;
    try {
      // Apply current filter — 'university' scope or global 'all'
      final universityId = leaderboardFilter.value == 'university'
          ? (user.universityId ?? '')
          : '';
      final entries = await _service.getLeaderboard(universityId);
      leaderboard.assignAll(entries);

      // Kullanıcının kendi sırasını bul veya ayrı endpoint'ten al
      final myUserId = user.id;
      final inList = entries.where((e) => e.userId == myUserId);
      if (inList.isNotEmpty) {
        myRank.value = inList.first;
      } else {
        // Top listede değilse ayrı endpoint'ten kendi sırasını al
        myRank.value = await _service.getMyRank(universityId);
      }
    } catch (e) {
      leaderboardError.value = 'Sıralama yüklenemedi. Tekrar deneyin.';
    } finally {
      leaderboardLoading.value = false;
    }
  }

  /// Leaderboard filtresini değiştirir ve yeniden yükler.
  void setLeaderboardFilter(String filter) {
    if (filter == leaderboardFilter.value) return;
    leaderboardFilter.value = filter;
    fetchLeaderboard();
  }

  // ── Badges ─────────────────────────────────────────────────────────────
  Future<void> fetchBadges() async {
    badgesLoading.value = true;
    badgesError.value = null;
    try {
      final result = await _service.getMyBadges();
      badges.assignAll(result);
    } catch (e) {
      badgesError.value = 'Rozetler yüklenemedi. Tekrar deneyin.';
    } finally {
      badgesLoading.value = false;
    }
  }

  // ── Refresh all ────────────────────────────────────────────────────────
  Future<void> refreshAll() async {
    await Future.wait([
      fetchPoints(),
      fetchLeaderboard(),
      fetchBadges(),
    ]);
  }

  /// Fire-and-forget XP refresh — call after any XP-earning action.
  /// Does NOT show loading state or error snackbar to keep UX clean.
  Future<void> refreshPoints() async {
    try {
      points.value = await _service.getMyPoints();
    } catch (_) {
      // Silently ignore — XP display is non-critical
    }
  }
}
