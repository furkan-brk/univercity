import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized text style tokens for UniApp.
/// Screens should use these or derive from them with `.copyWith()`.
abstract class AppTextStyles {
  static const _fontFamily = 'Metropolis';

  // ═══════════════════════════════════════════════════════════════════════════
  // HEADING HIERARCHY
  // ═══════════════════════════════════════════════════════════════════════════

  static const h1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
    letterSpacing: -0.5,
  );

  static const h2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
    letterSpacing: -0.5,
  );

  static const h3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  static const h4 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  static const h5 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
  );

  static const h6 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // BODY TEXT
  // ═══════════════════════════════════════════════════════════════════════════

  static const bodyLg = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.bodyText,
    height: 1.5,
  );

  static const bodyMd = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.bodyText,
    height: 1.5,
  );

  static const bodySm = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.bodyText,
    height: 1.4,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // SCREEN & SECTION
  // ═══════════════════════════════════════════════════════════════════════════

  /// Screen titles (AppBar).
  static const screenTitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
  );

  /// Section headers inside screens.
  static const sectionHeader = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // CARD
  // ═══════════════════════════════════════════════════════════════════════════

  static const cardTitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  static final cardSubtitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // SPECIALIZED
  // ═══════════════════════════════════════════════════════════════════════════

  /// Post author, profile username.
  static const username = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  /// Relative time displays.
  static final timestamp = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// University badge, section label pill text.
  static const badge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 9,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  /// Image captions, helper text.
  static final caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// Section labels like "BOLUM".
  static final overline = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textTertiary,
    letterSpacing: 1.2,
  );

  /// Username under story circle.
  static const storyLabel = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  /// Chat message body.
  static const bubbleText = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  /// Chat timestamp.
  static const bubbleTime = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
  );

  /// Profile stat values (18sp bold).
  static const countBold = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  /// Profile stat labels.
  static final countLabel = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // METADATA & SMALL
  // ═══════════════════════════════════════════════════════════════════════════

  /// Small metadata (timestamps, counts).
  static final meta = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  /// Chip label.
  static const chipLabel = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // STATES
  // ═══════════════════════════════════════════════════════════════════════════

  /// Empty state title.
  static const emptyTitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  /// Empty state subtitle.
  static final emptySubtitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    color: AppColors.textTertiary,
  );

  /// Search hint.
  static final searchHint = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    color: AppColors.textTertiary,
  );

  /// Button label.
  static const buttonLabel = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // AUTH
  // ═══════════════════════════════════════════════════════════════════════════

  /// Auth hero text (welcome screen large title).
  static const authHero = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 46,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  /// Auth heading (screen titles inside auth flow).
  static const authHeading = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  /// Auth body text.
  static const authBody = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // NAVIGATION
  // ═══════════════════════════════════════════════════════════════════════════

  /// Nav bar title / app bar brand.
  static const navTitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // EXTRA BODY / SMALL
  // ═══════════════════════════════════════════════════════════════════════════

  /// Standard body (14sp regular).
  static const body = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  /// Small label (11sp semibold).
  static const smallLabel = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // POST-SPECIFIC
  // ═══════════════════════════════════════════════════════════════════════════

  /// Post body text (text-only posts).
  static const postBody = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: AppColors.bodyText,
  );

  /// Post author name (on dark overlay).
  static const postAuthor = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  /// Post timestamp (on dark overlay).
  static const postTime = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    color: AppColors.textOnDarkMuted,
  );

  /// Post location text (on dark overlay).
  static const postLocation = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    color: AppColors.textOnDarkMuted,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // STAT CARDS (gradient cards on dark bg)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Stat card title (e.g., "Yeni Takipci").
  static const statCardTitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  /// Stat card subtitle (e.g., "Son 7 gun").
  static const statCardSubtitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    color: AppColors.textOnDarkMuted,
  );

  /// Stat card value (big number).
  static const statCardValue = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  /// Stat card small value (in gamification rows).
  static const statCardValueSm = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // GRID & COMPACT
  // ═══════════════════════════════════════════════════════════════════════════

  /// Grid tile text (small, on colored bg).
  static const gridText = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.3,
  );

  /// Grid overlay count (like count on image).
  static const gridOverlay = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  /// University label in user tiles / badges.
  static final universityLabel = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    color: AppColors.universityText,
  );

  /// Follow button text.
  static const followButton = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  /// Notification actor name (bold).
  static const notifActor = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: AppColors.bodyText,
  );

  /// Notification body text.
  static final notifBody = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  /// Tag name in trending strips.
  static const tagName = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.bodyText,
  );

  /// Rank number in tag list.
  static const rankNumber = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w800,
  );
}
