import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized gradient presets for UniApp.
/// Screens must use these instead of inline LinearGradient definitions.
abstract class AppGradients {
  // ── Stat card gradients ─────────────────────────────────────────────────
  /// Pink-red-orange: "New Followers" stat card, nav blog button.
  static const instagram = LinearGradient(
    colors: [Colors.pink, Colors.redAccent, Colors.orange],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  /// Purple-deepPurple-blue: "Unfollowed" stat card.
  static const purpleDark = LinearGradient(
    colors: [Colors.purple, Colors.deepPurple, Colors.blueAccent],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  /// Teal-blue-indigo: "Streak" gamification card.
  static const streak = LinearGradient(
    colors: [Color(0xFF0D9488), Color(0xFF0EA5E9), Color(0xFF6366F1)],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  /// Amber-red-orange: "Badges" gamification card.
  static const badges = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFFF97316)],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  // ── Leaderboard podium ─────────────────────────────────────────────────
  /// Dark gradient for the top-3 podium section on the leaderboard.
  static const darkPodium = LinearGradient(
    colors: [Color(0xFF111111), Color(0xFF1E1E1E), Color(0xFF2A2A2A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Post card overlays ──────────────────────────────────────────────────
  /// Bottom-to-top overlay for post cards (transparent → dark).
  static final postOverlay = LinearGradient(
    begin: FractionalOffset.bottomCenter,
    end: FractionalOffset.topCenter,
    colors: [
      Colors.grey.withValues(alpha: 0.0),
      Colors.black.withValues(alpha: 0.5),
    ],
  );

  // ── Story ring gradients ────────────────────────────────────────────────
  static const storyUnviewed = LinearGradient(
    colors: AppColors.storyUnviewed,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const storyViewed = LinearGradient(
    colors: AppColors.storyViewed,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── University card gradients ───────────────────────────────────────────
  /// 9 preset gradient pairs for university discovery cards.
  /// Use: `universityCards[id.hashCode.abs() % universityCards.length]`
  static const universityCards = <List<Color>>[
    [Color(0xFF667eea), Color(0xFF764ba2)],
    [Color(0xFFf093fb), Color(0xFFf5576c)],
    [Color(0xFF4facfe), Color(0xFF00f2fe)],
    [Color(0xFF43e97b), Color(0xFF38f9d7)],
    [Color(0xFFfa709a), Color(0xFFfee140)],
    [Color(0xFFa18cd1), Color(0xFFfbc2eb)],
    [Color(0xFF30cfd0), Color(0xFF330867)],
    [Color(0xFF0250c5), Color(0xFFd43f8d)],
    [Color(0xFFf83600), Color(0xFFf9d423)],
  ];

  /// Text post background colors (for grid tiles without images).
  static const textPostBackgrounds = <Color>[
    Color(0xFF667eea),
    Color(0xFFf093fb),
    Color(0xFF4facfe),
    Color(0xFF43e97b),
    Color(0xFFfa709a),
    Color(0xFF764ba2),
  ];

  /// Helper: create a LinearGradient from a university card color pair.
  static LinearGradient universityCard(List<Color> colors) {
    return LinearGradient(
      colors: colors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
