import 'package:flutter/material.dart';

/// Standardized shadow / elevation tokens.
/// Use `AppShadows.sm`, `.md`, `.lg` instead of ad-hoc BoxShadow values.
abstract class AppShadows {
  /// No shadow.
  static const List<BoxShadow> none = [];

  /// Subtle -- cards, conversation tiles, tags.
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0A000000), // black 4%
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Medium -- elevated cards, search bars, modals.
  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x14000000), // black 8%
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Large -- PostCard, FABs, bottom sheets.
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x1F000000), // black 12%
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Colored shadow derived from a base color (gradient cards, etc.).
  static List<BoxShadow> colored(Color base) => [
        BoxShadow(
          color: base.withValues(alpha: 0.25),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  /// Story ring glow for unviewed stories.
  static List<BoxShadow> storyGlow(Color base) => [
        BoxShadow(
          color: base.withValues(alpha: 0.20),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];
}
