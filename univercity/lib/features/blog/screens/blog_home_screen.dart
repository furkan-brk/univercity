import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_back_button.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';
import 'package:unipp/features/blog/models/blog_model.dart';
import 'package:unipp/features/blog/widgets/blog_element.dart';
import 'package:unipp/features/blog/widgets/ctag.dart';
import 'package:unipp/features/blog/widgets/featured_blog.dart';

class BlogHome extends StatefulWidget {
  const BlogHome({super.key});

  @override
  State<BlogHome> createState() => _BlogHomeState();
}

class _BlogHomeState extends State<BlogHome> {
  int _selectedCategory = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate loading
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  Future<void> _onRefresh() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _isLoading = false);
  }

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
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppColors.primary,
        child: _isLoading ? _buildShimmer() : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 16),

        // -- Kategoriler: horizontal scroll chips --
        _buildSectionHeader('Kategoriler', showSeeAll: false),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: blogCategories.length,
            itemBuilder: (context, index) {
              final cat = blogCategories[index];
              final isSelected = _selectedCategory == index;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCategory = index),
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
                        color: isSelected
                            ? cat.color
                            : AppColors.iconLight,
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
          ),
        ),

        const SizedBox(height: 20),

        // -- Featured --
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FeaturedBlog(
            title: allData.first.title,
            subtitle: allData.first.subtitle,
            image: allData.first.image,
            tagName: allData.first.tName,
            tagColor: allData.first.tColor,
            author: allData.first.author,
            text: allData.first.text,
            time: allData.first.time,
            comments: allData.first.comments,
            readMinutes: allData.first.readMinutes,
          ),
        ),

        const SizedBox(height: 24),

        // -- Populer: horizontal scroll of vertical cards --
        _buildSectionHeader('Populer'),
        const SizedBox(height: 12),
        Builder(builder: (context) {
          final r = AppResponsive.of(context);
          return SizedBox(
          height: r.scale(230),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: allData.length > 4 ? 4 : allData.length,
            itemBuilder: (context, index) {
              final b = allData[index];
              return BlogCardVertical(
                title: b.title,
                image: b.image,
                tagColor: b.tColor,
                tagName: b.tName,
                text: b.text,
                time: b.time,
                author: b.author,
                comments: b.comments,
              );
            },
          ),
          );
        }),

        const SizedBox(height: 24),

        // -- En Yeni: vertical list --
        _buildSectionHeader('En Yeni'),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: allData
                .map((b) => BlogElement(
                      title: b.title,
                      comments: b.comments,
                      author: b.author,
                      time: b.time,
                      text: b.text,
                      image: b.image,
                      tagName: b.tName,
                      tagColor: b.tColor,
                    ))
                .toList(),
          ),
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
              );
            },
          );
          }),
        ),

        const SizedBox(height: 40),
      ],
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
              child: SkeletonBox(width: 180, height: 230, radius: AppRadius.md),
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
