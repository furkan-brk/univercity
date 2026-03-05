import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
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
                const Row(
                  children: [
                    Icon(Icons.emoji_events, size: 18, color: Colors.amber),
                    SizedBox(width: 6),
                    Text(
                      'Siralama',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.leaderboard),
                  child: Text(
                    'Tumunu Gor',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade600,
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
        return Colors.amber;
      case 2:
        return Colors.grey.shade400;
      case 3:
        return Colors.brown.shade300;
      default:
        return Colors.grey;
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
            backgroundColor: Colors.grey.shade200,
            backgroundImage:
                entry.avatarUrl != null ? NetworkImage(entry.avatarUrl!) : null,
            child: entry.avatarUrl == null
                ? Text(
                    entry.username.isNotEmpty
                        ? entry.username[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              entry.username,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${entry.totalPoints}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: entry.levelColor,
            ),
          ),
        ],
      ),
    );
  }
}
