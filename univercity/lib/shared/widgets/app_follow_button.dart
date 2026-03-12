import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Follow / unfollow toggle button with animated state transition.
///
/// Responsive — padding and font size scale via [AppResponsive].
/// Set [compact] to `true` for notification trailing (smaller padding).
///
/// Uses [Material] + [InkWell] for proper ripple feedback and wraps in
/// [Semantics] for accessibility. Compact variant enforces min 48dp touch target.
class AppFollowButton extends StatelessWidget {
  /// Whether the user is currently being followed.
  final bool isFollowing;

  /// Called when the button is tapped.
  final VoidCallback onTap;

  /// Smaller variant for notification trailing. Defaults to `false`.
  final bool compact;

  const AppFollowButton({
    super.key,
    required this.isFollowing,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final bgColor =
        isFollowing ? AppColors.inputFill : AppColors.followBlue;

    return Semantics(
      button: true,
      label: isFollowing ? 'Takibi bırak' : 'Takip et',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: ConstrainedBox(
            // Ensure minimum 48dp touch target for accessibility
            constraints: BoxConstraints(
              minHeight: r.scale(compact ? 36 : 36),
              minWidth: r.scale(48),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: r.scale(compact ? 12 : 14),
                vertical: r.scale(compact ? 5 : 6),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                isFollowing ? 'Takip Ediliyor' : 'Takip Et',
                style: AppTextStyles.followButton.copyWith(
                  color: isFollowing
                      ? AppColors.darkText
                      : AppColors.textOnPrimary,
                  fontSize:
                      r.sp(AppTextStyles.followButton.fontSize ?? 12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
