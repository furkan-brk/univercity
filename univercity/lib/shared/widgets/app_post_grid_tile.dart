import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_university_badge.dart';

/// Instagram-style post grid tile for explore and profile grids.
///
/// Responsive — icon sizes, overlay padding, and text sizes scale via
/// [AppResponsive]. Works harmoniously with [AppUniversityBadge].
///
/// ```dart
/// AppPostGridTile(
///   id: post.id,
///   mediaUrls: post.mediaUrls,
///   content: post.content,
///   likeCount: post.likeCount,
///   universityName: post.universityName,
///   isBetweenScope: post.scope == PostScope.between,
/// )
/// ```
class AppPostGridTile extends StatelessWidget {
  /// Post ID used for navigation to post detail.
  final String id;

  /// List of media URLs. First URL is used as the tile image.
  final List<String> mediaUrls;

  /// Text content for text-only posts (when [mediaUrls] is empty).
  final String? content;

  /// Number of likes shown as overlay.
  final int likeCount;

  /// University name shown as badge on between-scope posts.
  final String? universityName;

  /// Whether this is a between-scope post (shows university badge).
  final bool isBetweenScope;

  /// Called when the tile is tapped. Defaults to navigating to post detail.
  final VoidCallback? onTap;

  const AppPostGridTile({
    super.key,
    required this.id,
    this.mediaUrls = const [],
    this.content,
    this.likeCount = 0,
    this.universityName,
    this.isBetweenScope = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final hasImage = mediaUrls.isNotEmpty;

    return GestureDetector(
      onTap: onTap ??
          () => Get.toNamed(AppRoutes.postDetail, arguments: id),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image or text background
          if (hasImage)
            CachedNetworkImage(
              imageUrl: mediaUrls.first,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  Container(color: AppColors.inputFill),
              errorWidget: (_, __, ___) =>
                  Container(color: AppColors.inputFill),
            )
          else
            Container(
              color: _textBgColor(),
              padding: EdgeInsets.all(r.scale(AppSpacing.sm)),
              child: Center(
                child: Text(
                  content ?? '',
                  style: AppTextStyles.gridText.copyWith(
                    fontSize: r.sp(AppTextStyles.gridText.fontSize ?? 12),
                  ),
                  maxLines: r.isCompact ? 3 : 4,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Like count overlay (bottom-left)
          if (hasImage && likeCount > 0)
            Positioned(
              bottom: r.scale(4),
              left: r.scale(4),
              child: Row(
                children: [
                  Icon(Icons.favorite,
                      color: AppColors.white, size: r.scale(12)),
                  SizedBox(width: r.scale(2)),
                  Text(
                    _compact(likeCount),
                    style: AppTextStyles.gridOverlay.copyWith(
                      fontSize: r.sp(AppTextStyles.gridOverlay.fontSize ?? 11),
                      shadows: [
                        Shadow(
                            blurRadius: 4,
                            color:
                                AppColors.black.withValues(alpha: 0.54)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Multi-image indicator
          if (mediaUrls.length > 1)
            Positioned(
              top: r.scale(6),
              right: r.scale(6),
              child: Icon(Icons.collections,
                  color: AppColors.white, size: r.scale(14)),
            ),

          // University badge for between-scope posts
          if (isBetweenScope && universityName != null)
            Positioned(
              top: r.scale(4),
              left: r.scale(4),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: r.scale(90)),
                child: AppUniversityBadge(
                  name: universityName!,
                  size: AppUniversityBadgeSize.compact,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _textBgColor() {
    final colors = AppGradients.textPostBackgrounds;
    return colors[id.hashCode.abs() % colors.length];
  }

  String _compact(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}
