import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/blog/models/blog_model.dart';
import 'package:unipp/features/blog/widgets/blog_element.dart';
/// Redesigned Blog View screen with parallax hero image,
/// sticky AppBar fade-in, author section, rich body,
/// tag chips, related posts, and floating action bar.
class BlogViewScreen extends StatefulWidget {
  const BlogViewScreen({super.key});

  @override
  State<BlogViewScreen> createState() => _BlogViewScreenState();
}

class _BlogViewScreenState extends State<BlogViewScreen> {
  final ScrollController _scrollController = ScrollController();
  double _appBarOpacity = 0.0;
  bool _isLiked = false;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    const fadeStart = 200.0;
    const fadeEnd = 300.0;
    final offset = _scrollController.offset;
    double opacity = 0.0;
    if (offset > fadeStart) {
      opacity = ((offset - fadeStart) / (fadeEnd - fadeStart)).clamp(0.0, 1.0);
    }
    if (opacity != _appBarOpacity) {
      setState(() => _appBarOpacity = opacity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final title = args['title'] as String? ?? '';
    final image = args['image'] as String? ?? '';
    final tagName = args['tagName'] as String? ?? '';
    final tagColor = args['tagColor'] as Color? ?? AppColors.primary;
    final author = args['author'] as String? ?? '';
    final time = args['time'] as String? ?? '';
    final text = args['text'] as String? ?? '';
    final comments = args['comments'] as int? ?? 0;

    // Estimate read time from text length
    final wordCount = text.split(RegExp(r'\s+')).length;
    final readMinutes = (wordCount / 200).ceil().clamp(1, 30);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          child: AppBar(
            backgroundColor:
                AppColors.white.withValues(alpha: _appBarOpacity),
            elevation: _appBarOpacity > 0.5 ? 0.5 : 0,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              tooltip: 'Geri',
              onPressed: Get.back,
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _appBarOpacity < 0.5
                      ? AppColors.black.withValues(alpha: 0.3)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.back,
                  color: _appBarOpacity > 0.5
                      ? AppColors.secondary
                      : AppColors.white,
                  size: 20,
                ),
              ),
            ),
            title: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _appBarOpacity,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.h5.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Paylaş',
                onPressed: () {},
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _appBarOpacity < 0.5
                        ? AppColors.black.withValues(alpha: 0.3)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.share_outlined,
                    color: _appBarOpacity > 0.5
                        ? AppColors.secondary
                        : AppColors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          // Main scroll content
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Hero image with parallax
              SliverToBoxAdapter(
                child: Builder(builder: (context) {
                  final r = AppResponsive.of(context);
                  return SizedBox(
                  height: r.scale(300),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Parallax image
                      AnimatedBuilder(
                        animation: _scrollController,
                        builder: (context, child) {
                          double parallax = 0;
                          if (_scrollController.hasClients) {
                            parallax = _scrollController.offset * 0.4;
                          }
                          return Transform.translate(
                            offset: Offset(0, parallax),
                            child: child,
                          );
                        },
                        child: image.isNotEmpty
                            ? Image.network(
                                image,
                                fit: BoxFit.cover,
                                height: 400,
                                errorBuilder: (_, __, ___) => Container(
                                  color: tagColor.withValues(alpha: 0.2),
                                  child: const Icon(Icons.broken_image,
                                      color: AppColors.iconDefault, size: 48),
                                ),
                              )
                            : Container(
                                color: tagColor.withValues(alpha: 0.2),
                              ),
                      ),
                      // Gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.5, 1.0],
                            colors: [
                              AppColors.black.withValues(alpha: 0.2),
                              Colors.transparent,
                              AppColors.black.withValues(alpha: 0.8),
                            ],
                          ),
                        ),
                      ),
                      // Bottom overlay content
                      Positioned(
                        bottom: 20,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Tag + read time
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tagColor,
                                    borderRadius: BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Text(
                                    tagName,
                                    style: AppTextStyles.smallLabel.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.schedule_rounded,
                                        color: AppColors.textOnDarkMuted,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$readMinutes dk okuma',
                                        style: AppTextStyles.smallLabel.copyWith(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Title
                            Text(
                              title,
                              style: AppTextStyles.h2.copyWith(
                                color: AppColors.white,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  );
                }),
              ),

              // Article body
              SliverToBoxAdapter(
                child: Builder(builder: (context) {
                  final r = AppResponsive.of(context);
                  return Padding(
                  padding: EdgeInsets.all(r.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author info section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.sectionBg,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: r.scale(22),
                              backgroundColor:
                                  tagColor.withValues(alpha: 0.15),
                              child: Text(
                                author.isNotEmpty
                                    ? author[0].toUpperCase()
                                    : '?',
                                style: AppTextStyles.h4.copyWith(color: tagColor, fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    author,
                                    style: AppTextStyles.username.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 12,
                                        color: AppColors.textTertiary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        time,
                                        style: AppTextStyles.meta,
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 12,
                                        color: AppColors.textTertiary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$comments yorum',
                                        style: AppTextStyles.meta,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Follow button
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: tagColor,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                'Takip Et',
                                style: AppTextStyles.followButton.copyWith(color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Body text with proper paragraph spacing
                      ...text.split('\n\n').map((paragraph) {
                        if (paragraph.trim().isEmpty) {
                          return const SizedBox(height: 8);
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            paragraph.trim(),
                            style: AppTextStyles.bodyLg.copyWith(
                              height: 1.8,
                              color: AppColors.darkText,
                              letterSpacing: 0.2,
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 24),

                      // Tag chips at bottom
                      Text(
                        'Etiketler',
                        style: AppTextStyles.h4.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildTagChip(tagName, tagColor),
                          _buildTagChip('Universite', AppColors.followBlue),
                          _buildTagChip('Ogrenci', AppColors.verified),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Divider
                      Container(
                        height: 1,
                        color: AppColors.divider,
                      ),

                      const SizedBox(height: 24),

                      // Related posts
                      Text(
                        'Ilgili Yazilar',
                        style: AppTextStyles.screenTitle,
                      ),
                      const SizedBox(height: 12),
                      // Show up to 3 related posts (excluding current)
                      ...allData
                          .where((b) => b.title != title)
                          .take(3)
                          .map((b) => BlogElement(
                                title: b.title,
                                comments: b.comments,
                                author: b.author,
                                time: b.time,
                                text: b.text,
                                image: b.image,
                                tagName: b.tName,
                                tagColor: b.tColor,
                              )),

                      // Bottom padding for floating action bar
                      const SizedBox(height: 80),
                    ],
                  ),
                );
                }),
              ),
            ],
          ),

          // Floating action bar at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.cardBg,
                boxShadow: AppShadows.md,
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Like button
                    _ActionButton(
                      icon: _isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label: 'Begen',
                      color: _isLiked
                          ? AppColors.primary
                          : AppColors.iconDefault,
                      onTap: () => setState(() => _isLiked = !_isLiked),
                    ),
                    const SizedBox(width: 8),
                    // Comment button
                    _ActionButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: '$comments',
                      color: AppColors.iconDefault,
                      onTap: () {},
                    ),
                    const Spacer(),
                    // Bookmark button
                    _ActionButton(
                      icon: _isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label: 'Kaydet',
                      color: _isBookmarked
                          ? AppColors.trendingOrange
                          : AppColors.iconDefault,
                      onTap: () =>
                          setState(() => _isBookmarked = !_isBookmarked),
                    ),
                    const SizedBox(width: 8),
                    // Share button
                    _ActionButton(
                      icon: Icons.share_outlined,
                      label: 'Paylas',
                      color: AppColors.iconDefault,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.chipLabel.copyWith(color: color),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.followButton.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Legacy wrapper — keeps old BlogView constructor working
/// during migration. Prefer using BlogViewScreen + GetX routing.
class BlogView extends StatelessWidget {
  final String title;
  final String tName;
  final Color tColor;
  final String tdata;
  final int comments;
  final String img;
  final String author;
  final String time;

  const BlogView({
    super.key,
    required this.title,
    required this.tColor,
    required this.tName,
    required this.tdata,
    required this.comments,
    required this.img,
    required this.author,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return const BlogViewScreen();
  }
}
