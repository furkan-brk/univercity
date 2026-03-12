import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';

/// Standardized bottom sheet wrapper.
///
/// Responsive — handle bar and padding scale via [AppResponsive].
abstract class AppBottomSheet {
  /// Show a modal bottom sheet with standard UniApp styling.
  static Future<T?> show<T>({
    required Widget child,
    bool isScrollControlled = false,
    bool useSafeArea = true,
  }) {
    final context = Get.context;
    if (context == null) {
      return Future.value(null);
    }
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: isScrollControlled,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (context) {
        final r = AppResponsive.of(context);
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Standard handle bar
            Container(
              width: r.scale(40),
              height: r.scale(4),
              margin: EdgeInsets.only(
                top: r.scale(AppSpacing.md),
                bottom: r.scale(AppSpacing.lg),
              ),
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(r.scale(2)),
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
