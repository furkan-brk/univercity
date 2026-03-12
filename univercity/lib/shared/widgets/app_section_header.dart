import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Section header row with title, optional count badge, and optional action.
///
/// Responsive — padding adapts via [AppResponsive.screenPadding],
/// font sizes scale via [AppResponsive.sp()].
///
/// ```dart
/// AppSectionHeader(
///   title: 'Kisiler',
///   count: 12,
///   actionLabel: 'Tumunu Gor',
///   onAction: () => controller.showAll(),
/// )
/// ```
class AppSectionHeader extends StatelessWidget {
  /// Section title displayed on the leading edge.
  final String title;

  /// Optional count shown as a small pill badge next to the title.
  final int? count;

  /// Optional trailing action label (e.g. "Tumunu Gor").
  final String? actionLabel;

  /// Callback for the trailing action. Ignored if [actionLabel] is null.
  final VoidCallback? onAction;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        r.screenPadding,
        r.scale(AppSpacing.lg),
        r.screenPadding,
        r.scale(AppSpacing.sm),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: AppTextStyles.sectionHeader.copyWith(
              fontSize: r.sp(AppTextStyles.sectionHeader.fontSize ?? 15),
            ),
          ),
          if (count != null) ...[
            SizedBox(width: r.scale(AppSpacing.sm)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.scale(8),
                vertical: r.scale(2),
              ),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '$count',
                style: AppTextStyles.meta.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: r.sp(11),
                ),
              ),
            ),
          ],
          const Spacer(),
          if (actionLabel != null)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                // Ensure min 48dp touch target for accessibility
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: r.scale(40),
                    minWidth: r.scale(48),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.scale(AppSpacing.xs),
                      vertical: r.scale(AppSpacing.xs),
                    ),
                    child: Text(
                      actionLabel!,
                      style: AppTextStyles.buttonLabel.copyWith(
                        color: AppColors.primary,
                        fontSize:
                            r.sp(AppTextStyles.buttonLabel.fontSize ?? 14),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
