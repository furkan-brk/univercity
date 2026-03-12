import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/explore/controllers/explore_controller.dart';
import 'package:unipp/features/explore/services/explore_service.dart';
import 'package:unipp/features/feed/models/post_model.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_chip.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/app_search_bar.dart';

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
              hint: 'Kesfet: kisi, icerik, universite...',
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
    (ExploreTab.users, 'Kisiler', Icons.people_outline),
    (ExploreTab.universities, 'Universiteler', Icons.school_outlined),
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
// TRENDING GRID — Instagram-style 3-column layout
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
          title: 'Kesfet',
          subtitle: 'Trend icerikler yukleniyor...',
          onRefresh: () => controller.loadTrendingPosts(refresh: true),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.loadTrendingPosts(refresh: true),
        child: CustomScrollView(
          slivers: [
            // Trending tags horizontal strip
            if (controller.trendingTags.isNotEmpty)
              SliverToBoxAdapter(
                child: _TrendingTagStrip(tags: controller.trendingTags),
              ),

            // 3-column grid
            SliverPadding(
              padding: const EdgeInsets.all(2),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= controller.trendingPosts.length) {
                      return null;
                    }
                    final post = controller.trendingPosts[index];
                    return _GridTile(post: post);
                  },
                  childCount: controller.trendingPosts.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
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
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: 15,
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
  }
}

class _GridTile extends StatelessWidget {
  final Post post;
  const _GridTile({required this.post});

  @override
  Widget build(BuildContext context) {
    final hasImage = post.mediaUrls.isNotEmpty;

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post.id),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image or text background
          if (hasImage)
            CachedNetworkImage(
              imageUrl: post.mediaUrls.first,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  Container(color: AppColors.inputFill),
              errorWidget: (_, __, ___) =>
                  Container(color: AppColors.inputFill),
            )
          else
            Container(
              color: _textBgColor(post),
              padding: const EdgeInsets.all(8),
              child: Center(
                child: Text(
                  post.content ?? '',
                  style: AppTextStyles.gridText,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Like count overlay (bottom-left)
          if (hasImage && post.likeCount > 0)
            Positioned(
              bottom: 4,
              left: 4,
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: AppColors.white, size: 12),
                  const SizedBox(width: 2),
                  Text(
                    _compact(post.likeCount),
                    style: AppTextStyles.gridOverlay.copyWith(
                      shadows: [
                        Shadow(blurRadius: 4, color: AppColors.black.withValues(alpha: 0.54)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Multi-image indicator
          if (post.mediaUrls.length > 1)
            const Positioned(
              top: 6,
              right: 6,
              child: Icon(Icons.collections, color: AppColors.white, size: 14),
            ),

          // University badge for between-scope posts
          if (post.scope == PostScope.between && post.universityName != null)
            Positioned(
              top: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.universityBlue.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  post.universityName!.length > 8
                      ? '${post.universityName!.substring(0, 8)}...'
                      : post.universityName!,
                  style: AppTextStyles.badge,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _textBgColor(Post post) {
    final colors = AppGradients.textPostBackgrounds;
    return colors[post.id.hashCode.abs() % colors.length];
  }

  String _compact(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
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
// SEARCH RESULTS — combined users + posts
// ═══════════════════════════════════════════════════════════════════════════

class _SearchResults extends StatelessWidget {
  final ExploreController controller;
  const _SearchResults({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isSearching.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final users = controller.userResults;
      final posts = controller.searchResults;

      if (users.isEmpty && posts.isEmpty) {
        return AppEmptyState(
          icon: Icons.search_off,
          title: '"${controller.searchQuery.value}" icin sonuc bulunamadi',
        );
      }

      return ListView(
        children: [
          // Users section
          if (users.isNotEmpty) ...[
            _SectionHeader(title: 'Kisiler', count: users.length),
            ...users.take(5).map((u) => _UserTile(user: u)),
            if (users.length > 5)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextButton(
                  onPressed: () => controller.switchTab(ExploreTab.users),
                  child: Text(
                    'Tum sonuclari gor (${users.length})',
                    style: AppTextStyles.buttonLabel.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
          ],

          // Posts section
          if (posts.isNotEmpty) ...[
            _SectionHeader(title: 'Icerikler', count: posts.length),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemCount: posts.length,
                itemBuilder: (context, i) => _GridTile(post: posts[i]),
              ),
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
      title: 'Kisi Ara',
      subtitle: 'Kullanici bulmak icin yukaridaki arama kutusunu kullan',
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
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.universities.isEmpty) {
        return AppEmptyState(
          icon: Icons.school_outlined,
          title: 'Universite bulunamadi',
          subtitle: 'Baglanti kontrol et',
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
          onTap: () {
            // TODO: navigate to university detail/feed
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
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
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (university.city != null) ...[
                            const Icon(Icons.location_on,
                                color: AppColors.textOnDarkMuted, size: 13),
                            const SizedBox(width: 3),
                            Text(
                              university.city!,
                              style: AppTextStyles.meta.copyWith(
                                color: AppColors.textOnDarkMuted,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          const Icon(Icons.language,
                              color: AppColors.textOnDarkMuted, size: 13),
                          const SizedBox(width: 3),
                          Text(
                            university.domain,
                            style: AppTextStyles.meta.copyWith(
                              color: AppColors.textOnDarkMuted,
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
          ),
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
          title: 'Etiket bulunamadi',
          subtitle: 'Henuz trend etiket yok',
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
          '${tag.postCount} gonderi',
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
// SHARED COMPONENTS
// ═══════════════════════════════════════════════════════════════════════════

class _UserTile extends StatelessWidget {
  final AppUser user;
  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () =>
          Get.toNamed(AppRoutes.userProfile, arguments: user.username),
      leading: AppAvatar(
        url: user.avatarUrl,
        displayName: user.displayName,
        radius: 24,
      ),
      title: Text(
        user.displayName,
        style: AppTextStyles.buttonLabel.copyWith(fontSize: 14),
      ),
      subtitle: Text(
        '@${user.username}',
        style: AppTextStyles.meta,
      ),
      trailing: user.universityName != null
          ? Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.universityBlueBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school,
                      size: 12, color: AppColors.universityAccent),
                  const SizedBox(width: 4),
                  Text(
                    user.universityName!,
                    style: AppTextStyles.universityLabel,
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Text(
            title,
            style: AppTextStyles.screenTitle.copyWith(fontSize: 16),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.meta.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
