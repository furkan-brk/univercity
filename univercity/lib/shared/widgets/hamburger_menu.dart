import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/models/user_model.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';
import 'package:unipp/shared/widgets/app_confirm_dialog.dart';

enum FeedSection { inUniversity, between }

class HamburgerMenu extends StatelessWidget {
  final FeedSection currentSection;
  final ValueChanged<FeedSection> onSectionChanged;
  final AppUser? user;

  const HamburgerMenu({
    super.key,
    required this.currentSection,
    required this.onSectionChanged,
    this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surfaceElevated,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── User info header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppAvatar(
                    url: user?.avatarUrl,
                    displayName: user?.displayName ?? '?',
                    radius: AppResponsive.of(context).scale(28),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    user?.displayName ?? 'Kullanıcı',
                    style: AppTextStyles.h5,
                  ),
                  Text(
                    '@${user?.username ?? ''}',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (user?.universityName != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.school,
                            size: 13, color: AppColors.accent),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          user!.universityName!,
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderLight),
            const SizedBox(height: AppSpacing.sm),

            // ── Section header ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: 6,
              ),
              child: Text('BÖLÜM', style: AppTextStyles.overline),
            ),

            // ── IN UNIVERSITY tile ────────────────────────────────────────
            _SectionTile(
              icon: Icons.school_outlined,
              activeIcon: Icons.school,
              label: 'IN UNIVERSITY',
              subtitle: 'Akış · Üniversite içi',
              isSelected: currentSection == FeedSection.inUniversity,
              isLocked: user?.isEduUser == false,
              onTap: () {
                if (user?.isEduUser == false) {
                  _showEduRequired(context);
                  return;
                }
                onSectionChanged(FeedSection.inUniversity);
                Navigator.pop(context);
              },
            ),

            // ── BETWEEN UNIVERSITY tile ───────────────────────────────────
            _SectionTile(
              icon: Icons.public_outlined,
              activeIcon: Icons.public,
              label: 'BETWEEN UNIVERSITY',
              subtitle: 'Gündem · Üniversiteler arası',
              isSelected: currentSection == FeedSection.between,
              isLocked: false,
              onTap: () {
                onSectionChanged(FeedSection.between);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1, color: AppColors.borderLight),
            const SizedBox(height: AppSpacing.sm),

            // ── Nav items ─────────────────────────────────────────────────
            _NavTile(
              icon: Icons.bookmark_border,
              label: 'Kaydedilenler',
              onTap: () => Navigator.pop(context),
            ),
            _NavTile(
              icon: Icons.groups_outlined,
              label: 'Kulüpler',
              onTap: () {
                Navigator.pop(context);
                Get.toNamed(AppRoutes.clubs);
              },
            ),
            _NavTile(
              icon: Icons.event_outlined,
              label: 'Etkinlikler',
              onTap: () {
                Navigator.pop(context);
                Get.toNamed(AppRoutes.events);
              },
            ),
            const Spacer(),
            const Divider(height: 1, color: AppColors.borderLight),
            _NavTile(
              icon: Icons.settings_outlined,
              label: 'Ayarlar',
              onTap: () {
                Navigator.pop(context);
                Get.toNamed(AppRoutes.settings);
              },
            ),
            _NavTile(
              icon: Icons.logout,
              label: 'Çıkış Yap',
              color: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(context);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  void _showEduRequired(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
        title: Text('Üniversite Doğrulaması Gerekli',
            style: AppTextStyles.h5),
        content: Text(
          'In University akışını görmek için üniversite (.edu.tr) mailinle doğrulama yapman gerekiyor.',
          style: AppTextStyles.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      title: 'Çıkış Yap',
      message: 'Hesabınızdan çıkış yapılacak. Devam etmek istiyor musunuz?',
      cancelText: 'Vazgeç',
      confirmText: 'Çıkış Yap',
      isDangerous: true,
    );
    if (confirmed == true) {
      await Get.find<AuthController>().logout();
    }
  }
}

// ── Section tile ────────────────────────────────────────────────────────────
class _SectionTile extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  const _SectionTile({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = isSelected
        ? AppColors.textOnDark
        : isLocked
            ? AppColors.textTertiary
            : AppColors.darkText;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
      child: Material(
        color: isSelected ? AppColors.secondary : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: textColor,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.chipLabel.copyWith(
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTextStyles.timestamp.copyWith(
                          color: isSelected
                              ? AppColors.textOnDarkMuted
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isLocked)
                  const Icon(Icons.lock_outline,
                      size: 16, color: AppColors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Nav tile ────────────────────────────────────────────────────────────────
class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.darkText;
    return ListTile(
      leading: Icon(icon, size: 22, color: c),
      title: Text(
        label,
        style: AppTextStyles.bodyMd.copyWith(
          fontWeight: FontWeight.w500,
          color: c,
        ),
      ),
      horizontalTitleGap: 8,
      onTap: onTap,
      dense: true,
    );
  }
}
