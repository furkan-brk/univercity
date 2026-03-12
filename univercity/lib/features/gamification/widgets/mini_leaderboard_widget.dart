import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/controllers/gamification_controller.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';
import 'package:unipp/routes/app_routes.dart';

class MiniLeaderboardWidget extends StatelessWidget {
  const MiniLeaderboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GamificationController>();

    return Obx(() {
      final entries = controller.leaderboard.take(3).toList();

      if (entries.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppRadius.searchBar),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        size: 18, color: AppColors.warning),
                    const SizedBox(width: 6),
                    Text(
                      'Sıralama',
                      style: AppTextStyles.h6,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.leaderboard),
                  child: Text(
                    'Tümünü Gör',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...entries.map((entry) => _MiniEntry(entry: entry)),
          ],
        ),
      );
    });
  }
}

class _MiniEntry extends StatelessWidget {
  final LeaderboardEntry entry;
  const _MiniEntry({required this.entry});

  Color get _rankColor {
    switch (entry.rank) {
      case 1:
        return AppColors.warning;
      case 2:
        return AppColors.hintText;
      case 3:
        return AppColors.rankGoldText;
      default:
        return AppColors.subtitleText;
    }
  }

  IconData get _rankIcon {
    switch (entry.rank) {
      case 1:
        return Icons.looks_one;
      case 2:
        return Icons.looks_two;
      case 3:
        return Icons.looks_3;
      default:
        return Icons.tag;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(_rankIcon, size: 20, color: _rankColor),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.avatarFallbackBg,
            backgroundImage:
                entry.avatarUrl != null ? NetworkImage(entry.avatarUrl!) : null,
            child: entry.avatarUrl == null
                ? Text(
                    entry.username.isNotEmpty
                        ? entry.username[0].toUpperCase()
                        : '?',
                    style: AppTextStyles.smallLabel,
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              entry.username,
              style: AppTextStyles.bodySm.copyWith(
                  fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${entry.totalPoints}',
            style: AppTextStyles.bodySm.copyWith(
              fontWeight: FontWeight.w700,
              color: entry.levelColor,
            ),
          ),
        ],
      ),
    );
  }
}
