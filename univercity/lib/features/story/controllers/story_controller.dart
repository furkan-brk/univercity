import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/core/utils/app_logger.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/story/models/story_model.dart';
import 'package:unipp/features/story/services/story_service.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class StoryController extends GetxController {
  final StoryService _storyService = Get.find<StoryService>();

  final stories = <Story>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchStories();
  }

  Future<void> fetchStories() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _storyService.getActiveStories();
      stories.assignAll(result);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error(e.message);
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
      AppSnackbar.error('Hikayeler yüklenemedi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createStory({
    required String mediaUrl,
    String type = 'image',
  }) async {
    try {
      final story = await _storyService.createStory(
        mediaUrl: mediaUrl,
        type: type,
      );
      if (story != null) {
        stories.insert(0, story);
        // Refresh gamification points after story creation (+5 XP)
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().refreshPoints().ignore();
        }
        AppSnackbar.success('Basarili', message: 'Hikaye paylasildi');
      } else {
        AppSnackbar.error('Hikaye paylasilamadi');
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error(e.message);
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
      AppSnackbar.error('Hikaye paylasilamadi');
    }
  }

  Future<void> viewStory(String storyId) async {
    try {
      final success = await _storyService.viewStory(storyId);
      if (success) {
        final index = stories.indexWhere((s) => s.id == storyId);
        if (index >= 0) {
          final old = stories[index];
          stories[index] = Story(
            id: old.id,
            authorId: old.authorId,
            authorUsername: old.authorUsername,
            authorAvatarUrl: old.authorAvatarUrl,
            authorLevel: old.authorLevel,
            universityId: old.universityId,
            mediaUrl: old.mediaUrl,
            type: old.type,
            viewCount: old.viewCount + 1,
            isViewed: true,
            expiresAt: old.expiresAt,
            createdAt: old.createdAt,
          );
        }
      }
    } catch (e) {
      // Silent fail — story view is non-critical
      AppLogger.error('viewStory failed: $e');
    }
  }

  /// Group stories by author for the stories row display
  Map<String, List<Story>> get storiesByAuthor {
    final map = <String, List<Story>>{};
    for (final story in stories) {
      map.putIfAbsent(story.authorId, () => []).add(story);
    }
    return map;
  }
}
