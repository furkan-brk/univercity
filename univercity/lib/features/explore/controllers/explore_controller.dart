import 'dart:async';
import 'package:get/get.dart';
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

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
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
      errorMessage.value = 'Beklenmeyen bir hata olustu';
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
      errorMessage.value = 'Beklenmeyen bir hata olustu';
    } finally {
      universitiesLoading.value = false;
    }
  }

  Future<void> loadTrendingTags() async {
    try {
      final tags = await _service.getTrendingTags();
      trendingTags.assignAll(tags);
    } on ApiException catch (_) {
      // Tags are non-critical; silently ignore
    } catch (_) {
      // Tags are non-critical; silently ignore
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
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Arama sirasinda bir hata olustu';
    } finally {
      isSearching.value = false;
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
