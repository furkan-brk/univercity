import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';

/// Centralized snackbar helpers replacing inline `Get.snackbar(...)` calls.
///
/// Responsive — margin adapts via [AppResponsive.screenPadding].
abstract class AppSnackbar {
  /// Responsive margin that adapts to screen width.
  static EdgeInsets get _margin {
    final context = Get.context;
    if (context != null) {
      final r = AppResponsive.of(context);
      return EdgeInsets.symmetric(
        horizontal: r.screenPadding,
        vertical: r.scale(AppSpacing.md),
      );
    }
    return const EdgeInsets.all(12);
  }

  static void success(String title, {String? message}) {
    Get.snackbar(
      title,
      message ?? '',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: AppRadius.sm,
      margin: _margin,
      duration: const Duration(seconds: 3),
    );
  }

  static void error(String title, {String? message}) {
    Get.snackbar(
      title,
      message ?? '',
      backgroundColor: AppColors.error,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: AppRadius.sm,
      margin: _margin,
      duration: const Duration(seconds: 3),
    );
  }

  static void warning(String title, {String? message}) {
    Get.snackbar(
      title,
      message ?? '',
      backgroundColor: AppColors.warning,
      colorText: AppColors.darkText,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: AppRadius.sm,
      margin: _margin,
      duration: const Duration(seconds: 3),
    );
  }

  static void info(String title, {String? message}) {
    Get.snackbar(
      title,
      message ?? '',
      backgroundColor: AppColors.followBlue,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: AppRadius.sm,
      margin: _margin,
      duration: const Duration(seconds: 3),
    );
  }
}
