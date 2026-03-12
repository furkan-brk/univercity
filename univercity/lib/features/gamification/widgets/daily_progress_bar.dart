import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

/// Nallagram'ın gradient overlay pattern'inden ilham alınarak oluşturulan
/// feed üstü günlük ilerleme çubuğu.
///
/// Feed ekranında stories bölümünün hemen altında ince bir banner olarak gösterilir.
/// "Bugün 3/5 etkileşim" gibi günlük aktivite takibi sağlar.
///
/// Hedef: Her gün 5 etkileşim (like + yorum + kaydet) teşvik edilir.
/// Gerçek sayaç backend'den gelene kadar GamificationController.points'teki
/// todayPoints kullanılır (TODO: backend'e today_interactions endpoint ekle).
class DailyProgressBar extends StatelessWidget {
  /// Günlük hedef etkileşim sayısı
  final int dailyGoal;

  /// Bugün yapılan etkileşim sayısı.
  /// null geçilirse GamificationController'dan otomatik alınır.
  final int? currentCount;

  const DailyProgressBar({
    super.key,
    this.dailyGoal = 5,
    this.currentCount,
  });

  @override
  Widget build(BuildContext context) {
    if (currentCount != null) {
      return _buildBar(currentCount!, dailyGoal, null);
    }

    GamificationController? ctrl;
    try {
      ctrl = Get.find<GamificationController>();
    } catch (_) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      final pts = ctrl!.points.value;
      if (pts == null) return const SizedBox.shrink();
      // TODO: Backend'den today_interactions gelince burası güncellenir.
      // Şimdilik totalPoints'i 5'e bölerek mock günlük değer hesapla.
      final mockToday = (pts.totalPoints % 50).clamp(0, dailyGoal);
      return _buildBar(mockToday, dailyGoal, pts);
    });
  }

  Widget _buildBar(int current, int goal, UserPoints? pts) {
    final progress = (current / goal).clamp(0.0, 1.0);
    final isComplete = current >= goal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Başlık satırı ──────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isComplete
                        ? Icons.check_circle_rounded
                        : Icons.bolt_rounded,
                    size: 14,
                    color: isComplete
                        ? AppColors.online
                        : AppColors.warningBorder,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isComplete
                        ? 'Günlük hedef tamamlandı!'
                        : 'Günlük hedef',
                    style: AppTextStyles.smallLabel.copyWith(
                      color: isComplete
                          ? AppColors.online
                          : AppColors.iconDefault,
                    ),
                  ),
                ],
              ),
              Text(
                '$current/$goal etkileşim',
                style: AppTextStyles.smallLabel.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtitleText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),

          // ── Progress bar ───────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: AppColors.disabledBg,
                  valueColor: AlwaysStoppedAnimation(
                    isComplete
                        ? AppColors.online
                        : _progressColor(value),
                  ),
                );
              },
            ),
          ),

          // ── Küçük aktivite noktaları ───────────────────────────────
          const SizedBox(height: 4),
          Row(
            children: List.generate(goal, (index) {
              final done = index < current;
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: done ? 8 : 6,
                  height: done ? 8 : 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? (isComplete
                            ? AppColors.online
                            : AppColors.warningBorder)
                        : AppColors.disabledBg,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// İlerlemeye göre gradient renk (sarı → turuncu → yeşil)
  Color _progressColor(double value) {
    if (value < 0.4) return AppColors.warningBorder; // amber
    if (value < 0.7) return AppColors.trendingOrange; // orange
    return AppColors.online; // green — neredeyse tam
  }
}
