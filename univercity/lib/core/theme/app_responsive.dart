import 'package:flutter/material.dart';

/// Lightweight responsive utilities for UniApp.
///
/// Design baseline: **375dp** width (iPhone 13/14 standard).
/// Target range: 320dp (SE) → 428dp (Pro Max).
///
/// Usage:
/// ```dart
/// final r = AppResponsive.of(context);
/// SizedBox(height: r.hp(12));           // 12% of screen height
/// Text('Hi', style: style.copyWith(fontSize: r.sp(16)));
/// GridView(crossAxisCount: r.gridColumns(minExtent: 160));
/// ```
class AppResponsive {
  final double screenWidth;
  final double screenHeight;
  final double _scaleFactor;

  AppResponsive._({required this.screenWidth, required this.screenHeight})
      : _scaleFactor = screenWidth / _designWidth;

  /// Design baseline width (iPhone 13/14).
  static const double _designWidth = 375.0;

  /// Min width we support (iPhone SE / small Android).
  static const double minWidth = 320.0;

  /// Factory from BuildContext — preferred usage.
  static AppResponsive of(BuildContext context) {
    final mq = MediaQuery.of(context);
    return AppResponsive._(
      screenWidth: mq.size.width,
      screenHeight: mq.size.height,
    );
  }

  // ── Breakpoints ──────────────────────────────────────────────────────────

  /// Compact phone (iPhone SE, small Android) ≤ 360dp
  bool get isCompact => screenWidth <= 360;

  /// Standard phone 361–400dp
  bool get isStandard => screenWidth > 360 && screenWidth <= 400;

  /// Large phone (Pro Max, Plus) > 400dp
  bool get isLarge => screenWidth > 400;

  // ── Scaled values ────────────────────────────────────────────────────────

  /// Scale a pixel value relative to design width (375dp).
  /// Clamps to ±15% to prevent extreme results.
  double scale(double value) {
    return value * _scaleFactor.clamp(0.85, 1.15);
  }

  /// Scale font size. Uses a dampened factor (closer to 1.0) to keep
  /// text readable without huge jumps.
  double sp(double fontSize) {
    // Dampened: 50% of the raw scale deviation
    final dampened = 1.0 + (_scaleFactor - 1.0) * 0.5;
    return fontSize * dampened.clamp(0.9, 1.1);
  }

  /// Width percentage (0–100).
  double wp(double percent) => screenWidth * percent / 100;

  /// Height percentage (0–100).
  double hp(double percent) => screenHeight * percent / 100;

  // ── Layout helpers ───────────────────────────────────────────────────────

  /// Adaptive grid column count based on available width and min item extent.
  int gridColumns({double minExtent = 140}) {
    return (screenWidth / minExtent).floor().clamp(2, 6);
  }

  /// Screen-aware horizontal padding.
  /// Compact: 14, Standard: 16, Large: 20.
  double get screenPadding {
    if (isCompact) return 14.0;
    if (isLarge) return 20.0;
    return 16.0;
  }

  /// Horizontal EdgeInsets using [screenPadding].
  EdgeInsets get screenH => EdgeInsets.symmetric(horizontal: screenPadding);

  // ── Component sizes ──────────────────────────────────────────────────────

  /// Story row height — scales between 90–110.
  double get storyRowHeight => scale(100);

  /// Story avatar radius — scales between 28–34.
  double get storyAvatarRadius => scale(30);

  /// Featured banner height.
  double get bannerHeight => scale(140);

  /// Profile avatar radius.
  double get profileAvatarRadius => scale(48);

  /// Nav bar icon size.
  double get navIconSize => scale(24);

  /// Standard card padding.
  double get cardPadding => scale(16);
}
