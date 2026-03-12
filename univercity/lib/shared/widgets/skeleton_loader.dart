import 'package:flutter/material.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_spacing.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Nallagram-style shimmer skeleton loaders.
// Pulsing opacity driven by AnimationController — no external packages needed.
// Uses design system tokens and AppResponsive for consistent responsive sizing.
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
/// Responsive post card skeleton — height scales with screen via [AppResponsive].
class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: r.screenPadding,
        right: r.screenPadding,
        bottom: r.scale(AppSpacing.xl),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: SkeletonBox(height: r.scale(450), radius: AppRadius.xl),
          ),
          // Fake author row at top
          Positioned(
            top: r.scale(14),
            left: r.scale(14),
            right: r.scale(14),
            child: Row(
              children: [
                SkeletonBox(
                  width: r.scale(44),
                  height: r.scale(44),
                  radius: r.scale(22),
                ),
                SizedBox(width: r.scale(AppSpacing.md)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(
                        width: r.scale(100),
                        height: r.scale(12),
                        radius: r.scale(6),
                      ),
                      SizedBox(height: r.scale(6)),
                      SkeletonBox(
                        width: r.scale(60),
                        height: r.scale(10),
                        radius: r.scale(5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Fake action bar at bottom
          Positioned(
            bottom: r.scale(AppSpacing.xl),
            left: r.scale(AppSpacing.xl),
            right: r.scale(AppSpacing.xl),
            child: Row(
              children: [
                SkeletonBox(
                  width: r.scale(72),
                  height: r.scale(36),
                  radius: r.scale(18),
                ),
                SizedBox(width: r.scale(AppSpacing.md)),
                SkeletonBox(
                  width: r.scale(40),
                  height: r.scale(36),
                  radius: r.scale(18),
                ),
                const Spacer(),
                SkeletonBox(
                  width: r.scale(36),
                  height: r.scale(36),
                  radius: r.scale(18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── List tile skeleton ────────────────────────────────────────────────────────
/// Responsive list tile skeleton — avatar and text sizes scale with screen.
class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.screenPadding,
        vertical: r.scale(10),
      ),
      child: Row(
        children: [
          SkeletonBox(
            width: r.scale(48),
            height: r.scale(48),
            radius: r.scale(24),
          ),
          SizedBox(width: r.scale(AppSpacing.md)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: r.scale(13), radius: r.scale(6)),
                SizedBox(height: r.scale(6)),
                SkeletonBox(
                  width: r.scale(120),
                  height: r.scale(10),
                  radius: r.scale(5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Event card skeleton ───────────────────────────────────────────────────────
/// Responsive event card skeleton — image and text sizes scale with screen.
class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: r.screenPadding,
        right: r.screenPadding,
        bottom: r.scale(AppSpacing.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: r.scale(160), radius: AppRadius.md),
          SizedBox(height: r.scale(AppSpacing.md)),
          SkeletonBox(height: r.scale(15), radius: r.scale(7)),
          SizedBox(height: r.scale(AppSpacing.sm)),
          SkeletonBox(
            width: r.scale(180),
            height: r.scale(12),
            radius: r.scale(6),
          ),
          SizedBox(height: r.scale(6)),
          SkeletonBox(
            width: r.scale(120),
            height: r.scale(10),
            radius: r.scale(5),
          ),
          SizedBox(height: r.scale(6)),
          SkeletonBox(
            width: r.scale(100),
            height: r.scale(10),
            radius: r.scale(5),
          ),
        ],
      ),
    );
  }
}
