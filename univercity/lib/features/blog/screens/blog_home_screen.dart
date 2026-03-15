import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_back_button.dart';
import 'package:unipp/shared/widgets/app_loading_indicator.dart';
import 'package:unipp/shared/widgets/app_error_widget.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';
import 'package:unipp/features/blog/controllers/blog_controller.dart';
import 'package:unipp/features/blog/models/blog.dart';
import 'package:unipp/features/blog/models/blog_model.dart';
import 'package:unipp/features/blog/widgets/blog_element.dart';
import 'package:unipp/features/blog/widgets/ctag.dart';
import 'package:unipp/features/blog/widgets/featured_blog.dart';

class BlogHome extends GetView<BlogController> {
  const BlogHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        leading: const AppBackButton(),
        title: Text(
          'Blog',
          style: AppTextStyles.screenTitle,
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.search_rounded,
              color: AppColors.darkText,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.bookmark_border_rounded,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
      body: Obx(() {
        // Initial loading state -- show shimmer
        if (controller.isLoading.value && controller.blogs.isEmpty) {
          return _buildShimmer();
        }

        // Error state with no data loaded yet
        if (controller.errorMessage.value != null &&
            controller.blogs.isEmpty) {
          return AppErrorWidget(
            message: controller.errorMessage.value!,
            onRetry: () => controller.loadBlogs(refresh: true),
          );
        }

        // Empty state
        if (!controller.isLoading.value && controller.blogs.isEmpty) {
          return AppEmptyState(
            icon: Icons.article_outlined,
            title: 'Henuz blog yazisi yok',
            subtitle: 'Ilk yaziyi sen paylas!',
            onRefresh: () => controller.loadBlogs(refresh: true),
          );
        }

        // Content loaded
        return RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              controller.loadBlogs(refresh: true),
              controller.loadFeaturedBlogs(),
            ]);
          },
          color: AppColors.primary,
          child: _buildContent(context),
        );
      }),
    );
  }

  Widget _buildContent(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200) {
          controller.loadMore();
        }
        return false;
      },
      child: Obx(() {
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 16),

            // -- Kategoriler: horizontal scroll chips --
            _buildSectionHeader('Kategoriler', showSeeAll: false),
            const SizedBox(height: 8),
            _buildCategoryChips(),

            const SizedBox(height: 20),

            // -- Featured --
            if (controller.featuredBlogs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildFeaturedBlog(controller.featuredBlogs.first),
              )
            else if (controller.blogs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildFeaturedBlog(controller.blogs.first),
              ),

            const SizedBox(height: 24),

            // -- Populer: horizontal scroll of vertical cards --
            if (controller.featuredBlogs.length > 1) ...[
              _buildSectionHeader('Populer'),
              const SizedBox(height: 12),
              Builder(builder: (context) {
                final r = AppResponsive.of(context);
                final items = controller.featuredBlogs.length > 1
                    ? controller.featuredBlogs.skip(1).take(4).toList()
                    : controller.blogs.take(4).toList();
                return SizedBox(
                  height: r.scale(230),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final b = items[index];
                      final tagColor = BlogController.categoryColor(b.category);
                      return BlogCardVertical(
                        blogId: b.id,
                        title: b.title,
                        image: b.coverImageUrl ?? '',
                        tagColor: tagColor,
                        tagName: b.category,
                        text: b.content,
                        time: BlogController.formatTimeAgo(b.createdAt),
                        author: b.authorDisplayName,
                        comments: b.commentCount,
                      );
                    },
                  ),
                );
              }),
              const SizedBox(height: 24),
            ],

            // -- En Yeni: vertical list --
            _buildSectionHeader('En Yeni'),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: controller.blogs
                    .map((b) {
                      final tagColor =
                          BlogController.categoryColor(b.category);
                      return BlogElement(
                        blogId: b.id,
                        title: b.title,
                        comments: b.commentCount,
                        author: b.authorDisplayName,
                        time: BlogController.formatTimeAgo(b.createdAt),
                        text: b.content,
                        image: b.coverImageUrl ?? '',
                        tagName: b.category,
                        tagColor: tagColor,
                      );
                    })
                    .toList(),
              ),
            ),

            // Loading more indicator
            if (controller.isLoadingMore.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: AppLoadingIndicator(size: 24, strokeWidth: 2),
              ),

            const SizedBox(height: 24),

            // -- Kesfet: tag grid --
            _buildSectionHeader('Kesfet', showSeeAll: false),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LayoutBuilder(builder: (context, _) {
                final r = AppResponsive.of(context);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: r.gridColumns(minExtent: 110),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.4,
                  ),
                  itemCount: discoverTags.length,
                  itemBuilder: (context, index) {
                    final tag = discoverTags[index];
                    return CTag(
                      tag: tag.name,
                      color: tag.color,
                      icon: tag.icon,
                      onTap: () => controller.filterByCategory(tag.name),
                    );
                  },
                );
              }),
            ),

            const SizedBox(height: 40),
          ],
        );
      }),
    );
  }

  Widget _buildFeaturedBlog(Blog blog) {
    final tagColor = BlogController.categoryColor(blog.category);
    return FeaturedBlog(
      blogId: blog.id,
      title: blog.title,
      subtitle: blog.summary ?? '',
      image: blog.coverImageUrl ?? '',
      tagName: blog.category,
      tagColor: tagColor,
      author: blog.authorDisplayName,
      text: blog.content,
      time: BlogController.formatTimeAgo(blog.createdAt),
      comments: blog.commentCount,
      readMinutes: blog.readTimeMinutes,
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: Obx(() {
        final selected = controller.selectedCategory.value;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: blogCategories.length,
          itemBuilder: (context, index) {
            final cat = blogCategories[index];
            // 'Tumu' maps to empty string in controller
            final isSelected = (cat.name == 'Tumu' && selected.isEmpty) ||
                cat.name == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => controller.filterByCategory(cat.name),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? cat.color : AppColors.cardBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: isSelected ? cat.color : AppColors.iconLight,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: cat.color.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cat.icon,
                        size: 16,
                        color: isSelected
                            ? AppColors.white
                            : AppColors.iconDefault,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat.name,
                        style: AppTextStyles.chipLabel.copyWith(
                          color: isSelected
                              ? AppColors.white
                              : AppColors.iconDefault,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title, {bool showSeeAll = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.screenTitle,
          ),
          if (showSeeAll)
            GestureDetector(
              onTap: () {},
              child: Text(
                'Tumunu Gor',
                style: AppTextStyles.chipLabel.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // -- Shimmer loading state --
  Widget _buildShimmer() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Category shimmer
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (_, __) => const Padding(
              padding: EdgeInsets.only(right: 8),
              child: SkeletonBox(width: 100, height: 44, radius: AppRadius.lg),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Featured shimmer
        const SkeletonBox(height: 280, radius: AppRadius.md),
        const SizedBox(height: 24),
        // Section header shimmer
        const SkeletonBox(width: 120, height: 24, radius: AppRadius.xs),
        const SizedBox(height: 12),
        // Horizontal cards shimmer
        SizedBox(
          height: 230,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (_, __) => const Padding(
              padding: EdgeInsets.only(right: 12),
              child:
                  SkeletonBox(width: 180, height: 230, radius: AppRadius.md),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 100, height: 24, radius: AppRadius.xs),
        const SizedBox(height: 12),
        // List items shimmer
        for (int i = 0; i < 3; i++) ...[
          const SkeletonBox(height: 144, radius: AppRadius.md),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
