import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Gradient stat card used on the activity screen.
///
/// Fully responsive — height, padding, icon size, and font sizes scale
/// via [AppResponsive] to work on 320dp–428dp+ screens.
///
/// ```dart
/// AppStatCard(
///   title: 'Yeni Takipci',
///   subtitle: 'Son 7 gun',
///   value: '42',
///   gradient: AppGradients.instagram,
///   shadowColor: Colors.pink,
/// )
/// ```
class AppStatCard extends StatelessWidget {
  /// Card heading (e.g. "Yeni Takipci").
  final String title;

  /// Secondary label below heading (e.g. "Son 7 gun").
  final String subtitle;

  /// Large value displayed at the bottom-right (e.g. "42").
  final String value;

  /// Background gradient for the card.
  final Gradient gradient;

  /// Base color used to generate the colored shadow via [AppShadows.colored].
  final Color shadowColor;

  /// Optional leading icon displayed before the title.
  final IconData? icon;

  const AppStatCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.gradient,
    required this.shadowColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: r.scale(9),
        vertical: r.scale(16),
      ),
      constraints: BoxConstraints(minHeight: r.scale(101)),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.colored(shadowColor),
      ),
      padding: EdgeInsets.fromLTRB(
        r.scale(15),
        r.scale(18),
        r.scale(24),
        r.scale(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: r.scale(14), color: AppTextStyles.statCardTitle.color),
                SizedBox(width: r.scale(6)),
              ],
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.statCardTitle.copyWith(
                    fontSize: r.sp(AppTextStyles.statCardTitle.fontSize ?? 12),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: AppTextStyles.statCardSubtitle.copyWith(
              fontSize: r.sp(AppTextStyles.statCardSubtitle.fontSize ?? 10),
            ),
          ),
          SizedBox(height: r.scale(AppSpacing.md)),
          Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: AppTextStyles.statCardValue.copyWith(
                  fontSize: r.sp(AppTextStyles.statCardValue.fontSize ?? 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
