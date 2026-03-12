import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_follow_button.dart';
import 'package:unipp/shared/widgets/app_university_badge.dart';

/// Unified user list tile used across activity suggestions, explore user results,
/// profile follower/following lists, and anywhere a user row is displayed.
///
/// Combines [AppAvatar], [AppUniversityBadge], and [AppFollowButton] into a
/// single reusable widget with consistent styling.
///
/// ```dart
/// AppUserTile(
///   displayName: 'Ahmet Yılmaz',
///   username: 'ahmet_yilmaz',
///   universityName: 'İstanbul Üniversitesi',
///   avatarUrl: 'https://...',
///   onTap: () => Get.toNamed(AppRoutes.userProfile, arguments: 'ahmet_yilmaz'),
///   trailing: AppFollowButton(isFollowing: false, onTap: () {}),
/// )
/// ```
class AppUserTile extends StatelessWidget {
  /// User's display name shown as primary text.
  final String displayName;

  /// Username used for navigation (navigates to profile on tap by default).
  final String? username;

  /// Optional university name displayed as a badge below the display name.
  final String? universityName;

  /// Optional avatar URL for the user's profile image.
  final String? avatarUrl;

  /// Optional subtitle text displayed below display name (instead of university badge).
  final String? subtitle;

  /// Avatar radius. Defaults to 24.
  final double avatarRadius;

  /// Custom trailing widget (e.g. [AppFollowButton], time text, etc.).
  final Widget? trailing;

  /// Called when the tile is tapped. Defaults to navigating to user profile.
  final VoidCallback? onTap;

  /// Whether to show the university badge. Defaults to true if [universityName] is set.
  final bool showUniversityBadge;

  const AppUserTile({
    super.key,
    required this.displayName,
    this.username,
    this.universityName,
    this.avatarUrl,
    this.subtitle,
    this.avatarRadius = 24,
    this.trailing,
    this.onTap,
    this.showUniversityBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap ??
          (username != null
              ? () =>
                  Get.toNamed(AppRoutes.userProfile, arguments: username)
              : null),
      leading: AppAvatar(
        url: avatarUrl,
        displayName: displayName,
        radius: avatarRadius,
      ),
      title: Text(
        displayName,
        style: AppTextStyles.username,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: _buildSubtitle(),
      trailing: trailing,
    );
  }

  Widget? _buildSubtitle() {
    // Custom subtitle takes priority
    if (subtitle != null) {
      return Text(
        subtitle!,
        style: AppTextStyles.meta,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    // University badge
    if (showUniversityBadge && universityName != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.school, size: 12, color: AppColors.universityBlue),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              universityName!,
              style: AppTextStyles.universityLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return null;
  }
}
