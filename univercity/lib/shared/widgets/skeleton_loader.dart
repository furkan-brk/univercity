import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_spacing.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Nallagram-style shimmer skeleton loaders.
// Pulsing opacity driven by AnimationController — no external packages needed.
// Uses design system tokens for consistent colors and radii.
// ──────────────────────────────────────────────────────────────────────────────

/// Base pulsing box — grey rectangle that fades in/out (0.4 → 1.0, 900ms).
class SkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = AppRadius.xs,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ── Post card skeleton ────────────────────────────────────────────────────────
/// 450px tall, xl radius — mirrors PostCard dimensions.
class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: AppSpacing.xl,
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: const SkeletonBox(height: 450, radius: AppRadius.xl),
          ),
          // Fake author row at top
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              children: const [
                SkeletonBox(width: 44, height: 44, radius: 22),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 100, height: 12, radius: 6),
                      SizedBox(height: 6),
                      SkeletonBox(width: 60, height: 10, radius: 5),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Fake action bar at bottom
          Positioned(
            bottom: AppSpacing.xl,
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            child: Row(
              children: const [
                SkeletonBox(width: 72, height: 36, radius: 18),
                SizedBox(width: AppSpacing.md),
                SkeletonBox(width: 40, height: 36, radius: 18),
                Spacer(),
                SkeletonBox(width: 36, height: 36, radius: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── List tile skeleton ────────────────────────────────────────────────────────
/// 60px row — avatar circle + 2 text lines.
class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 10,
      ),
      child: Row(
        children: const [
          SkeletonBox(width: 48, height: 48, radius: 24),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 13, radius: 6),
                SizedBox(height: 6),
                SkeletonBox(width: 120, height: 10, radius: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Event card skeleton ───────────────────────────────────────────────────────
/// Image header + 3 text rows — mirrors EventCard.
class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SkeletonBox(height: 160, radius: AppRadius.md),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: 15, radius: 7),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(width: 180, height: 12, radius: 6),
          SizedBox(height: 6),
          SkeletonBox(width: 120, height: 10, radius: 5),
          SizedBox(height: 6),
          SkeletonBox(width: 100, height: 10, radius: 5),
        ],
      ),
    );
  }
}
