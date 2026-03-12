import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Section header row with title, optional count badge, and optional action.
///
/// Replaces the explore `_SectionHeader` pattern and can be reused
/// wherever a labeled section divider is needed (activity, profile, etc.).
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
    return Padding(
      padding: AppSpacing.sectionHeaderPad,
      child: Row(
        children: [
          Text(title, style: AppTextStyles.sectionHeader),
          if (count != null) ...[
            AppSpacing.hSm,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '$count',
                style: AppTextStyles.meta.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: AppTextStyles.buttonLabel.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
