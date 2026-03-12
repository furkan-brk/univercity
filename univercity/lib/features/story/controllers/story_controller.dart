import 'package:get/get.dart';
import 'package:unipp/features/story/models/story_model.dart';
import 'package:unipp/features/story/services/story_service.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class StoryController extends GetxController {
  final StoryService _storyService = Get.find<StoryService>();

  final stories = <Story>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStories();
  }

  Future<void> fetchStories() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final result = await _storyService.getActiveStories();
      stories.assignAll(result);
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Hikayeler yüklenemedi');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createStory({
    required String mediaUrl,
    String type = 'image',
  }) async {
    final story = await _storyService.createStory(
      mediaUrl: mediaUrl,
      type: type,
    );
    if (story != null) {
      stories.insert(0, story);
      AppSnackbar.success('Başarılı', message: 'Hikaye paylaşıldı');
    } else {
      AppSnackbar.error('Hata', message: 'Hikaye paylaşılamadı');
    }
  }

  Future<void> viewStory(String storyId) async {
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
