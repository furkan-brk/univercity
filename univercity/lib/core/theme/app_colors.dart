import 'package:flutter/material.dart';

/// Centralized color tokens for UniApp.
/// Every screen must reference these instead of hardcoded Color values.
abstract class AppColors {
  // ── Brand ───────────────────────────────────────────────────────────────
  static const primary = Color(0xFFE91E63); // Pink accent
  static const primaryLight = Color(0xFFF8BBD0);
  static const primaryDark = Color(0xFFC2185B); // Pressed state

  // ── Secondary ─────────────────────────────────────────────────────────
  static const secondary = Color(0xFF1A1A2E); // Dark navy -- sender bubbles, selected drawer
  static const secondaryLight = Color(0xFF2D2D44); // Hover/pressed variant

  // ── Accent ────────────────────────────────────────────────────────────
  static const accent = Color(0xFF6C63FF); // University/edu badge, links
  static const accentLight = Color(0xFFEDE7F6); // Accent background tint

  // ── Text ──────────────────────────────────────────────────────────────
  static const darkText = Color(0xFF1A1A2E); // Headings, AppBar titles
  static const bodyText = Colors.black87;
  static const textPrimary = Color(0xFF1A1A2E); // Alias for darkText
  static const textSecondary = Color(0xFF6B7280); // Subtitles, metadata
  static const textTertiary = Color(0xFF9CA3AF); // Placeholders, hints
  static const textOnPrimary = Color(0xFFFFFFFF); // On primary/accent buttons
  static const textOnDark = Color(0xFFFFFFFF); // On dark surfaces
  static const textOnDarkMuted = Color(0xB3FFFFFF); // 70% white

  // ── Surfaces ──────────────────────────────────────────────────────────
  static const scaffoldBg = Color(0xFFF5F5F5); // Grey background (nav, etc.)
  static const cardBg = Colors.white;
  static const surfaceElevated = Color(0xFFFFFFFF); // Cards, bubbles, modals
  static const surfaceDim = Color(0xFFFAFAFA); // Slightly tinted surface
  static const inputFill = Color(0xFFF3F3F3); // Search bar, chip unselected bg
  static const sectionBg = Color(0xFFF8F9FA); // Settings page bg

  // ── Borders ───────────────────────────────────────────────────────────
  static const cardBorder = Color(0xFFE5E7EB); // grey.shade200 equivalent
  static const borderLight = Color(0xFFE5E7EB);
  static const borderMedium = Color(0xFFD1D5DB); // Focused inputs
  static const divider = Color(0xFFEEEEEE);

  // ── Status / Accents ──────────────────────────────────────────────────
  static const followBlue = Color(0xFF448AFF); // blueAccent equivalent
  static const unreadBadge = Color(0xFF448AFF);
  static const online = Color(0xFF22C55E); // Online indicator
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFBBF24);
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEE2E2);

  // ── Avatar fallback ───────────────────────────────────────────────────
  static const avatarFallbackBg = Color(0xFFEF9A9A); // Colors.red.shade200

  // ── Shimmer / Skeleton ────────────────────────────────────────────────
  static const shimmerBase = Color(0xFFEEEEEE);
  static const shimmerHighlight = Color(0xFFF5F5F5);

  // ── Basics ───────────────────────────────────────────────────────────
  static const white = Colors.white;
  static const black = Colors.black;

  // ── Auth screens ────────────────────────────────────────────────────
  static const authBg = Color(0xFF1A1A2E);
  static const authTextPrimary = Colors.white;
  static const authTextSecondary = Color(0xB3FFFFFF); // 70% white

  // ── Grey palette aliases ────────────────────────────────────────────
  static const subtitleText = Color(0xFF9E9E9E); // grey.shade500
  static const hintText = Color(0xFFBDBDBD); // grey.shade400
  static const iconDefault = Color(0xFF757575); // grey.shade600
  static const iconLight = Color(0xFFE0E0E0); // grey.shade300
  static const disabledBg = Color(0xFFE0E0E0); // grey.shade300

  // ── Warning ─────────────────────────────────────────────────────────
  static const warningLight = Color(0xFFFEF3C7);
  static const warningBorder = Color(0xFFF59E0B);

  // ── University ──────────────────────────────────────────────────────
  static const universityBlue = Color(0xFF1565C0); // blue.shade700
  static const universityBlueBg = Color(0xFFBBDEFB); // blue.shade100
  static const universityBadgeBg = Color(0xFF6C63FF); // accent on compact badges
  static const universityBadgeLight = Color(0xFFE8EAF6); // light bg for normal badges
  static const universityText = Color(0xFF1E88E5); // blue.shade600
  static const universityAccent = Color(0xFF42A5F5); // blue.shade400
  static const verified = Color(0xFF4CAF50); // green

  // ── Chat ─────────────────────────────────────────────────────────────
  static const chatBubbleMine = Color(0xFFFF5252); // redAccent
  static const chatBubbleOther = Colors.white;
  static const chatBg = Color(0xFFF8F9FA);

  // ── On-surface ──────────────────────────────────────────────────────
  static const onPrimary = Colors.white;
  static const onDark = Colors.white;

  // ── Shadow ──────────────────────────────────────────────────────────
  static const shadowLight = Color(0x0D000000); // black 5% opacity

  // ── Glass / Overlay ────────────────────────────────────────────────────
  static const glassWhite = Color(0x4DFFFFFF); // white @ 0.3 alpha
  static const glassWhiteLight = Color(0x33FFFFFF); // white @ 0.2 alpha
  static const overlayDark = Color(0x80000000); // black @ 0.5

  // ── Gamification / Rank ───────────────────────────────────────────────
  static const rankGoldBg = Color(0xFFFFE0B2); // orange.shade100
  static const rankGoldText = Color(0xFFE65100); // orange.shade700
  static const bronzeMedal = Color(0xFFCD7F32); // 3rd place podium
  static const trendingOrange = Color(0xFFFF9800); // trending fire icon
  static const trendingGreen = Color(0xFF4CAF50); // trending up icon

  // ── Notification avatar colors ────────────────────────────────────────
  static const notifLike = Color(0xFFEF9A9A); // red.shade200
  static const notifComment = Color(0xFF90CAF9); // blue.shade200
  static const notifFollow = Color(0xFFA5D6A7); // green.shade200
  static const notifMention = Color(0xFFFFCC80); // orange.shade200
  static const notifEvent = Color(0xFFCE93D8); // purple.shade200

  // ── Nallagram gradient presets ────────────────────────────────────────
  static const instagramGradient = [Colors.pink, Colors.redAccent, Colors.orange];
  static const purpleGradient = [Colors.purple, Colors.deepPurple, Colors.blueAccent];
  static const storyUnviewed = [Color(0xFF9B2282), Color(0xFFEEA863)];
  static const storyViewed = [Color(0xFFD1D5DB), Color(0xFF9CA3AF)];
}
