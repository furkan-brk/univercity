import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/features/feed/services/post_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/shared/widgets/app_confirm_dialog.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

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
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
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
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      betweenLoading.value = false;
    }
  }

  /// Helper: apply an update to a post in both feed lists by id.
  void _updatePostInFeeds(String postId, Post Function(Post) updater) {
    final inUniIdx = inUniFeed.indexWhere((p) => p.id == postId);
    if (inUniIdx >= 0) {
      inUniFeed[inUniIdx] = updater(inUniFeed[inUniIdx]);
    }
    final betweenIdx = betweenFeed.indexWhere((p) => p.id == postId);
    if (betweenIdx >= 0) {
      betweenFeed[betweenIdx] = updater(betweenFeed[betweenIdx]);
    }
  }

  Future<void> toggleLike(Post post) async {
    // Optimistic UI: toggle immediately
    final optimisticLiked = !post.isLiked;
    final optimisticCount = optimisticLiked
        ? post.likeCount + 1
        : (post.likeCount - 1).clamp(0, 999999);

    _updatePostInFeeds(post.id, (p) => p.copyWith(
      isLiked: optimisticLiked,
      likeCount: optimisticCount,
    ));

    try {
      final result = await _postService.likePost(post.id);
      // Reconcile with server response
      _updatePostInFeeds(post.id, (p) => p.copyWith(
        isLiked: result.liked,
        likeCount: result.likeCount,
      ));
      // XP hook: refresh points after like action (fire-and-forget)
      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().refreshPoints().ignore();
      }
    } on ApiException catch (e) {
      debugPrint('FeedController.toggleLike API error: $e');
      _updatePostInFeeds(post.id, (p) => p.copyWith(
        isLiked: post.isLiked,
        likeCount: post.likeCount,
      ));
    } catch (e) {
      debugPrint('FeedController.toggleLike unexpected error: $e');
      _updatePostInFeeds(post.id, (p) => p.copyWith(
        isLiked: post.isLiked,
        likeCount: post.likeCount,
      ));
    }
  }

  /// Toggle save/bookmark on a post (optimistic).
  Future<void> toggleSave(Post post) async {
    final optimisticSaved = !post.isSaved;
    final optimisticCount = optimisticSaved
        ? post.saveCount + 1
        : (post.saveCount - 1).clamp(0, 999999);

    _updatePostInFeeds(post.id, (p) => p.copyWith(
      isSaved: optimisticSaved,
      saveCount: optimisticCount,
    ));

    try {
      final result = await _postService.toggleSave(post.id);
      _updatePostInFeeds(post.id, (p) => p.copyWith(
        isSaved: result.saved,
        saveCount: result.saveCount,
      ));
    } on ApiException catch (e) {
      debugPrint('FeedController.toggleSave API error: $e');
      _updatePostInFeeds(post.id, (p) => p.copyWith(
        isSaved: post.isSaved,
        saveCount: post.saveCount,
      ));
    } catch (e) {
      debugPrint('FeedController.toggleSave unexpected error: $e');
      _updatePostInFeeds(post.id, (p) => p.copyWith(
        isSaved: post.isSaved,
        saveCount: post.saveCount,
      ));
    }
  }

  /// Delete a post with confirmation dialog.
  Future<void> deletePost(String postId) async {
    final confirmed = await AppConfirmDialog.show(
      title: 'Gönderiyi Sil',
      message: 'Bu gönderi kalıcı olarak silinecek. Devam etmek istiyor musunuz?',
      cancelText: 'Vazgeç',
      confirmText: 'Sil',
      isDangerous: true,
    );
    if (confirmed != true) return;

    // Optimistic removal — keep copies for rollback
    final inUniIdx = inUniFeed.indexWhere((p) => p.id == postId);
    final betweenIdx = betweenFeed.indexWhere((p) => p.id == postId);
    Post? removedInUni;
    Post? removedBetween;

    if (inUniIdx >= 0) {
      removedInUni = inUniFeed.removeAt(inUniIdx);
    }
    if (betweenIdx >= 0) {
      removedBetween = betweenFeed.removeAt(betweenIdx);
    }

    try {
      await _postService.deletePost(postId);
      AppSnackbar.success('Silindi', message: 'Gönderi başarıyla silindi');
    } on ApiException catch (e) {
      debugPrint('FeedController.deletePost API error: $e');
      // Rollback
      if (removedInUni != null && inUniIdx >= 0) {
        inUniFeed.insert(inUniIdx.clamp(0, inUniFeed.length), removedInUni);
      }
      if (removedBetween != null && betweenIdx >= 0) {
        betweenFeed.insert(betweenIdx.clamp(0, betweenFeed.length), removedBetween);
      }
      AppSnackbar.error('Hata', message: e.message);
    } catch (e) {
      debugPrint('FeedController.deletePost unexpected error: $e');
      if (removedInUni != null && inUniIdx >= 0) {
        inUniFeed.insert(inUniIdx.clamp(0, inUniFeed.length), removedInUni);
      }
      if (removedBetween != null && betweenIdx >= 0) {
        betweenFeed.insert(betweenIdx.clamp(0, betweenFeed.length), removedBetween);
      }
      AppSnackbar.error('Hata', message: 'Gönderi silinemedi');
    }
  }

  void addPost(Post post) {
    inUniFeed.insert(0, post);
  }
}
