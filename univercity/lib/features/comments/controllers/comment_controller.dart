import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/comments/models/comment_model.dart';
import 'package:unipp/features/comments/services/comment_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';

class CommentController extends GetxController {
  final CommentService _service = Get.find<CommentService>();

  final comments = <Comment>[].obs;
  final isLoading = false.obs;
  final isSending = false.obs;
  final errorMessage = RxnString();

  final offset = 0.obs;
  final hasMore = true.obs;

  String? postId;

  void init(String id) {
    if (postId == id) return; // Already loaded for this post
    postId = id;
    loadComments(refresh: true);
  }

  Future<void> loadComments({bool refresh = false}) async {
    if (isLoading.value || postId == null) return;
    if (refresh) {
      offset.value = 0;
      hasMore.value = true;
      comments.clear();
    }
    if (!hasMore.value) return;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await _service.getComments(
        postId!,
        limit: 20,
        offset: offset.value,
      );
      comments.addAll(results);
      offset.value += results.length;
      if (results.length < 20) hasMore.value = false;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendComment(String content) async {
    if (isSending.value || postId == null || content.trim().isEmpty) return;
    isSending.value = true;
    errorMessage.value = null;
    try {
      final comment = await _service.addComment(postId!, content.trim());
      if (comment != null) {
        comments.insert(0, comment);
        // Refresh gamification points after comment creation (+5 XP)
        if (Get.isRegistered<GamificationController>()) {
          Get.find<GamificationController>().refreshPoints().ignore();
        }
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      isSending.value = false;
    }
  }

  Future<void> toggleLike(Comment comment) async {
    if (postId == null) return;
    final index = comments.indexWhere((c) => c.id == comment.id);
    if (index < 0) return;
    // Optimistic update
    comments[index] = comment.copyWith(
      isLiked: !comment.isLiked,
      likeCount: comment.isLiked
          ? comment.likeCount - 1
          : comment.likeCount + 1,
    );
    try {
      await _service.likeComment(postId!, comment.id);
    } on ApiException catch (e) {
      debugPrint('CommentController.toggleLike API error: $e');
      final revertIndex = comments.indexWhere((c) => c.id == comment.id);
      if (revertIndex >= 0) {
        comments[revertIndex] = comment;
      }
    } catch (e) {
      debugPrint('CommentController.toggleLike unexpected error: $e');
      // Revert optimistic update on failure
      final revertIndex = comments.indexWhere((c) => c.id == comment.id);
      if (revertIndex >= 0) {
        comments[revertIndex] = comment;
      }
    }
  }

  Future<void> deleteComment(Comment comment) async {
    if (postId == null) return;
    try {
      final success = await _service.deleteComment(postId!, comment.id);
      if (success) {
        comments.removeWhere((c) => c.id == comment.id);
      }
    } on ApiException catch (e) {
      debugPrint('CommentController.deleteComment API error: $e');
      Get.snackbar('Hata', 'Yorum silinemedi');
    } catch (e) {
      debugPrint('CommentController.deleteComment unexpected error: $e');
      Get.snackbar('Hata', 'Yorum silinemedi');
    }
  }
}
