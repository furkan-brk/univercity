import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';

/// Redesigned tag widget — pill-shaped with gradient background,
/// category icon, colored shadow, and tap feedback.
class CTag extends StatelessWidget {
  final String tag;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const CTag({
    super.key,
    required this.tag,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        if (onTap != null) {
          onTap!();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '$tag icerikleri yaklasimda',
                style: AppTextStyles.body,
              ),
              duration: const Duration(milliseconds: 800),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.full),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.85),
              color,
            ],
          ),
          boxShadow: AppShadows.colored(color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppColors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                tag,
                style: AppTextStyles.chipLabel.copyWith(
                  color: AppColors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Legacy wrapper — keeps old tagBuild calls working during migration.
Widget tagBuild(String tag, Color color, BuildContext context) {
  return CTag(
    tag: tag,
    color: color,
    icon: _iconForTag(tag),
  );
}

IconData _iconForTag(String tag) {
  switch (tag.toLowerCase()) {
    case 'yazilim':
      return Icons.code_rounded;
    case 'seyahat':
      return Icons.flight_rounded;
    case 'flutter':
      return Icons.flutter_dash;
    case 'tasarim':
      return Icons.palette_rounded;
    case 'sanat':
      return Icons.brush_rounded;
    case 'kariyer':
      return Icons.trending_up_rounded;
    case 'teknoloji':
      return Icons.memory_rounded;
    case 'bilim':
      return Icons.science_rounded;
    default:
      return Icons.explore_rounded;
  }
}
