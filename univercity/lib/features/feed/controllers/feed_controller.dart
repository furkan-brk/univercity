import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/features/feed/services/post_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';

class FeedController extends GetxController {
  final PostService _postService = Get.find<PostService>();

  // In-university feed state
  final inUniFeed = <Post>[].obs;
  final inUniLoading = false.obs;
  final inUniOffset = 0.obs;
  final inUniHasMore = true.obs;

  // Between-university feed state
  final betweenFeed = <Post>[].obs;
  final betweenLoading = false.obs;
  final betweenOffset = 0.obs;
  final betweenHasMore = true.obs;

  final errorMessage = RxnString();

  /// Combined view of all loaded posts (used by PostCard for reactive lookup)
  List<Post> get posts => [...inUniFeed, ...betweenFeed];

  @override
  void onInit() {
    super.onInit();
    loadInUniFeed(refresh: true);
  }

  Future<void> loadInUniFeed({bool refresh = false}) async {
    if (inUniLoading.value) return;

    if (refresh) {
      inUniOffset.value = 0;
      inUniHasMore.value = true;
      inUniFeed.clear();
    }
    if (!inUniHasMore.value) return;

    inUniLoading.value = true;
    errorMessage.value = null;

    try {
      final posts = await _postService.getFeed(
        scope: 'in_university',
        limit: 20,
        offset: inUniOffset.value,
      );
      inUniFeed.addAll(posts);
      inUniOffset.value += posts.length;
      if (posts.length < 20) inUniHasMore.value = false;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
    } finally {
      inUniLoading.value = false;
    }
  }

  Future<void> loadBetweenFeed({bool refresh = false}) async {
    if (betweenLoading.value) return;

    if (refresh) {
      betweenOffset.value = 0;
      betweenHasMore.value = true;
      betweenFeed.clear();
    }
    if (!betweenHasMore.value) return;

    betweenLoading.value = true;
    errorMessage.value = null;

    try {
      final posts = await _postService.getFeed(
        scope: 'between',
        limit: 20,
        offset: betweenOffset.value,
      );
      betweenFeed.addAll(posts);
      betweenOffset.value += posts.length;
      if (posts.length < 20) betweenHasMore.value = false;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
    } finally {
      betweenLoading.value = false;
    }
  }

  Future<void> toggleLike(Post post) async {
    // Optimistic update
    final index = inUniFeed.indexWhere((p) => p.id == post.id);
    final betweenIndex = betweenFeed.indexWhere((p) => p.id == post.id);

    // Optimistic UI: toggle immediately
    final optimisticLiked = !post.isLiked;
    final optimisticCount = optimisticLiked
        ? post.likeCount + 1
        : (post.likeCount - 1).clamp(0, 999999);

    void applyUpdate(bool liked, int likeCount) {
      if (index >= 0) {
        inUniFeed[index] = Post(
          id: post.id,
          authorId: post.authorId,
          authorUsername: post.authorUsername,
          authorAvatarUrl: post.authorAvatarUrl,
          authorLevel: post.authorLevel,
          universityId: post.universityId,
          universityName: post.universityName,
          type: post.type,
          content: post.content,
          mediaUrls: post.mediaUrls,
          tags: post.tags,
          likeCount: likeCount,
          commentCount: post.commentCount,
          saveCount: post.saveCount,
          isLiked: liked,
          isSaved: post.isSaved,
          scope: post.scope,
          isOrganicFeatured: post.isOrganicFeatured,
          isManualFeatured: post.isManualFeatured,
          latitude: post.latitude,
          longitude: post.longitude,
          locationName: post.locationName,
          createdAt: post.createdAt,
        );
      }
      if (betweenIndex >= 0) {
        betweenFeed[betweenIndex] = Post(
          id: post.id,
          authorId: post.authorId,
          authorUsername: post.authorUsername,
          authorAvatarUrl: post.authorAvatarUrl,
          authorLevel: post.authorLevel,
          universityId: post.universityId,
          universityName: post.universityName,
          type: post.type,
          content: post.content,
          mediaUrls: post.mediaUrls,
          tags: post.tags,
          likeCount: likeCount,
          commentCount: post.commentCount,
          saveCount: post.saveCount,
          isLiked: liked,
          isSaved: post.isSaved,
          scope: post.scope,
          isOrganicFeatured: post.isOrganicFeatured,
          isManualFeatured: post.isManualFeatured,
          latitude: post.latitude,
          longitude: post.longitude,
          locationName: post.locationName,
          createdAt: post.createdAt,
        );
      }
    }

    // Apply optimistic update immediately
    applyUpdate(optimisticLiked, optimisticCount);

    try {
      final result = await _postService.likePost(post.id);
      // Reconcile with server response
      applyUpdate(result.liked, result.likeCount);
      // XP hook: refresh points after like action (fire-and-forget)
      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().refreshPoints().ignore();
      }
    } catch (_) {
      // Revert optimistic update on failure
      applyUpdate(post.isLiked, post.likeCount);
    }
  }

  void addPost(Post post) {
    inUniFeed.insert(0, post);
  }
}
