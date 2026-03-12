import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Standard content type card for the create screen.
///
/// Shows an icon, title, subtitle, and chevron trailing. Supports
/// active/inactive states with different visual treatments.
///
/// ```dart
/// AppContentTypeCard(
///   type: 'Tweet',
///   icon: Icons.short_text,
///   subtitle: 'Kisa metin paylas',
///   onTap: () => openTweetComposer(),
/// )
/// ```
class AppContentTypeCard extends StatelessWidget {
  /// Card title (e.g. "Tweet", "Blog").
  final String type;

  /// Leading icon.
  final IconData icon;

  /// Description text below the title.
  final String subtitle;

  /// Called when the card is tapped. If null, card appears as inactive.
  final VoidCallback? onTap;

  const AppContentTypeCard({
    super.key,
    required this.type,
    required this.icon,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = onTap != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
            color:
                isActive ? AppColors.universityBlueBg : AppColors.cardBorder),
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: isActive
            ? AppColors.universityBlueBg.withValues(alpha: 0.4)
            : AppColors.white,
      ),
      child: ListTile(
        leading: Icon(icon,
            color: isActive ? AppColors.followBlue : AppColors.hintText),
        title: Text(type,
            style: AppTextStyles.h5.copyWith(
                fontSize: 15,
                color: isActive ? AppColors.darkText : AppColors.hintText)),
        subtitle: Text(subtitle,
            style: AppTextStyles.caption.copyWith(
                color: isActive
                    ? AppColors.iconDefault
                    : AppColors.hintText)),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 14,
            color: isActive
                ? AppColors.followBlue.withValues(alpha: 0.5)
                : AppColors.iconLight),
        onTap: onTap,
      ),
    );
  }
}
