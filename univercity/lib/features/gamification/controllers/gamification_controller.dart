import 'package:get/get.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/features/gamification/services/gamification_service.dart';

class GamificationController extends GetxController {
  final GamificationService _service = Get.find<GamificationService>();
  final AuthController _authController = Get.find<AuthController>();

  final points = Rxn<UserPoints>();
  final leaderboard = <LeaderboardEntry>[].obs;
  final badges = <Badge>[].obs;
  final isLoading = false.obs;
  final leaderboardLoading = false.obs;
  final badgesLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPoints();
  }

  Future<void> fetchPoints() async {
    isLoading.value = true;
    try {
      points.value = await _service.getMyPoints();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLeaderboard() async {
    final user = _authController.user.value;
    if (user == null) return;

    leaderboardLoading.value = true;
    try {
      final universityId = user.universityId ?? '';
      final entries = await _service.getLeaderboard(universityId);
      leaderboard.assignAll(entries);
    } catch (_) {
    } finally {
      leaderboardLoading.value = false;
    }
  }

  Future<void> fetchBadges() async {
    badgesLoading.value = true;
    try {
      final result = await _service.getMyBadges();
      badges.assignAll(result);
    } catch (_) {
    } finally {
      badgesLoading.value = false;
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      fetchPoints(),
      fetchLeaderboard(),
      fetchBadges(),
    ]);
  }
}
