/// Standardized border-radius constants.
abstract class AppRadius {
  // ── Scale ─────────────────────────────────────────────────────────────────
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double full = 999.0; // Circular pills, avatar containers

  // ── Specific use-cases ────────────────────────────────────────────────────
  static const double chip = 20.0;
  static const double searchBar = 14.0;
  static const double dialog = 16.0;
  static const double bubble = 20.0; // Chat message bubbles
  static const double bubbleTail = 4.0; // Sharp corner on chat bubbles
  static const double avatar = 20.0; // Rounded square avatars (story widget)
  static const double button = 12.0; // Standard button border radius
  static const double input = 12.0; // Input field border radius
  static const double pill = 20.0; // Pill-shaped containers
}
