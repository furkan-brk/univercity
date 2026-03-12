import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';

/// Standardized bottom sheet wrapper.
/// Ensures consistent shape (lg radius), handle bar, background, and padding.
abstract class AppBottomSheet {
  /// Show a modal bottom sheet with standard UniApp styling.
  static Future<T?> show<T>({
    required Widget child,
    bool isScrollControlled = false,
    bool useSafeArea = true,
  }) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      backgroundColor: AppColors.white,
      isScrollControlled: isScrollControlled,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) {
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Standard handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            child,
          ],
        );

        if (useSafeArea) {
          return SafeArea(child: content);
        }
        return content;
      },
    );
  }
}
