import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _categories = <_FaqCategory>[
    _FaqCategory(
      title: 'Hesap',
      icon: Icons.person_outline,
      items: [
        _FaqItem(
          question: 'Şifremi nasıl değiştiririm?',
          answer:
              'UniApp şifre yerine e-posta doğrulama (OTP) kullanır. Her girişte e-postanıza gelen kodu kullanarak giriş yapabilirsiniz.',
        ),
        _FaqItem(
          question: 'Hesabımı nasıl silebilirim?',
          answer:
              'Ayarlar > Hesap bölümünden hesap silme talebinde bulunabilirsiniz. Bu işlem geri alınamaz ve tüm verileriniz kalıcı olarak silinir.',
        ),
        _FaqItem(
          question: 'Üniversite e-postamı nasıl bağlarım?',
          answer:
              'Ayarlar > Üniversite Emaili seçeneğinden .edu.tr uzantılı e-posta adresinizi ekleyebilir ve doğrulayabilirsiniz.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Gizlilik',
      icon: Icons.lock_outline,
      items: [
        _FaqItem(
          question: 'Hesabımı gizli yapabilir miyim?',
          answer:
              'Evet, Ayarlar > Gizlilik > Hesabı Gizle seçeneğini aktif ederek profilinizi sadece takipçilerinize görünür yapabilirsiniz.',
        ),
        _FaqItem(
          question: 'Birini nasıl engellerim?',
          answer:
              'Engellemek istediğiniz kullanıcının profiline gidin, sağ üst köşedeki üç nokta menüsünden "Engelle" seçeneğini kullanın.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Bildirimler',
      icon: Icons.notifications_outlined,
      items: [
        _FaqItem(
          question: 'Bildirimleri nasıl kapatırım?',
          answer:
              'Ayarlar > Bildirimler bölümünden anlık bildirimler ve e-posta bildirimlerini ayrı ayrı kapatabilirsiniz.',
        ),
        _FaqItem(
          question: 'Neden bildirim almıyorum?',
          answer:
              'Telefonunuzun bildirim ayarlarından UniApp\'e bildirim izni verildiğinden emin olun. Ayrıca uygulama içi bildirim ayarlarını kontrol edin.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Teknik Destek',
      icon: Icons.build_outlined,
      items: [
        _FaqItem(
          question: 'Uygulama çöküyor, ne yapmalıyım?',
          answer:
              'Uygulamayı tamamen kapatıp yeniden açın. Sorun devam ederse uygulamayı kaldırıp tekrar yükleyin. Verileriniz hesabınızda güvende kalır.',
        ),
        _FaqItem(
          question: 'Gönderi yüklenmiyor, ne yapmalıyım?',
          answer:
              'İnternet bağlantınızı kontrol edin. WiFi ve mobil veri arasında geçiş yapmayı deneyin. Sorun devam ederse uygulama önbelleğini temizleyin.',
        ),
        _FaqItem(
          question: 'Bir hata bildirmek istiyorum.',
          answer:
              'Ayarlar > Destek > Geri Bildirim bölümünden hata raporunuzu iletebilirsiniz. Ekran görüntüsü eklemek sorunu daha hızlı çözmemize yardımcı olur.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sectionBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text(
          'Yardım Merkezi',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          // Search hint
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              'Sıkça Sorulan Sorular',
              style: AppTextStyles.h4,
            ),
          ),
          AppSpacing.vSm,
          ..._categories.map((cat) => _CategorySection(category: cat)),

          // Contact support button
          AppSpacing.vXxl,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                Text(
                  'Aradığınızı bulamadınız mı?',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                AppSpacing.vMd,
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.mail_outline, size: 18),
                    label: const Text('Destek Ekibine Ulaş'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppRadius.searchBar),
                      ),
                    ),
                    onPressed: () {
                      // TODO: Open email or support form
                    },
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vXxxl,
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final _FaqCategory category;
  const _CategorySection({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(category.icon,
                    size: 20, color: AppColors.primary),
                AppSpacing.hSm,
                Text(
                  category.title,
                  style: AppTextStyles.h6.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          // FAQ items
          ...category.items.map((item) => _FaqTile(item: item)),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final _FaqItem item;
  const _FaqTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        title: Text(
          item.question,
          style: AppTextStyles.bodyMd.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        iconColor: AppColors.subtitleText,
        collapsedIconColor: AppColors.hintText,
        children: [
          Text(
            item.answer,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data models ──────────────────────────────────────────────────────────────
class _FaqCategory {
  final String title;
  final IconData icon;
  final List<_FaqItem> items;

  const _FaqCategory({
    required this.title,
    required this.icon,
    required this.items,
  });
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({
    required this.question,
    required this.answer,
  });
}
