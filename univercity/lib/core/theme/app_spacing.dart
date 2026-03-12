import 'package:flutter/material.dart';

/// Standardized spacing constants on a 4px grid.
/// Use these instead of arbitrary padding/margin values.
abstract class AppSpacing {
  // ── Scale ─────────────────────────────────────────────────────────────────
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  // ── Screen-level ──────────────────────────────────────────────────────────
  static const double screenHorizontal = 16.0;
  static const double screenVertical = 12.0;
  static const double cardPadding = 16.0;
  static const double sectionGap = 24.0;
  static const double gridGap = 2.0;

  // ── Common EdgeInsets ────────────────────────────────────────────────────
  /// Standard horizontal screen padding (16px each side).
  static const screenH = EdgeInsets.symmetric(horizontal: lg);

  /// Standard screen padding all sides.
  static const screenAll = EdgeInsets.all(lg);

  /// Post card outer margin.
  static const cardOuter = EdgeInsets.only(left: 10, right: 10, bottom: 20);

  /// Section header padding.
  static const sectionHeaderPad = EdgeInsets.fromLTRB(lg, lg, lg, sm);

  /// List item padding.
  static const listItemPad = EdgeInsets.symmetric(horizontal: lg, vertical: md);

  /// Chip list horizontal padding.
  static const chipListPad = EdgeInsets.symmetric(horizontal: lg);

  // ── SizedBox shortcuts ──────────────────────────────────────────────────
  static const vXxs = SizedBox(height: xxs);
  static const vXs = SizedBox(height: xs);
  static const vSm = SizedBox(height: sm);
  static const vMd = SizedBox(height: md);
  static const vLg = SizedBox(height: lg);
  static const vXl = SizedBox(height: xl);
  static const vXxl = SizedBox(height: xxl);
  static const vXxxl = SizedBox(height: xxxl);

  static const hXxs = SizedBox(width: xxs);
  static const hXs = SizedBox(width: xs);
  static const hSm = SizedBox(width: sm);
  static const hMd = SizedBox(width: md);
  static const hLg = SizedBox(width: lg);
  static const hXl = SizedBox(width: xl);
}
