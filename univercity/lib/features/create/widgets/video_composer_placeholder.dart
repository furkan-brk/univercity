import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class VideoComposerPlaceholder extends StatelessWidget {
  const VideoComposerPlaceholder({super.key});

  static void show() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => const VideoComposerPlaceholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.xxl),
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Animated icon area
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.videocam_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            AppSpacing.vXl,

            Text(
              'Video Paylaşımı Yakında!',
              style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vSm,
            Text(
              'Video oluşturma ve paylaşma özelliği\nüzerinde çalışıyoruz.',
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vXxl,

            // Notify button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.notifications_active_outlined, size: 18),
                label: const Text('Bilgilendir'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.searchBar),
                  ),
                ),
                onPressed: () {
                  Get.back();
                  AppSnackbar.success(
                    'Kaydedildi!',
                    message:
                        'Video özelliği hazır olduğunda seni bilgilendireceğiz.',
                  );
                },
              ),
            ),
            AppSpacing.vLg,
          ],
        ),
      ),
    );
  }
}
