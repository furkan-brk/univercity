import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

class LanguageSelectorDialog extends StatelessWidget {
  const LanguageSelectorDialog({super.key});

  static void show() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => const LanguageSelectorDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = 'tr';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Dil Seçimi',
                  style: AppTextStyles.h4,
                ),
              ),
            ),
            AppSpacing.vMd,
            _LanguageOption(
              flag: '🇹🇷',
              label: 'Türkçe',
              isSelected: selected == 'tr',
              onTap: () => Get.back(),
            ),
            _LanguageOption(
              flag: '🇬🇧',
              label: 'English',
              isSelected: selected == 'en',
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Coming Soon',
                  'English language support is coming soon',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.warning,
                  colorText: AppColors.darkText,
                  borderRadius: AppRadius.sm,
                  margin: const EdgeInsets.all(12),
                );
              },
            ),
            AppSpacing.vMd,
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        label,
        style: AppTextStyles.bodyMd.copyWith(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? AppColors.primary : AppColors.darkText,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppColors.primary, size: 22)
          : const Icon(Icons.radio_button_unchecked,
              color: AppColors.cardBorder, size: 22),
      onTap: onTap,
    );
  }
}
