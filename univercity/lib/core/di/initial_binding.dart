import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/auth/auth_manager.dart';
import 'package:unipp/features/activity/controllers/activity_controller.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/auth/services/auth_service.dart';
import 'package:unipp/features/comments/controllers/comment_controller.dart';
import 'package:unipp/features/comments/services/comment_service.dart';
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
import 'package:unipp/features/activity/services/activity_service.dart';
import 'package:unipp/features/chat/controllers/chat_controller.dart';
import 'package:unipp/features/chat/services/chat_service.dart';
import 'package:unipp/features/chat/services/chat_socket_service.dart';
import 'package:unipp/features/create/controllers/file_controller.dart';
import 'package:unipp/features/events/controllers/event_controller.dart';
import 'package:unipp/features/events/services/event_service.dart';
import 'package:unipp/features/explore/controllers/explore_controller.dart';
import 'package:unipp/features/explore/services/explore_service.dart';
import 'package:unipp/features/settings/controllers/settings_controller.dart';
import 'package:unipp/core/api/upload_service.dart';
import 'package:unipp/features/blog/services/blog_service.dart';
import 'package:unipp/features/blog/controllers/blog_controller.dart';
import 'package:unipp/core/notifications/notification_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Core infrastructure ────────────────────────────────────────────────
    Get.lazyPut<ApiClient>(() => ApiClient(), fenix: true);
    Get.lazyPut<AuthManager>(() => AuthManager(), fenix: true);

    // ── Notifications ────────────────────────────────────────────────────
    Get.lazyPut<NotificationService>(
      () => NotificationService()..init(),
      fenix: true,
    );

    // ── Services ───────────────────────────────────────────────────────────
    Get.lazyPut<AuthService>(
      () => AuthService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<PostService>(() => PostService(), fenix: true);
    Get.lazyPut<UserService>(() => UserService(), fenix: true);
    Get.lazyPut<StoryService>(() => StoryService(), fenix: true);
    Get.lazyPut<ClubService>(() => ClubService(), fenix: true);
    Get.lazyPut<EventService>(() => EventService(), fenix: true);
    Get.lazyPut<GamificationService>(() => GamificationService(), fenix: true);
    Get.lazyPut<CommentService>(() => CommentService(), fenix: true);
    Get.lazyPut<ActivityService>(() => ActivityService(), fenix: true);
    Get.lazyPut<ChatService>(() => ChatService(), fenix: true);
    Get.lazyPut<ChatSocketService>(() => ChatSocketService(), fenix: true);
    Get.lazyPut<ExploreService>(() => ExploreService(), fenix: true);
    Get.lazyPut<UploadService>(() => UploadService(), fenix: true);
    Get.lazyPut<BlogService>(() => BlogService(), fenix: true);

    // ── Controllers ────────────────────────────────────────────────────────
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<FeedController>(() => FeedController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<StoryController>(() => StoryController(), fenix: true);
    Get.lazyPut<ClubController>(() => ClubController(), fenix: true);
    Get.lazyPut<EventController>(() => EventController(), fenix: true);
    Get.lazyPut<GamificationController>(() => GamificationController(), fenix: true);
    Get.lazyPut<ActivityController>(() => ActivityController(), fenix: true);
    Get.lazyPut<CommentController>(() => CommentController(), fenix: true);
    Get.lazyPut<FileController>(() => FileController(), fenix: true);
    Get.lazyPut<ChatController>(() => ChatController(), fenix: true);
    Get.lazyPut<ExploreController>(() => ExploreController(), fenix: true);
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
    Get.lazyPut<BlogController>(() => BlogController(), fenix: true);
  }
}
