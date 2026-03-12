import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

class LevelBadgeWidget extends StatelessWidget {
  final UserPoints userPoints;
  final LevelConfig config;
  final bool compact;

  const LevelBadgeWidget({
    super.key,
    required this.userPoints,
    this.config = const LevelConfig(),
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompact();
    }
    return _buildFull();
  }

  Widget _buildCompact() {
    final color = userPoints.levelColor(config);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(userPoints.levelIcon(config), size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            userPoints.levelTitle(config),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFull() {
    final color = userPoints.levelColor(config);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(userPoints.levelIcon(config), size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                userPoints.levelTitle(config),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 120,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: userPoints.progress(config)),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                backgroundColor: AppColors.disabledBg,
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        if (userPoints.pointsToNextLevel(config) > 0)
          Text(
            '${userPoints.pointsToNextLevel(config)} puan sonraki seviye',
            style: TextStyle(fontSize: 10, color: AppColors.subtitleText),
          ),
      ],
    );
  }
}
