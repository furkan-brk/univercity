import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

class AppConfirmDialog {
  static Future<bool?> show({
    required String title,
    required String message,
    String cancelText = 'Vazgeç',
    String confirmText = 'Onayla',
    Color? confirmColor,
    bool isDangerous = false,
  }) {
    final btnColor = confirmColor ?? (isDangerous ? AppColors.error : AppColors.primary);
    return Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        title: Text(title, style: AppTextStyles.h4),
        content: Text(message, style: AppTextStyles.bodyMd),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(cancelText, style: AppTextStyles.buttonLabel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: btnColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xs + 2),
              ),
            ),
            onPressed: () => Get.back(result: true),
            child: Text(
              confirmText,
              style: AppTextStyles.buttonLabel.copyWith(
                color: AppColors.textOnPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
