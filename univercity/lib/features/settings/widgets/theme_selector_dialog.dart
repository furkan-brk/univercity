import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

class ThemeSelectorDialog extends StatelessWidget {
  const ThemeSelectorDialog({super.key});

  static void show() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => const ThemeSelectorDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Currently only light theme is supported
    final selected = 'light';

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
                  'Tema Seçimi',
                  style: AppTextStyles.h4,
                ),
              ),
            ),
            AppSpacing.vMd,
            _ThemeOption(
              icon: Icons.light_mode_outlined,
              label: 'Açık Tema',
              isSelected: selected == 'light',
              onTap: () {
                Get.back();
              },
            ),
            _ThemeOption(
              icon: Icons.dark_mode_outlined,
              label: 'Koyu Tema',
              isSelected: selected == 'dark',
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Yakında',
                  'Koyu tema desteği yakında eklenecek',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.warning,
                  colorText: AppColors.darkText,
                  borderRadius: AppRadius.sm,
                  margin: const EdgeInsets.all(12),
                );
              },
            ),
            _ThemeOption(
              icon: Icons.settings_suggest_outlined,
              label: 'Sistem Varsayılanı',
              isSelected: selected == 'system',
              onTap: () {
                Get.back();
                Get.snackbar(
                  'Yakında',
                  'Sistem teması desteği yakında eklenecek',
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

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppColors.primary : AppColors.bodyText,
        size: 22,
      ),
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
