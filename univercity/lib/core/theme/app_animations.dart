import 'package:flutter/material.dart';

/// Standardized animation duration and curve tokens.
abstract class AppAnimations {
  // ── Durations ─────────────────────────────────────────────────────────────
  /// Micro interactions: icon toggle, opacity fade.
  static const Duration fast = Duration(milliseconds: 150);

  /// Standard transitions: chip select, color change, container resize.
  static const Duration normal = Duration(milliseconds: 250);

  /// Page transitions, large layout shifts.
  static const Duration slow = Duration(milliseconds: 400);

  /// Bouncy effects: like heart pop, badge earn, story ring.
  static const Duration spring = Duration(milliseconds: 600);

  // ── Curves ────────────────────────────────────────────────────────────────
  /// Default easing for most transitions.
  static const Curve curve = Curves.easeInOut;

  /// Bouncy overshoot -- like button, achievement popup.
  static const Curve bounce = Curves.elasticOut;

  /// Sharp deceleration -- slide in, nav transitions.
  static const Curve sharp = Curves.easeOutCubic;
}
