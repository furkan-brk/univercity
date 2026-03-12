import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/features/gamification/widgets/level_ring_avatar.dart';
import 'package:unipp/routes/app_routes.dart';

/// Nallagram'ın color-coded category chip pattern'inden ilham alınarak
/// oluşturulan "Bu Haftanın Yıldızları" bölümü.
///
/// Explore ekranında arama yapılmadığında (boş durum) gösterilir.
/// Leaderboard'daki ilk 5 kullanıcıyı gradient kartlarla sergiler.
///
/// GamificationController'ı lazy olarak bulur;
/// leaderboard boşsa fetchLeaderboard() tetikler.
class TopUsersSection extends StatefulWidget {
  const TopUsersSection({super.key});

  @override
  State<TopUsersSection> createState() => _TopUsersSectionState();
}

class _TopUsersSectionState extends State<TopUsersSection> {
  GamificationController? _ctrl;

  @override
  void initState() {
    super.initState();
    try {
      _ctrl = Get.find<GamificationController>();
      if (_ctrl!.leaderboard.isEmpty && !_ctrl!.leaderboardLoading.value) {
        _ctrl!.fetchLeaderboard();
      }
    } catch (_) {
      _ctrl = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ctrl == null) return const SizedBox.shrink();

    return Obx(() {
      final loading = _ctrl!.leaderboardLoading.value;
      final entries = _ctrl!.leaderboard.take(5).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Bölüm başlığı ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.warning, AppColors.warningBorder],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.emoji_events_rounded,
                      color: AppColors.white, size: 16),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bu Haftanın Yıldızları',
                      style: AppTextStyles.sectionHeader.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'En çok puan kazananlar',
                      style: AppTextStyles.smallLabel.copyWith(
                        fontWeight: FontWeight.normal,
                        color: AppColors.subtitleText,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.leaderboard),
                  child: Text(
                    'Tümü',
                    style: AppTextStyles.followButton.copyWith(
                      color: AppColors.followBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Kartlar ───────────────────────────────────────────────
          if (loading && entries.isEmpty)
            _buildShimmer()
          else if (entries.isEmpty)
            _buildEmpty()
          else
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) =>
                    _StarUserCard(entry: entries[index], rank: index + 1),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildShimmer() {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, __) => Container(
          width: 110,
          height: 140,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Henüz sıralama verisi yok',
        style: AppTextStyles.bodySm.copyWith(
            color: AppColors.hintText),
      ),
    );
  }
}

// ── Tek yıldız kullanıcı kartı ───────────────────────────────────────────────
class _StarUserCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;

  const _StarUserCard({required this.entry, required this.rank});

  /// Sıraya göre gradient renkleri (Nallagram color-coded chip pattern'inden ilham)
  static const _goldStart = AppColors.warning;
  static const _goldEnd = AppColors.warningBorder;
  static const _silverStart = Color(0xFF94A3B8);
  static const _silverEnd = Color(0xFF64748B);
  static const _bronzeStart = Color(0xFFCD7C2F);
  static const _bronzeEnd = Color(0xFFB45309);
  static const _defaultStart = Color(0xFF6366F1);
  static const _defaultEnd = Color(0xFF8B5CF6);

  List<Color> _cardGradient() {
    switch (rank) {
      case 1:
        return [_goldStart, _goldEnd];
      case 2:
        return [_silverStart, _silverEnd];
      case 3:
        return [_bronzeStart, _bronzeEnd];
      default:
        return [_defaultStart, _defaultEnd];
    }
  }

  Color _shadowColor() {
    switch (rank) {
      case 1:
        return _goldStart.withValues(alpha: 0.4);
      case 2:
        return _silverStart.withValues(alpha: 0.3);
      case 3:
        return _bronzeStart.withValues(alpha: 0.3);
      default:
        return _defaultStart.withValues(alpha: 0.25);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _cardGradient();

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.userProfile,
          arguments: entry.username),
      child: Container(
        width: 110,
        height: 140,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _shadowColor(),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Sıra numarası
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.glassWhiteLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#$rank',
                    style: AppTextStyles.gridOverlay.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              // Avatar with level ring
              LevelRingAvatar(
                imageUrl: entry.avatarUrl,
                displayName: entry.username,
                level: entry.level,
                radius: 24,
                glowEnabled: false, // kart zaten renkli, glow gereksiz
              ),
              const SizedBox(height: 8),
              // Kullanıcı adı
              Text(
                entry.username,
                style: AppTextStyles.storyLabel.copyWith(
                  color: AppColors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              // Puan
              Text(
                '${entry.totalPoints} puan',
                style: AppTextStyles.bubbleTime.copyWith(
                  color: AppColors.textOnDarkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
