import 'package:flutter/material.dart';
import 'package:unipp/features/gamification/models/gamification_model.dart';

class PointsCardWidget extends StatelessWidget {
  final UserPoints userPoints;

  const PointsCardWidget({super.key, required this.userPoints});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            userPoints.levelColor.withValues(alpha: 0.1),
            userPoints.levelColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: userPoints.levelColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                color: userPoints.levelColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  userPoints.levelIcon,
                  color: userPoints.levelColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userPoints.levelTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: userPoints.levelColor,
                      ),
                    ),
                    Text(
                      '${userPoints.totalPoints} puan',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: userPoints.levelColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${userPoints.totalPoints}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: userPoints.progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(userPoints.levelColor),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (userPoints.pointsToNextLevel > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sonraki: ${userPoints.nextLevelTitle}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
                Text(
                  '${userPoints.pointsToNextLevel} puan kaldi',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            )
          else
            Text(
              'Maksimum seviye!',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: userPoints.levelColor,
              ),
            ),
        ],
      ),
    );
  }
}
