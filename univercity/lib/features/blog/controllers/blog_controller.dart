import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/blog/models/blog.dart';
import 'package:unipp/features/blog/services/blog_service.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';

class BlogController extends GetxController {
  final BlogService _blogService = Get.find<BlogService>();

  // ── State ──────────────────────────────────────────────────────────────────
  final RxList<Blog> blogs = <Blog>[].obs;
  final RxList<Blog> featuredBlogs = <Blog>[].obs;
  final Rxn<Blog> selectedBlog = Rxn<Blog>();
  final RxBool isLoading = false.obs;
  final RxBool isFeaturedLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString selectedCategory = ''.obs;

  // ── Pagination ─────────────────────────────────────────────────────────────
  int _offset = 0;
  final int _limit = 20;
  final RxBool hasMore = true.obs;
  final RxBool isLoadingMore = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadBlogs();
    loadFeaturedBlogs();
  }

  // ── Blog list ──────────────────────────────────────────────────────────────

  Future<void> loadBlogs({bool refresh = false}) async {
    if (refresh) {
      _offset = 0;
      hasMore.value = true;
    }
    if (_offset == 0) isLoading.value = true;
    errorMessage.value = null;

    try {
      final category =
          selectedCategory.value.isEmpty ? null : selectedCategory.value;
      final result = await _blogService.getBlogs(
        category: category,
        limit: _limit,
        offset: _offset,
      );
      if (refresh || _offset == 0) {
        blogs.value = result;
      } else {
        blogs.addAll(result);
      }
      hasMore.value = result.length >= _limit;
      _offset += result.length;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
      debugPrint('BlogController.loadBlogs error: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    await loadBlogs();
  }

  // ── Featured ───────────────────────────────────────────────────────────────

  Future<void> loadFeaturedBlogs() async {
    isFeaturedLoading.value = true;
    try {
      featuredBlogs.value = await _blogService.getFeaturedBlogs(limit: 10);
    } on ApiException catch (e) {
      debugPrint('BlogController.loadFeaturedBlogs error: ${e.message}');
    } catch (e) {
      debugPrint('BlogController.loadFeaturedBlogs error: $e');
    } finally {
      isFeaturedLoading.value = false;
    }
  }

  // ── Category filter ────────────────────────────────────────────────────────

  void filterByCategory(String category) {
    selectedCategory.value = category == 'Tumu' ? '' : category;
    loadBlogs(refresh: true);
  }

  // ── Blog detail ────────────────────────────────────────────────────────────

  Future<void> loadBlogDetail(String id) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      selectedBlog.value = await _blogService.getBlogById(id);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Beklenmeyen bir hata olustu';
      debugPrint('BlogController.loadBlogDetail error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Create blog ────────────────────────────────────────────────────────────

  Future<Blog?> createBlog({
    required String title,
    required String content,
    String? summary,
    String? category,
    List<String>? tags,
    String? coverImageUrl,
  }) async {
    try {
      final blog = await _blogService.createBlog(
        title: title,
        content: content,
        summary: summary,
        category: category,
        tags: tags,
        coverImageUrl: coverImageUrl,
      );
      // Prepend the new blog to the top of the list
      blogs.insert(0, blog);
      // Refresh gamification points after blog creation (+20 XP)
      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().refreshPoints().ignore();
      }
      return blog;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (e) {
      errorMessage.value = 'Blog olusturulamadi';
      debugPrint('BlogController.createBlog error: $e');
      return null;
    }
  }

  // ── Like / Save ────────────────────────────────────────────────────────────

  Future<void> toggleLike(String blogId) async {
    final index = blogs.indexWhere((b) => b.id == blogId);
    // Optimistic update on list
    if (index != -1) {
      final blog = blogs[index];
      blogs[index] = blog.copyWith(
        isLiked: !blog.isLiked,
        likeCount: blog.isLiked ? blog.likeCount - 1 : blog.likeCount + 1,
      );
    }
    // Optimistic update on selectedBlog
    if (selectedBlog.value?.id == blogId) {
      final sb = selectedBlog.value!;
      selectedBlog.value = sb.copyWith(
        isLiked: !sb.isLiked,
        likeCount: sb.isLiked ? sb.likeCount - 1 : sb.likeCount + 1,
      );
    }

    try {
      await _blogService.toggleLike(blogId);
    } catch (e) {
      // Revert on error
      if (index != -1) {
        final blog = blogs[index];
        blogs[index] = blog.copyWith(
          isLiked: !blog.isLiked,
          likeCount: blog.isLiked ? blog.likeCount - 1 : blog.likeCount + 1,
        );
      }
      if (selectedBlog.value?.id == blogId) {
        final sb = selectedBlog.value!;
        selectedBlog.value = sb.copyWith(
          isLiked: !sb.isLiked,
          likeCount: sb.isLiked ? sb.likeCount - 1 : sb.likeCount + 1,
        );
      }
      debugPrint('BlogController.toggleLike error: $e');
    }
  }

  Future<void> toggleSave(String blogId) async {
    final index = blogs.indexWhere((b) => b.id == blogId);
    // Optimistic update on list
    if (index != -1) {
      final blog = blogs[index];
      blogs[index] = blog.copyWith(
        isSaved: !blog.isSaved,
        saveCount: blog.isSaved ? blog.saveCount - 1 : blog.saveCount + 1,
      );
    }
    // Optimistic update on selectedBlog
    if (selectedBlog.value?.id == blogId) {
      final sb = selectedBlog.value!;
      selectedBlog.value = sb.copyWith(
        isSaved: !sb.isSaved,
        saveCount: sb.isSaved ? sb.saveCount - 1 : sb.saveCount + 1,
      );
    }

    try {
      await _blogService.toggleSave(blogId);
    } catch (e) {
      // Revert on error
      if (index != -1) {
        final blog = blogs[index];
        blogs[index] = blog.copyWith(
          isSaved: !blog.isSaved,
          saveCount: blog.isSaved ? blog.saveCount - 1 : blog.saveCount + 1,
        );
      }
      if (selectedBlog.value?.id == blogId) {
        final sb = selectedBlog.value!;
        selectedBlog.value = sb.copyWith(
          isSaved: !sb.isSaved,
          saveCount: sb.isSaved ? sb.saveCount - 1 : sb.saveCount + 1,
        );
      }
      debugPrint('BlogController.toggleSave error: $e');
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Format a [DateTime] into a Turkish relative time string.
  static String formatTimeAgo(DateTime dateTime) {
    return timeago.format(dateTime, locale: 'tr');
  }

  /// Map a category string to a [Color] for tag/chip display.
  /// Falls back to a neutral dark color.
  static Color categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'yazilim':
        return const Color(0xFFE91E63);
      case 'tasarim':
        return const Color(0xFF4CAF50);
      case 'kariyer':
        return const Color(0xFFFF5722);
      case 'bilim':
        return const Color(0xFF2196F3);
      case 'seyahat':
        return const Color(0xFF00BCD4);
      case 'sanat':
        return const Color(0xFF9C27B0);
      case 'teknoloji':
        return const Color(0xFF673AB7);
      default:
        return const Color(0xFF1A1A2E);
    }
  }
}
