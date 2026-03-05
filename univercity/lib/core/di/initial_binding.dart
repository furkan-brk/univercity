import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/auth/auth_manager.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/auth/services/auth_service.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/services/post_service.dart';
import 'package:unipp/features/profile/controllers/profile_controller.dart';
import 'package:unipp/features/profile/services/user_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/services/gamification_service.dart';
import 'package:unipp/features/story/controllers/story_controller.dart';
import 'package:unipp/features/story/services/story_service.dart';
import 'package:unipp/features/clubs/controllers/club_controller.dart';
import 'package:unipp/features/clubs/services/club_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Core infrastructure ────────────────────────────────────────────────
    Get.lazyPut<ApiClient>(() => ApiClient(), fenix: true);
    Get.lazyPut<AuthManager>(() => AuthManager(), fenix: true);

    // ── Services ───────────────────────────────────────────────────────────
    Get.lazyPut<AuthService>(
      () => AuthService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<PostService>(() => PostService(), fenix: true);
    Get.lazyPut<UserService>(() => UserService(), fenix: true);
    Get.lazyPut<StoryService>(() => StoryService(), fenix: true);
    Get.lazyPut<ClubService>(() => ClubService(), fenix: true);
    Get.lazyPut<GamificationService>(() => GamificationService(), fenix: true);

    // ── Controllers ────────────────────────────────────────────────────────
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<FeedController>(() => FeedController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<StoryController>(() => StoryController(), fenix: true);
    Get.lazyPut<ClubController>(() => ClubController(), fenix: true);
    Get.lazyPut<GamificationController>(() => GamificationController(), fenix: true);
  }
}
