import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/routes/app_routes.dart';

/// Redesigned blog list item card.
/// Full-width card with 120px image on left, tag chip, title (max 2 lines),
/// author row, meta row. Subtle shadow, borderRadius 16, tap scale animation.
class BlogElement extends StatefulWidget {
  final String title;
  final String image;
  final Color tagColor;
  final String tagName;
  final String text;
  final String time;
  final String author;
  final int comments;
  final String? blogId;

  const BlogElement({
    super.key,
    required this.title,
    required this.image,
    required this.tagColor,
    required this.tagName,
    required this.text,
    required this.time,
    required this.author,
    required this.comments,
    this.blogId,
  });

  @override
  State<BlogElement> createState() => _BlogElementState();
}

class _BlogElementState extends State<BlogElement>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _scaleController.forward();
  void _onTapUp(TapUpDetails _) => _scaleController.reverse();
  void _onTapCancel() => _scaleController.reverse();

  void _navigateToBlog() {
    Get.toNamed(AppRoutes.blogView, arguments: {
      'blogId': widget.blogId ?? '',
      'title': widget.title,
      'image': widget.image,
      'tagColor': widget.tagColor,
      'tagName': widget.tagName,
      'text': widget.text,
      'time': widget.time,
      'author': widget.author,
      'comments': widget.comments,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: _navigateToBlog,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: widget.image.isNotEmpty
                    ? Image.network(
                        widget.image,
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: SizedBox(
                  height: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tag chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: widget.tagColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          widget.tagName,
                          style: AppTextStyles.smallLabel.copyWith(
                            color: widget.tagColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Title
                      Text(
                        widget.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h6.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const Spacer(),
                      // Author row
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor:
                                widget.tagColor.withValues(alpha: 0.2),
                            child: Text(
                              widget.author.isNotEmpty
                                  ? widget.author[0].toUpperCase()
                                  : '?',
                              style: AppTextStyles.smallLabel.copyWith(
                                color: widget.tagColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.meta.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.iconDefault,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Meta row
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: AppColors.subtitleText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.time,
                            style: AppTextStyles.timestamp,
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 13,
                            color: AppColors.subtitleText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.comments}',
                            style: AppTextStyles.timestamp,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        color: widget.tagColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(
        Icons.image_rounded,
        color: widget.tagColor.withValues(alpha: 0.4),
        size: 32,
      ),
    );
  }
}

/// Vertical blog card for the "Populer" horizontal scroll section.
/// 180px wide, vertical layout with image on top.
class BlogCardVertical extends StatelessWidget {
  final String title;
  final String image;
  final Color tagColor;
  final String tagName;
  final String text;
  final String time;
  final String author;
  final int comments;
  final String? blogId;

  const BlogCardVertical({
    super.key,
    required this.title,
    required this.image,
    required this.tagColor,
    required this.tagName,
    required this.text,
    required this.time,
    required this.author,
    required this.comments,
    this.blogId,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.blogView, arguments: {
        'blogId': blogId ?? '',
        'title': title,
        'image': image,
        'tagColor': tagColor,
        'tagName': tagName,
        'text': text,
        'time': time,
        'author': author,
        'comments': comments,
      }),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.md),
              ),
              child: image.isNotEmpty
                  ? Image.network(
                      image,
                      height: 110,
                      width: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 110,
                        width: 180,
                        color: tagColor.withValues(alpha: 0.1),
                        child: Icon(Icons.image_rounded,
                            color: tagColor.withValues(alpha: 0.4)),
                      ),
                    )
                  : Container(
                      height: 110,
                      width: 180,
                      color: tagColor.withValues(alpha: 0.1),
                    ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tagColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      tagName,
                      style: AppTextStyles.smallLabel.copyWith(
                        color: tagColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Title
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h6.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Author + time
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 8,
                        backgroundColor: tagColor.withValues(alpha: 0.2),
                        child: Text(
                          author.isNotEmpty ? author[0].toUpperCase() : '?',
                          style: AppTextStyles.smallLabel.copyWith(
                            color: tagColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.timestamp.copyWith(
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
