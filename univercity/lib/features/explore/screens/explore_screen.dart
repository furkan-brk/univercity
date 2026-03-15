import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/explore/controllers/explore_controller.dart';
import 'package:unipp/features/explore/services/explore_service.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/shared/models/user_model.dart';
import 'package:unipp/shared/widgets/app_chip.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_post_grid_tile.dart';
import 'package:unipp/shared/widgets/app_search_bar.dart';
import 'package:unipp/shared/widgets/app_section_header.dart';
import 'package:unipp/shared/widgets/app_university_badge.dart';
import 'package:unipp/shared/widgets/app_user_tile.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';
import 'package:unipp/routes/app_routes.dart';

/// Nallagram-inspired Explore screen with:
/// - Debounced search bar
/// - Category tab chips (Trending / Users / Universities / Tags)
/// - Instagram-style trending post grid (default view)
/// - User search results with university badges
/// - University discovery cards
/// - Trending hashtag list
class Explore extends StatefulWidget {
  const Explore({super.key});

  @override
  State<Explore> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  final _searchCtrl = TextEditingController();
  late final ExploreController _controller;
  late final Worker _searchSyncWorker;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ExploreController>();
    // Keep text field in sync when tag-based search updates the query
    _searchSyncWorker = ever(_controller.searchQuery, (String q) {
      if (_searchCtrl.text != q) {
        _searchCtrl.text = q;
        _searchCtrl.selection =
            TextSelection.collapsed(offset: q.length);
      }
    });
  }

  @override
  void dispose() {
    _searchSyncWorker.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Search bar ────────────────────────────────────────────
            AppSearchBar(
              hint: 'Keşfet: kişi, içerik, üniversite...',
              controller: _searchCtrl,
              onChanged: (q) => _controller.onSearchChanged(q),
              onClear: () {
                _searchCtrl.clear();
                _controller.clearSearch();
              },
            ),

            // ── Tab chips ─────────────────────────────────────────────
            Obx(() {
              if (_controller.searchQuery.value.isNotEmpty) {
                return const SizedBox.shrink();
              }
              return _TabChips(
                currentTab: _controller.currentTab.value,
                onTabChanged: _controller.switchTab,
              );
            }),

            // ── Content ───────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                // Search mode
                if (_controller.searchQuery.value.isNotEmpty) {
                  return _SearchResults(controller: _controller);
                }

                // Tab-based content
                switch (_controller.currentTab.value) {
                  case ExploreTab.trending:
                    return _TrendingGrid(controller: _controller);
                  case ExploreTab.users:
                    return _UserSuggestions(controller: _controller);
                  case ExploreTab.universities:
                    return _UniversityDiscovery(controller: _controller);
                  case ExploreTab.tags:
                    return _TrendingTagsList(controller: _controller);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB CHIPS
// ═══════════════════════════════════════════════════════════════════════════

class _TabChips extends StatelessWidget {
  final ExploreTab currentTab;
  final ValueChanged<ExploreTab> onTabChanged;

  const _TabChips({required this.currentTab, required this.onTabChanged});

  static const _tabs = [
    (ExploreTab.trending, 'Trend', Icons.local_fire_department_rounded),
    (ExploreTab.users, 'Kişiler', Icons.people_outline),
    (ExploreTab.universities, 'Üniversiteler', Icons.school_outlined),
    (ExploreTab.tags, 'Etiketler', Icons.tag),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final tab = _tabs[i];
          final isSelected = currentTab == tab.$1;
          return AppChip(
            label: tab.$2,
            isSelected: isSelected,
            icon: tab.$3,
            onTap: () => onTabChanged(tab.$1),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TRENDING GRID — Instagram-style 3-column layout (uses AppPostGridTile)
// ═══════════════════════════════════════════════════════════════════════════

class _TrendingGrid extends StatelessWidget {
  final ExploreController controller;
  const _TrendingGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.trendingLoading.value && controller.trendingPosts.isEmpty) {
        return _buildShimmerGrid();
      }
      if (controller.trendingPosts.isEmpty) {
        return AppEmptyState(
          icon: Icons.explore_outlined,
          title: 'Keşfet',
          subtitle: 'Trend içerikler yükleniyor...',
          onRefresh: () => controller.loadTrendingPosts(refresh: true),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.loadTrendingPosts(refresh: true),
        child: CustomScrollView(
          slivers: [
            // Recent searches section
            if (controller.searchHistory.isNotEmpty)
              SliverToBoxAdapter(
                child: _RecentSearches(controller: controller),
              ),

            // Trending tags horizontal strip
            if (controller.trendingTags.isNotEmpty)
              SliverToBoxAdapter(
                child: _TrendingTagStrip(tags: controller.trendingTags),
              ),

            // Adaptive grid using AppPostGridTile
            SliverPadding(
              padding: const EdgeInsets.all(2),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= controller.trendingPosts.length) {
                      return null;
                    }
                    final post = controller.trendingPosts[index];
                    return AppPostGridTile(
                      id: post.id,
                      mediaUrls: post.mediaUrls,
                      content: post.content,
                      likeCount: post.likeCount,
                      universityName: post.universityName,
                      isBetweenScope: post.scope == PostScope.between,
                    );
                  },
                  childCount: controller.trendingPosts.length,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: AppResponsive.of(context).gridColumns(minExtent: 120),
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildShimmerGrid() {
    return LayoutBuilder(builder: (context, _) {
      final cols = AppResponsive.of(context).gridColumns(minExtent: 120);
      return GridView.builder(
        padding: const EdgeInsets.all(2),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
        ),
        itemCount: cols * 5,
      itemBuilder: (_, i) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.3, end: 0.8),
        duration: const Duration(milliseconds: 800),
        builder: (_, value, __) => Container(
          color: Color.lerp(
            AppColors.shimmerBase,
            AppColors.scaffoldBg,
            value,
          ),
        ),
      ),
      );
    });
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TRENDING TAG HORIZONTAL STRIP
// ═══════════════════════════════════════════════════════════════════════════

class _TrendingTagStrip extends StatelessWidget {
  final List<TrendingTag> tags;
  const _TrendingTagStrip({required this.tags});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: tags.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final tag = tags[i];
          return GestureDetector(
            onTap: () =>
                Get.find<ExploreController>().searchByTag(tag.name),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department,
                      size: 14, color: AppColors.trendingOrange),
                  const SizedBox(width: 4),
                  Text(
                    '#${tag.name}',
                    style: AppTextStyles.tagName,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${tag.postCount}',
                    style: AppTextStyles.meta,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SEARCH RESULTS — combined users + posts (uses AppUserTile, AppPostGridTile)
// ═══════════════════════════════════════════════════════════════════════════

class _SearchResults extends StatelessWidget {
  final ExploreController controller;
  const _SearchResults({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isSearching.value) {
        return ListView.builder(
          itemCount: 5,
          itemBuilder: (_, __) => const ListTileSkeleton(),
        );
      }

      final users = controller.userResults;
      final posts = controller.searchResults;

      if (users.isEmpty && posts.isEmpty) {
        return AppEmptyState(
          icon: Icons.search_off,
          title: '"${controller.searchQuery.value}" için sonuç bulunamadı',
        );
      }

      return ListView(
        children: [
          // Users section (AppSectionHeader + AppUserTile)
          if (users.isNotEmpty) ...[
            AppSectionHeader(title: 'Kişiler', count: users.length),
            ...users.take(5).map((u) => AppUserTile(
                  displayName: u.displayName,
                  username: u.username,
                  subtitle: '@${u.username}',
                  avatarUrl: u.avatarUrl,
                  trailing: u.universityName != null
                      ? AppUniversityBadge(name: u.universityName!)
                      : null,
                )),
            if (users.length > 5)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextButton(
                  onPressed: () => controller.switchTab(ExploreTab.users),
                  child: Text(
                    'Tüm sonuçları gör (${users.length})',
                    style: AppTextStyles.buttonLabel.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
          ],

          // Posts section (AppSectionHeader + AppPostGridTile)
          if (posts.isNotEmpty) ...[
            AppSectionHeader(title: 'İçerikler', count: posts.length),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: LayoutBuilder(builder: (context, _) {
                return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: AppResponsive.of(context).gridColumns(minExtent: 120),
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemCount: posts.length,
                itemBuilder: (context, i) {
                  final post = posts[i];
                  return AppPostGridTile(
                    id: post.id,
                    mediaUrls: post.mediaUrls,
                    content: post.content,
                    likeCount: post.likeCount,
                    universityName: post.universityName,
                    isBetweenScope: post.scope == PostScope.between,
                  );
                },
              );
              }),
            ),
          ],
        ],
      );
    });
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// USER SUGGESTIONS TAB
// ═══════════════════════════════════════════════════════════════════════════

class _UserSuggestions extends StatelessWidget {
  final ExploreController controller;
  const _UserSuggestions({required this.controller});

  @override
  Widget build(BuildContext context) {
    return const AppEmptyState(
      icon: Icons.people_outline,
      title: 'Kişi Ara',
      subtitle: 'Kullanıcı bulmak için yukarıdaki arama kutusunu kullan',
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// UNIVERSITY DISCOVERY TAB
// ═══════════════════════════════════════════════════════════════════════════

class _UniversityDiscovery extends StatelessWidget {
  final ExploreController controller;
  const _UniversityDiscovery({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.universitiesLoading.value &&
          controller.universities.isEmpty) {
        return ListView.builder(
          itemCount: 4,
          itemBuilder: (_, __) => const ListTileSkeleton(),
        );
      }
      if (controller.universities.isEmpty) {
        return AppEmptyState(
          icon: Icons.school_outlined,
          title: 'Üniversite bulunamadı',
          subtitle: 'Bağlantı kontrol et',
          onRefresh: controller.loadUniversities,
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadUniversities,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.universities.length,
          itemBuilder: (context, i) {
            return _UniversityCard(university: controller.universities[i]);
          },
        ),
      );
    });
  }
}

class _UniversityCard extends StatelessWidget {
  final University university;
  const _UniversityCard({required this.university});

  @override
  Widget build(BuildContext context) {
    final gradientIndex =
        university.id.hashCode.abs() % AppGradients.universityCards.length;
    final colors = AppGradients.universityCards[gradientIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        gradient: AppGradients.universityCard(colors),
        boxShadow: [
          BoxShadow(
            color: colors[0].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => Get.toNamed(Routes.universityDetail, arguments: {
            'name': university.name,
            'city': university.city,
          }),
          child: LayoutBuilder(builder: (context, _) {
            final r = AppResponsive.of(context);
            return Padding(
            padding: EdgeInsets.all(r.cardPadding),
            child: Row(
              children: [
                Container(
                  width: r.scale(52),
                  height: r.scale(52),
                  decoration: BoxDecoration(
                    color: AppColors.glassWhiteLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      university.shortName.isNotEmpty
                          ? university.shortName.substring(
                              0,
                              university.shortName.length > 3
                                  ? 3
                                  : university.shortName.length)
                          : '?',
                      style: AppTextStyles.h5.copyWith(
                        color: AppColors.textOnDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        university.name,
                        style: AppTextStyles.h6.copyWith(
                          color: AppColors.textOnDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (university.city != null) ...[
                            const Icon(Icons.location_on,
                                color: AppColors.textOnDarkMuted, size: 13),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                university.city!,
                                style: AppTextStyles.meta.copyWith(
                                  color: AppColors.textOnDarkMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          const Icon(Icons.language,
                              color: AppColors.textOnDarkMuted, size: 13),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              university.domain,
                              style: AppTextStyles.meta.copyWith(
                                color: AppColors.textOnDarkMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textOnDarkMuted),
              ],
            ),
          );
          }),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TRENDING TAGS TAB
// ═══════════════════════════════════════════════════════════════════════════

class _TrendingTagsList extends StatelessWidget {
  final ExploreController controller;
  const _TrendingTagsList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.trendingTags.isEmpty) {
        return AppEmptyState(
          icon: Icons.tag,
          title: 'Etiket bulunamadı',
          subtitle: 'Henüz trend etiket yok',
          onRefresh: controller.loadTrendingTags,
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadTrendingTags,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.trendingTags.length,
          itemBuilder: (context, i) {
            final tag = controller.trendingTags[i];
            return _TagListTile(tag: tag, rank: i + 1);
          },
        ),
      );
    });
  }
}

class _TagListTile extends StatelessWidget {
  final TrendingTag tag;
  final int rank;
  const _TagListTile({required this.tag, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDim,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: rank <= 3
                ? AppColors.rankGoldBg
                : AppColors.inputFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: AppTextStyles.rankNumber.copyWith(
                color: rank <= 3
                    ? AppColors.rankGoldText
                    : AppColors.iconDefault,
              ),
            ),
          ),
        ),
        title: Text(
          '#${tag.name}',
          style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
        ),
        subtitle: Text(
          '${tag.postCount} gönderi',
          style: AppTextStyles.meta,
        ),
        trailing: const Icon(Icons.trending_up,
            color: AppColors.trendingGreen, size: 20),
        onTap: () => Get.find<ExploreController>().searchByTag(tag.name),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// RECENT SEARCHES
// ═══════════════════════════════════════════════════════════════════════════

class _RecentSearches extends StatelessWidget {
  final ExploreController controller;
  const _RecentSearches({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.searchHistory.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Son Aramalar',
                  style: AppTextStyles.h6,
                ),
                GestureDetector(
                  onTap: controller.clearSearchHistory,
                  child: Text(
                    'Temizle',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: controller.searchHistory.map((query) {
                return GestureDetector(
                  onTap: () => controller.searchByTag(query),
                  onLongPress: () => controller.removeSearchHistoryItem(query),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history,
                            size: 14, color: AppColors.subtitleText),
                        const SizedBox(width: 6),
                        Text(
                          query,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.bodyText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, color: AppColors.borderLight),
          ],
        ),
      );
    });
  }
}
