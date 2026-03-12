import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';

/// Unified user list tile used across activity suggestions, explore user results,
/// profile follower/following lists, and anywhere a user row is displayed.
///
/// Responsive — avatar radius, icon sizes, and font sizes scale via
/// [AppResponsive]. Works harmoniously with [AppAvatar] and [AppFollowButton].
///
/// ```dart
/// AppUserTile(
///   displayName: 'Ahmet Yilmaz',
///   username: 'ahmet_yilmaz',
///   universityName: 'Istanbul Universitesi',
///   avatarUrl: 'https://...',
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
    this.trailing,
    this.onTap,
    this.showUniversityBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final avatarRadius = r.scale(24);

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
        style: AppTextStyles.username.copyWith(
          fontSize: r.sp(AppTextStyles.username.fontSize ?? 14),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: _buildSubtitle(r),
      trailing: trailing,
    );
  }

  Widget? _buildSubtitle(AppResponsive r) {
    // Custom subtitle takes priority
    if (subtitle != null) {
      return Text(
        subtitle!,
        style: AppTextStyles.meta.copyWith(
          fontSize: r.sp(AppTextStyles.meta.fontSize ?? 12),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    // University badge
    if (showUniversityBadge && universityName != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.school, size: r.scale(12), color: AppColors.universityBlue),
          SizedBox(width: r.scale(AppSpacing.xs)),
          Flexible(
            child: Text(
              universityName!,
              style: AppTextStyles.universityLabel.copyWith(
                fontSize: r.sp(AppTextStyles.universityLabel.fontSize ?? 11),
              ),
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
