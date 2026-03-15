import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:unipp/core/api/api_exception.dart';
import 'package:unipp/features/explore/services/explore_service.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/shared/models/user_model.dart';

enum ExploreTab { trending, users, universities, tags }

class ExploreController extends GetxController {
  final ExploreService _service = Get.find<ExploreService>();

  // ── Search state ────────────────────────────────────────────────────────
  final searchQuery = ''.obs;
  final isSearching = false.obs;
  final searchResults = <Post>[].obs;
  final userResults = <AppUser>[].obs;

  // ── Trending grid ──────────────────────────────────────────────────────
  final trendingPosts = <Post>[].obs;
  final trendingLoading = false.obs;

  // ── Universities ───────────────────────────────────────────────────────
  final universities = <University>[].obs;
  final universitiesLoading = false.obs;

  // ── Trending tags ──────────────────────────────────────────────────────
  final trendingTags = <TrendingTag>[].obs;

  // ── Error state ───────────────────────────────────────────────────────
  final errorMessage = RxnString();

  // ── Tab state ──────────────────────────────────────────────────────────
  final currentTab = ExploreTab.trending.obs;

  // ── Search history ────────────────────────────────────────────────────
  final searchHistory = <String>[].obs;

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    _loadSearchHistory();
    _loadInitialData();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      loadTrendingPosts(),
      loadUniversities(),
      loadTrendingTags(),
    ]);
  }

  Future<void> loadTrendingPosts({bool refresh = false}) async {
    if (trendingLoading.value) return;
    trendingLoading.value = true;
    errorMessage.value = null;
    try {
      final posts = await _service.getTrendingPosts(limit: 30);
      trendingPosts.assignAll(posts);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      trendingLoading.value = false;
    }
  }

  Future<void> loadUniversities() async {
    universitiesLoading.value = true;
    try {
      final unis = await _service.getUniversities();
      universities.assignAll(unis);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu';
    } finally {
      universitiesLoading.value = false;
    }
  }

  Future<void> loadTrendingTags() async {
    try {
      final tags = await _service.getTrendingTags();
      trendingTags.assignAll(tags);
    } on ApiException catch (e) {
      // Tags are non-critical but log for debugging
      debugPrint('ExploreController.loadTrendingTags API error: $e');
    } catch (e) {
      // Tags are non-critical but log for debugging
      debugPrint('ExploreController.loadTrendingTags unexpected error: $e');
    }
  }

  /// Debounced search — called from search TextField onChanged
  void onSearchChanged(String query) {
    searchQuery.value = query;
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      searchResults.clear();
      userResults.clear();
      isSearching.value = false;
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(query.trim());
    });
  }

  Future<void> _performSearch(String query) async {
    isSearching.value = true;
    try {
      final results = await Future.wait([
        _service.searchPosts(query),
        _service.searchUsers(query),
      ]);
      searchResults.assignAll(results[0] as List<Post>);
      userResults.assignAll(results[1] as List<AppUser>);
      // Save to search history after successful search (fire-and-forget)
      _saveSearch(query).ignore();
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Arama sırasında bir hata oluştu';
    } finally {
      isSearching.value = false;
    }
  }

  // ── Search history persistence ──────────────────────────────────────────
  void _loadSearchHistory() {
    try {
      final box = Hive.box('settings');
      final history = (box.get('search_history') as List<dynamic>?)?.cast<String>() ?? [];
      searchHistory.assignAll(history);
    } catch (e) {
      debugPrint('ExploreController._loadSearchHistory error: $e');
    }
  }

  Future<void> _saveSearch(String query) async {
    if (query.trim().isEmpty) return;
    try {
      final box = Hive.box('settings');
      List<String> history = (box.get('search_history') as List<dynamic>?)?.cast<String>() ?? [];
      history.remove(query); // Remove duplicate
      history.insert(0, query);
      if (history.length > 10) history = history.sublist(0, 10);
      await box.put('search_history', history);
      searchHistory.assignAll(history);
    } catch (e) {
      debugPrint('ExploreController._saveSearch error: $e');
    }
  }

  Future<void> clearSearchHistory() async {
    try {
      final box = Hive.box('settings');
      await box.delete('search_history');
      searchHistory.clear();
    } catch (e) {
      debugPrint('ExploreController.clearSearchHistory error: $e');
    }
  }

  void removeSearchHistoryItem(String query) {
    searchHistory.remove(query);
    try {
      final box = Hive.box('settings');
      box.put('search_history', searchHistory.toList());
    } catch (e) {
      debugPrint('ExploreController.removeSearchHistoryItem error: $e');
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    searchResults.clear();
    userResults.clear();
    isSearching.value = false;
  }

  /// Search by a trending tag — triggers immediate search and updates query.
  void searchByTag(String tag) {
    searchQuery.value = tag;
    _debounce?.cancel();
    _performSearch(tag);
  }

  // ignore: use_setters_to_change_properties
  void switchTab(ExploreTab tab) {
    currentTab.value = tab;
  }

  Future<void> refresh() async {
    await _loadInitialData();
  }
}
