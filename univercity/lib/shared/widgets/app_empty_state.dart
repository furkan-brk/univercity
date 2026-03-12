import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Unified empty state widget used across all screens.
///
/// Responsive — icon size and padding scale with screen width via [AppResponsive].
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onRefresh;
  final String refreshLabel;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onRefresh,
    this.refreshLabel = 'Yenile',
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.scale(32)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: r.scale(52), color: AppColors.iconLight),
            SizedBox(height: r.scale(AppSpacing.md)),
            Text(
              title,
              style: AppTextStyles.emptyTitle.copyWith(
                fontSize: r.sp(AppTextStyles.emptyTitle.fontSize ?? 16),
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: AppTextStyles.emptySubtitle.copyWith(
                  fontSize: r.sp(AppTextStyles.emptySubtitle.fontSize ?? 13),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRefresh != null) ...[
              SizedBox(height: r.scale(AppSpacing.md)),
              TextButton(
                onPressed: onRefresh,
                child: Text(
                  refreshLabel,
                  style: AppTextStyles.buttonLabel.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
