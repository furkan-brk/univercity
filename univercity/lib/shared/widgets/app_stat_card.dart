import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Gradient stat card used on the activity screen.
///
/// Replaces the activity `_StatCard` pattern. Uses [AppShadows.colored]
/// instead of `elevation: 30` for consistent shadow treatment.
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
      margin: EdgeInsets.fromLTRB(r.scale(10), r.scale(20), r.scale(8), r.scale(20)),
      constraints: BoxConstraints(minHeight: r.scale(101)),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.colored(shadowColor),
      ),
      padding: EdgeInsets.fromLTRB(r.scale(15), r.scale(20), r.scale(30), r.scale(15)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: AppTextStyles.statCardTitle.color),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.statCardTitle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.statCardSubtitle),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(value, style: AppTextStyles.statCardValue),
          ),
        ],
      ),
    );
  }
}
