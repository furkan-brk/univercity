import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Size variants for [AppUniversityBadge].
///
/// - [compact] — small pill on grid tiles / post overlays (white text on accent bg).
/// - [normal] — list tile trailing with school icon (icon+text on light bg).
/// - [large] — profile header badge, slightly bigger text.
enum AppUniversityBadgeSize { compact, normal, large }

/// Unified university badge shown on post cards, grid tiles, and user lists.
///
/// Responsive — padding, icon sizes, and font sizes scale via [AppResponsive].
class AppUniversityBadge extends StatelessWidget {
  /// University display name.
  final String name;

  /// Visual variant — controls size, colors, and whether the school icon shows.
  final AppUniversityBadgeSize size;

  const AppUniversityBadge({
    super.key,
    required this.name,
    this.size = AppUniversityBadgeSize.normal,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: r.scale(_horizontalPadding),
        vertical: r.scale(_verticalPadding),
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showIcon) ...[
            Icon(
              Icons.school,
              size: r.scale(_iconSize),
              color: _foregroundColor,
            ),
            SizedBox(width: r.scale(_iconGap)),
          ],
          Flexible(
            child: Text(
              name,
              style: _textStyle.copyWith(
                fontSize: r.sp(_textStyle.fontSize ?? 11),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ── Size-dependent properties ───────────────────────────────────────────

  bool get _showIcon => size != AppUniversityBadgeSize.compact;

  Color get _backgroundColor {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return AppColors.universityBadgeBg.withValues(alpha: 0.85);
      case AppUniversityBadgeSize.normal:
      case AppUniversityBadgeSize.large:
        return AppColors.universityBadgeLight;
    }
  }

  Color get _foregroundColor {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return AppColors.textOnPrimary;
      case AppUniversityBadgeSize.normal:
      case AppUniversityBadgeSize.large:
        return AppColors.universityText;
    }
  }

  TextStyle get _textStyle {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return AppTextStyles.badge;
      case AppUniversityBadgeSize.normal:
        return AppTextStyles.universityLabel;
      case AppUniversityBadgeSize.large:
        return AppTextStyles.universityLabel.copyWith(fontSize: 13);
    }
  }

  double get _horizontalPadding {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return 6;
      case AppUniversityBadgeSize.normal:
        return 8;
      case AppUniversityBadgeSize.large:
        return 10;
    }
  }

  double get _verticalPadding {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return 2;
      case AppUniversityBadgeSize.normal:
        return 4;
      case AppUniversityBadgeSize.large:
        return 5;
    }
  }

  double get _borderRadius {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return AppRadius.xs;
      case AppUniversityBadgeSize.normal:
      case AppUniversityBadgeSize.large:
        return AppRadius.sm;
    }
  }

  double get _iconSize {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return 10;
      case AppUniversityBadgeSize.normal:
        return 12;
      case AppUniversityBadgeSize.large:
        return 14;
    }
  }

  double get _iconGap {
    switch (size) {
      case AppUniversityBadgeSize.compact:
        return 3;
      case AppUniversityBadgeSize.normal:
      case AppUniversityBadgeSize.large:
        return 4;
    }
  }
}
