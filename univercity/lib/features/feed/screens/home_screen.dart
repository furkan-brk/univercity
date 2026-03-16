import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/feed/controllers/feed_controller.dart';
import 'package:unipp/features/feed/widgets/post_card.dart';
import 'package:unipp/features/feed/widgets/story_widget.dart';
import 'package:unipp/features/story/controllers/story_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/hamburger_menu.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

class Home extends StatelessWidget {
  final FeedSection section;
  const Home({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return section == FeedSection.inUniversity
        ? const _InUniversityFeed()
        : const _BetweenFeed();
  }
}

// ---------------------------------------------------------------------------
// IN UNIVERSITY
// ---------------------------------------------------------------------------
class _InUniversityFeed extends StatelessWidget {
  const _InUniversityFeed();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeedController>();
    return Obx(() {
      if (controller.inUniLoading.value && controller.inUniFeed.isEmpty) {
        return ListView.builder(
          itemCount: 3,
          itemBuilder: (_, __) => const PostCardSkeleton(),
        );
      }
      if (controller.errorMessage.value != null &&
          controller.inUniFeed.isEmpty) {
        return AppEmptyState(
          icon: Icons.error_outline,
          title: controller.errorMessage.value!,
          onRefresh: () => controller.loadInUniFeed(refresh: true),
          refreshLabel: 'Tekrar Dene',
        );
      }
      if (controller.inUniFeed.isEmpty) {
        return _EmptyFeed(
            onRefresh: () => controller.loadInUniFeed(refresh: true));
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.loadInUniFeed(refresh: true),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _StoriesRow()),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= controller.inUniFeed.length) {
                    controller.loadInUniFeed();
                    return const PostCardSkeleton();
                  }
                  final post = controller.inUniFeed[index];
                  return PostCard(
                    post: post,
                    onLike: () => controller.toggleLike(post),
                  );
                },
                childCount: controller.inUniFeed.length +
                    (controller.inUniHasMore.value ? 1 : 0),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// BETWEEN UNIVERSITY
// ---------------------------------------------------------------------------
// BUG #3 FIX: StatefulWidget so initial load runs once in initState
class _BetweenFeed extends StatefulWidget {
  const _BetweenFeed();

  @override
  State<_BetweenFeed> createState() => _BetweenFeedState();
}

class _BetweenFeedState extends State<_BetweenFeed> {
  @override
  void initState() {
    super.initState();
    final controller = Get.find<FeedController>();
    if (controller.betweenFeed.isEmpty && !controller.betweenLoading.value) {
      controller.loadBetweenFeed(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeedController>();
    return Obx(() {
      if (controller.betweenLoading.value && controller.betweenFeed.isEmpty) {
        return ListView.builder(
          itemCount: 3,
          itemBuilder: (_, __) => const PostCardSkeleton(),
        );
      }
      if (controller.errorMessage.value != null &&
          controller.betweenFeed.isEmpty) {
        return AppEmptyState(
          icon: Icons.error_outline,
          title: controller.errorMessage.value!,
          onRefresh: () => controller.loadBetweenFeed(refresh: true),
          refreshLabel: 'Tekrar Dene',
        );
      }
      if (controller.betweenFeed.isEmpty) {
        return _EmptyFeed(
            onRefresh: () => controller.loadBetweenFeed(refresh: true));
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.loadBetweenFeed(refresh: true),
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _FeaturedBanner()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                child: Text('GÜNDEM', style: AppTextStyles.overline),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= controller.betweenFeed.length) {
                    controller.loadBetweenFeed();
                    return const PostCardSkeleton();
                  }
                  final post = controller.betweenFeed[index];
                  return PostCard(
                    post: post,
                    showUniversity: true,
                    onLike: () => controller.toggleLike(post),
                  );
                },
                childCount: controller.betweenFeed.length +
                    (controller.betweenHasMore.value ? 1 : 0),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------

class _EmptyFeed extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EmptyFeed({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.article_outlined,
      title: 'Henüz gönderi yok',
      onRefresh: onRefresh,
    );
  }
}

class _StoriesRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final storyController = Get.find<StoryController>();
    final r = AppResponsive.of(context);
    return Obx(() {
      final authorEntries = storyController.storiesByAuthor.entries.toList();
      if (authorEntries.isEmpty) {
        return SizedBox(
          height: r.storyRowHeight,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            children: const [_AddStoryItem()],
          ),
        );
      }
      return SizedBox(
        height: r.storyRowHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          itemCount: authorEntries.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, i) {
            if (i == 0) return const _AddStoryItem();
            final entry = authorEntries[i - 1];
            // BUG #6 FIX: Guard against empty story group
            if (entry.value.isEmpty) return const SizedBox.shrink();
            final firstStory = entry.value.first;
            final allViewed = entry.value.every((s) => s.isViewed);
            return StoryWid(
              authorId: entry.key,
              username: firstStory.authorUsername,
              avatarUrl: firstStory.authorAvatarUrl,
              isViewed: allViewed,
              authorIndex: i - 1,
            );
          },
        ),
      );
    });
  }
}

class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner();

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return Container(
      margin: EdgeInsets.all(r.scale(12)),
      height: r.bannerHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        gradient: LinearGradient(
          colors: [AppColors.accent, AppColors.accent.withValues(alpha: 0.65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppShadows.colored(AppColors.accent),
      ),
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.warning, size: 16),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'ÖNE ÇIKAN',
                  style: AppTextStyles.overline.copyWith(
                    color: AppColors.textOnDarkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Üniversiteler arası etkinlikler',
              style: AppTextStyles.h4.copyWith(color: AppColors.textOnDark),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tüm üniversitelerden gündem',
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textOnDarkMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Add Story button (first item in stories row) ──────────────────────────────
class _AddStoryItem extends StatelessWidget {
  const _AddStoryItem();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.createStory),
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.avatar),
                    color: AppColors.inputFill,
                    border: Border.all(
                        color: AppColors.borderLight, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.textTertiary,
                    size: 28,
                  ),
                ),
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Ekle',
              style: AppTextStyles.storyLabel,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
