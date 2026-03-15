import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/routes/app_routes.dart';

/// Redesigned featured blog hero widget.
/// 280px tall card with gradient overlay, animated shimmer "One Cikan" badge,
/// author avatar + name at top-left, read time at top-right,
/// category badge, title + subtitle with better typography.
class FeaturedBlog extends StatefulWidget {
  final String title;
  final String subtitle;
  final String image;
  final String tagName;
  final Color tagColor;
  final String author;
  final String text;
  final String time;
  final int comments;
  final int readMinutes;
  final String? blogId;

  const FeaturedBlog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.tagName,
    required this.tagColor,
    required this.author,
    required this.text,
    required this.time,
    required this.comments,
    this.readMinutes = 5,
    this.blogId,
  });

  @override
  State<FeaturedBlog> createState() => _FeaturedBlogState();
}

class _FeaturedBlogState extends State<FeaturedBlog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.blogView, arguments: {
        'blogId': widget.blogId ?? '',
        'title': widget.title,
        'image': widget.image,
        'tagColor': widget.tagColor,
        'tagName': widget.tagName,
        'text': widget.text,
        'time': widget.time,
        'author': widget.author,
        'comments': widget.comments,
      }),
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.md,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              if (widget.image.isNotEmpty)
                Image.network(
                  widget.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: widget.tagColor.withValues(alpha: 0.3),
                    child: const Icon(Icons.image_rounded,
                        color: AppColors.textOnDarkMuted, size: 48),
                  ),
                )
              else
                Container(color: widget.tagColor.withValues(alpha: 0.3)),

              // Gradient overlay — more dramatic
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.4, 1.0],
                    colors: [
                      AppColors.black.withValues(alpha: 0.3),
                      Colors.transparent,
                      AppColors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),

              // Top-left: Author avatar + name
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.glassWhite,
                        child: Text(
                          widget.author.isNotEmpty
                              ? widget.author[0].toUpperCase()
                              : '?',
                          style: AppTextStyles.smallLabel.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.author,
                        style: AppTextStyles.followButton.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Top-right: Read time
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        color: AppColors.textOnDarkMuted,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.readMinutes} dk okuma',
                        style: AppTextStyles.smallLabel.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom content
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Badges row
                    Row(
                      children: [
                        // Shimmer "One Cikan" badge
                        AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (context, child) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppRadius.full),
                                gradient: LinearGradient(
                                  begin: Alignment(
                                    -1.0 + 2.0 * _shimmerController.value,
                                    0.0,
                                  ),
                                  end: Alignment(
                                    1.0 + 2.0 * _shimmerController.value,
                                    0.0,
                                  ),
                                  colors: const [
                                    AppColors.primary,
                                    AppColors.primaryLight,
                                    AppColors.primary,
                                  ],
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    color: AppColors.white,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Öne Çıkan',
                                    style: AppTextStyles.smallLabel.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: widget.tagColor,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            widget.tagName,
                            style: AppTextStyles.smallLabel.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Title
                    Text(
                      widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    if (widget.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Legacy wrapper — keeps old featuredElement calls working.
Widget featuredElement(BuildContext context) {
  return const FeaturedBlog(
    title: 'Haftanın Öne Çıkan Hikayeleri',
    subtitle: 'Üniversite dünyasından en iyi içerikleri keşfet',
    image:
        'https://images.unsplash.com/photo-1504711434969-e33886168f5c?w=800',
    tagName: 'Tasarim',
    tagColor: AppColors.primaryDark,
    author: 'UniApp Editoryal',
    text: '',
    time: '',
    comments: 0,
    readMinutes: 5,
  );
}
