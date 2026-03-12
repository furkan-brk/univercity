import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Follow / unfollow toggle button with animated state transition.
///
/// Replaces `_FollowBackButton` (activity notifications) and the follow
/// button inside `_SuggestionTile`. Uses [AnimatedContainer] with 200ms
/// duration for smooth color transitions.
///
/// Set [compact] to `true` for notification trailing (smaller padding).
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: compact ? 5 : 6,
        ),
        decoration: BoxDecoration(
          color: isFollowing ? AppColors.inputFill : AppColors.followBlue,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          isFollowing ? 'Takip Ediliyor' : 'Takip Et',
          style: AppTextStyles.followButton.copyWith(
            color: isFollowing ? AppColors.darkText : AppColors.textOnPrimary,
          ),
        ),
      ),
    );
  }
}
