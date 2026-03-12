import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:unipp/core/api/api_client.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/auth/controllers/auth_controller.dart';
import 'package:unipp/features/settings/controllers/settings_controller.dart';
import 'package:unipp/features/settings/widgets/language_selector_dialog.dart';
import 'package:unipp/features/settings/widgets/theme_selector_dialog.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/shared/widgets/app_avatar.dart';

class AppSettings extends StatelessWidget {
  const AppSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final settings = Get.find<SettingsController>();

    return Obx(() => Scaffold(
      backgroundColor: AppColors.sectionBg,
      appBar: AppBar(
        title: const Text('Ayarlar'),
      ),
      body: ListView(
        children: [
          // ── Profile Card ─────────────────────────────────────────────
          Obx(() {
            final user = auth.user.value;
            return Container(
              color: AppColors.cardBg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: [
                  AppAvatar(
                    url: user?.avatarUrl,
                    displayName: user?.username ?? '?',
                    radius: 32,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? '',
                          style: AppTextStyles.h5.copyWith(
                              fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user != null ? '@${user.username}' : '',
                          style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.subtitleText),
                        ),
                        if (user?.universityName != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            user!.universityName!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.universityBlue,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.editProfile),
                    child: Text(
                      'Duzenle',
                      style: AppTextStyles.buttonLabel,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          // ── Hesap ────────────────────────────────────────────────────
          _SectionHeader('Hesap'),
          _SettingsTile(
            icon: FontAwesomeIcons.user,
            label: 'Profili Duzenle',
            onTap: () => Get.toNamed(AppRoutes.editProfile),
          ),
          _SettingsTile(
            icon: FontAwesomeIcons.graduationCap,
            label: 'Universite Emaili',
            onTap: () => Get.toNamed(AppRoutes.universityLink),
          ),

          const SizedBox(height: 12),

          // ── Bildirimler ──────────────────────────────────────────────
          _SectionHeader('Bildirimler'),
          _ToggleTile(
            icon: FontAwesomeIcons.bell,
            label: 'Anlık Bildirimler',
            value: settings.pushNotifications.value,
            onChanged: settings.setPushNotifications,
          ),
          _ToggleTile(
            icon: FontAwesomeIcons.envelope,
            label: 'E-posta Bildirimleri',
            value: settings.emailNotifications.value,
            onChanged: settings.setEmailNotifications,
          ),

          const SizedBox(height: 12),

          // ── Gizlilik ─────────────────────────────────────────────────
          _SectionHeader('Gizlilik'),
          _ToggleTile(
            icon: FontAwesomeIcons.lock,
            label: 'Hesabi Gizle',
            value: settings.privateAccount.value,
            onChanged: settings.setPrivateAccount,
          ),
          _SettingsTile(
            icon: FontAwesomeIcons.ban,
            label: 'Engellenen Hesaplar',
            onTap: () {},
          ),

          const SizedBox(height: 12),

          // ── Uygulama ─────────────────────────────────────────────────
          _SectionHeader('Uygulama'),
          _SettingsTile(
            icon: FontAwesomeIcons.sun,
            label: 'Tema',
            trailing: Text(
              'Acik',
              style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.subtitleText),
            ),
            onTap: () => ThemeSelectorDialog.show(),
          ),
          _SettingsTile(
            icon: FontAwesomeIcons.globe,
            label: 'Dil',
            trailing: Text(
              'Turkce',
              style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.subtitleText),
            ),
            onTap: () => LanguageSelectorDialog.show(),
          ),

          const SizedBox(height: 12),

          // ── Destek ───────────────────────────────────────────────────
          _SectionHeader('Destek'),
          _SettingsTile(
            icon: FontAwesomeIcons.circleQuestion,
            label: 'Yardim Merkezi',
            onTap: () => Get.toNamed(Routes.helpCenter),
          ),
          _SettingsTile(
            icon: FontAwesomeIcons.commentDots,
            label: 'Geri Bildirim',
            onTap: () {},
          ),

          const SizedBox(height: 12),

          // ── Geliştirici ────────────────────────────────────────────────
          _SectionHeader('Gelistirici'),
          _SettingsTile(
            icon: FontAwesomeIcons.server,
            label: 'API URL',
            trailing: SizedBox(
              width: 160,
              child: Text(
                ApiClient.baseUrl,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.subtitleText,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
            onTap: () => _showApiUrlDialog(),
          ),

          const SizedBox(height: 24),

          // ── Logout ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorLight,
                foregroundColor: AppColors.error,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
                ),
              ),
              icon: const FaIcon(
                FontAwesomeIcons.rightFromBracket,
                size: 16,
                color: AppColors.error,
              ),
              label: Text(
                'Cikis Yap',
                style: AppTextStyles.buttonLabel.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.error,
                ),
              ),
              onPressed: () => _confirmLogout(context),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    ));
  }

  void _showApiUrlDialog() {
    final controller = TextEditingController(text: ApiClient.baseUrl);
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
        title: Text('API URL', style: AppTextStyles.h4),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              style: AppTextStyles.bodySm,
              decoration: InputDecoration(
                hintText: 'https://xxx.trycloudflare.com/api/v1',
                hintStyle:
                    AppTextStyles.caption.copyWith(color: AppColors.hintText),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste, size: 18),
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    if (data?.text != null) {
                      var url = data!.text!.trim();
                      // Auto-append /api/v1 if user pastes just the domain
                      if (!url.contains('/api/')) {
                        url = url.endsWith('/') ? '${url}api/v1' : '$url/api/v1';
                      }
                      controller.text = url;
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cloudflare tunnel URL\'ini buraya yapistirin.\nUygulama yeniden baslatilinca aktif olur.',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.subtitleText, fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ApiClient.clearBaseUrl();
              Get.back();
              Get.snackbar(
                'Sifirlandi',
                'Varsayilan URL\'e donuldu. Uygulamayi yeniden baslatin.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: Text('Sifirla',
                style: AppTextStyles.buttonLabel
                    .copyWith(color: AppColors.subtitleText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.followBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xs + 2),
              ),
            ),
            onPressed: () {
              final url = controller.text.trim();
              if (url.isNotEmpty) {
                ApiClient.setBaseUrl(url);
                Get.back();
                Get.snackbar(
                  'Kaydedildi',
                  'Yeni URL: $url\nUygulamayi yeniden baslatin.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: AppColors.white,
                );
              }
            },
            child: Text('Kaydet',
                style: AppTextStyles.buttonLabel.copyWith(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        title: Text(
          'Cikis Yap',
          style: AppTextStyles.h4,
        ),
        content: Text(
          'Hesabindan cikmak istedigine emin misin?',
          style: AppTextStyles.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(
              'Iptal',
              style: AppTextStyles.buttonLabel,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xs + 2),
              ),
            ),
            onPressed: () {
              Get.back();
              Get.find<AuthController>().logout();
            },
            child: Text(
              'Cikis Yap',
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

// ── Section header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBg,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.overline.copyWith(
          color: AppColors.subtitleText,
        ),
      ),
    );
  }
}

// ── Settings tile ─────────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBg,
      child: ListTile(
        leading: FaIcon(icon, color: AppColors.bodyText, size: 18),
        title: Text(
          label,
          style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500),
        ),
        trailing: trailing ??
            const Icon(Icons.chevron_right, color: AppColors.hintText),
        onTap: onTap,
      ),
    );
  }
}

// ── Toggle tile ───────────────────────────────────────────────────────────────
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBg,
      child: ListTile(
        leading: FaIcon(icon, color: AppColors.bodyText, size: 18),
        title: Text(
          label,
          style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500),
        ),
        trailing: CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.followBlue,
        ),
      ),
    );
  }
}
