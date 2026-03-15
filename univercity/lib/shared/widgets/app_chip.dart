import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Unified chip / tab-filter widget used across events, activity, explore, etc.
///
/// Responsive — padding and icon size scale with screen width via [AppResponsive].
class AppChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const AppChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    final bgColor = isSelected ? AppColors.primary : AppColors.inputFill;
    final fgColor =
        isSelected ? AppColors.white : AppColors.iconDefault;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: r.scale(16),
            vertical: r.scale(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: r.scale(16), color: fgColor),
                SizedBox(width: r.scale(6)),
              ],
              Text(
                label,
                style: AppTextStyles.chipLabel.copyWith(
                  color: fgColor,
                  fontSize: r.sp(AppTextStyles.chipLabel.fontSize ?? 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
