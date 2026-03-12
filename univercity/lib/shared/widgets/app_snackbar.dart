import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';

/// Centralized snackbar helpers replacing inline `Get.snackbar(...)` calls.
abstract class AppSnackbar {
  static void success(String title, {String? message}) {
    Get.snackbar(
      title,
      message ?? '',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: AppRadius.sm,
      margin: const EdgeInsets.all(12),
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
      margin: const EdgeInsets.all(12),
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
      margin: const EdgeInsets.all(12),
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
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }
}
