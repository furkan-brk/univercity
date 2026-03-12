import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/routes/app_routes.dart';

/// Nallagram'ın _statColumn() + blog_element card shadow pattern'inden ilham
/// alınarak oluşturulan profil rozet vitrini.
///
/// Profildeki stats row'un altında yatay kaydırılabilir rozet vitrini gösterir.
/// - Kazanılmış 3 öne çıkan rozet (altın kenarlı kart)
/// - Kazanılmamış rozetler soluk gösterilmez — önce kazanılanlar sıralanır
/// - "Tümünü Gör" butonu ile BadgesScreen'e yönlendirir
///
/// Bağımsız widget olarak herhangi bir yerde kullanılabilir;
/// GamificationController'ı lazy olarak bulur.
class BadgeShowcaseWidget extends StatefulWidget {
  const BadgeShowcaseWidget({super.key});

  @override
  State<BadgeShowcaseWidget> createState() => _BadgeShowcaseWidgetState();
}

class _BadgeShowcaseWidgetState extends State<BadgeShowcaseWidget> {
  GamificationController? _ctrl;

  @override
  void initState() {
    super.initState();
    try {
      _ctrl = Get.find<GamificationController>();
      if (_ctrl!.badges.isEmpty && !_ctrl!.badgesLoading.value) {
        _ctrl!.fetchBadges();
      }
    } catch (_) {
      _ctrl = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ctrl == null) return const SizedBox.shrink();

    return Obx(() {
      final loading = _ctrl!.badgesLoading.value;
      final badges = _ctrl!.badges;

      if (loading && badges.isEmpty) {
        return _buildShimmer();
      }

      if (badges.isEmpty) return const SizedBox.shrink();

      // Kazanılanlar önce, sonra henüz kazanılmamışlar
      final sorted = [...badges]..sort((a, b) {
          if (a.isEarned && !b.isEarned) return -1;
          if (!a.isEarned && b.isEarned) return 1;
          return 0;
        });

      final preview = sorted.take(3).toList();
      final earnedCount = badges.where((b) => b.isEarned).length;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Başlık satırı ──────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.military_tech_rounded,
                        size: 16, color: AppColors.warning),
                    const SizedBox(width: 6),
                    Text(
                      'Rozetler',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.darkText,
                      ),
                    ),
                    if (earnedCount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.xs + 2),
                        ),
                        child: Text(
                          '$earnedCount',
                          style: AppTextStyles.smallLabel.copyWith(
                            color: AppColors.warningBorder,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.badges),
                  child: Text(
                    'Tümünü Gör',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.followBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Yatay kaydırılabilir rozet kartları ───────────────────
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: preview.length + 1, // +1 "Tümünü Gör" kartı
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  if (index == preview.length) {
                    return _SeeAllCard(
                      totalCount: badges.length,
                      earnedCount: earnedCount,
                    );
                  }
                  return _BadgeCard(badge: preview[index]);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, __) => Container(
            width: 76,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(AppRadius.searchBar),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Tek rozet kartı ──────────────────────────────────────────────────────────
class _BadgeCard extends StatelessWidget {
  final Badge badge;
  const _BadgeCard({required this.badge});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.badges),
      child: Container(
        width: 76,
        height: 96,
        // blog_element.dart'taki card shadow pattern
        decoration: BoxDecoration(
          color: badge.isEarned ? AppColors.cardBg : AppColors.sectionBg,
          borderRadius: BorderRadius.circular(AppRadius.searchBar),
          border: Border.all(
            color: badge.isEarned
                ? AppColors.warning.withValues(alpha: 0.5)
                : AppColors.borderLight,
            width: badge.isEarned ? 1.5 : 1.0,
          ),
          boxShadow: badge.isEarned
              ? [
                  BoxShadow(
                    color: AppColors.warning.withValues(alpha: 0.25),
                    blurRadius: 12,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Opacity(
          opacity: badge.isEarned ? 1.0 : 0.5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: badge.isEarned
                          ? AppColors.warning.withValues(alpha: 0.12)
                          : AppColors.shimmerBase,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      badge.displayIcon,
                      size: 22,
                      color: badge.isEarned
                          ? AppColors.warning
                          : AppColors.hintText,
                    ),
                  ),
                  if (!badge.isEarned)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Icon(Icons.lock_rounded,
                          size: 11, color: AppColors.subtitleText),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  badge.name,
                  style: AppTextStyles.smallLabel.copyWith(
                    fontSize: 10,
                    color: badge.isEarned
                        ? AppColors.bodyText
                        : AppColors.subtitleText,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── "Tümünü Gör" kart butonu ─────────────────────────────────────────────────
class _SeeAllCard extends StatelessWidget {
  final int totalCount;
  final int earnedCount;

  const _SeeAllCard({
    required this.totalCount,
    required this.earnedCount,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.badges),
      child: Container(
        width: 76,
        height: 96,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.followBlue.withValues(alpha: 0.08),
              AppColors.followBlue.withValues(alpha: 0.15),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.searchBar),
          border: Border.all(
              color: AppColors.followBlue.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.grid_view_rounded,
                size: 22, color: AppColors.followBlue.withValues(alpha: 0.7)),
            const SizedBox(height: 6),
            Text(
              '$earnedCount/$totalCount',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.followBlue,
              ),
            ),
            Text(
              'Tümü',
              style: AppTextStyles.smallLabel.copyWith(
                fontSize: 10,
                color: AppColors.followBlue.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
