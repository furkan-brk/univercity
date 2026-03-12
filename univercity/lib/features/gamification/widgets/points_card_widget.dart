import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

class PointsCardWidget extends StatelessWidget {
  final UserPoints userPoints;
  final LevelConfig config;

  const PointsCardWidget({
    super.key,
    required this.userPoints,
    this.config = const LevelConfig(),
  });

  @override
  Widget build(BuildContext context) {
    final color = userPoints.levelColor(config);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.1),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  userPoints.levelIcon(config),
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userPoints.levelTitle(config),
                      style: AppTextStyles.h5.copyWith(color: color),
                    ),
                    Text(
                      '${userPoints.totalPoints} puan',
                      style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.iconDefault),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${userPoints.totalPoints}',
                  style: AppTextStyles.h5.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: userPoints.progress(config)),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                backgroundColor: AppColors.disabledBg,
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (userPoints.pointsToNextLevel(config) > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sonraki: ${userPoints.nextLevelTitle(config)}',
                  style: AppTextStyles.smallLabel.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtitleText,
                  ),
                ),
                Text(
                  '${userPoints.pointsToNextLevel(config)} puan kaldı',
                  style: AppTextStyles.smallLabel.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtitleText,
                  ),
                ),
              ],
            )
          else
            Text(
              'Maksimum seviye!',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}
