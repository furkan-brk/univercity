---
name: Nallagram UX Improvements (2026-03-12)
description: 5 high-impact Nallagram-style visual improvements applied across screens
type: project
---

All changes pass `flutter analyze --no-fatal-infos` (only pre-existing post_card warning remains).

**Why:** Screens outside PostCard/Activity/Create were plain Material Design (white bg, CircularProgressIndicator, flat ListTiles). Goal: visual consistency with Nallagram aesthetic.

## 1. Shared Skeleton Loader (`lib/shared/widgets/skeleton_loader.dart`) — NEW FILE
- `SkeletonBox`: pulsing AnimationController (0.4→1.0 opacity, 900ms pingPong)
- `PostCardSkeleton`: 450px tall with fake author row + action bar
- `ListTileSkeleton`: 48px avatar circle + 2 text rows
- `EventCardSkeleton`: 160px image header + 3 text rows

## 2. Feed Skeleton (`home_screen.dart`)
- Replaced `CircularProgressIndicator` initial loading with `ListView(3× PostCardSkeleton)` in both `_InUniversityFeed` and `_BetweenFeed`

## 3. Profile Header Redesign (`user_profile_screen.dart`)
- Replaced flat AppBar+header with `SliverAppBar(expandedHeight: 200)`
- Dark gradient background: `0xFF1A1A2E → 0xFF0F3460`
- Black→transparent overlay on top
- Avatar with pink→orange gradient ring (`Color(0xFF9B2282) → Color(0xFFEEA863)`)
- Follow button: gradient pill (pink→redAccent→orange when not following, grey when following)
- `HapticFeedback.lightImpact()` on follow toggle
- University badge: `Color(0xFF60A5FA)` with `Icons.school_rounded`
- Stats in subtle card containers (`Colors.grey.shade50` with border)
- Renamed `_Stat` → `_StatCard`

## 4. Event Detail Hero Card (`event_detail_screen.dart`)
- `expandedHeight: 220 → 260`
- `backgroundColor: Colors.white → Color(0xFF1A1A2E)` + `foregroundColor: white`
- Added title with `fontWeight: w800, letterSpacing: -0.5`
- `_buildGradientHeader()` colors: `0xFF667eea/0xFF764ba2` → `purple/deepPurple/blueAccent`
- FAB: replaced `FloatingActionButton.extended` with custom `GestureDetector + Container(gradient)` pill
- `HapticFeedback.mediumImpact()` on attendance toggle
- `_InfoRow` wrapped in `Container(color: Color(0xFF60A5FA).withValues(alpha:0.08))` background
- **Preserved:** google_maps_flutter integration (geocoding, map overlay)

## 5. Clubs Visual Upgrade (`clubs_screen.dart`)
- Skeleton: replaced `CircularProgressIndicator` with `4× ListTileSkeleton`
- Avatar: `Container(BoxShadow + border: 2px white)` wrapping `CircleAvatar`
- Avatar bg color: `_memberCountColor(count)` — gradient from grey (<10) to blue-500 (≥50)
- Member badge: `Color(0xFF4ADE80).withValues(alpha:0.15)` bg, `Color(0xFF16A34A)` text

## 6. Club Detail Upgrade (`club_detail_screen.dart`)
- Join/Leave button: gradient pill (pink→redAccent→orange for join, grey for leave)
- Avatar: pink→orange gradient ring (same as profile screen, story_widget pattern)
- `HapticFeedback.mediumImpact()` on join/leave
- `_MemberTile` redesigned: gradient ring avatar + role badge
  - admin/leader role: `Color(0xFFFBBF24)` amber-400
  - others: `Color(0xFF60A5FA)` blue-400

## 7. Haptic Feedback (Global)
- `comments_screen.dart` send button: `HapticFeedback.lightImpact()`
- `explore_screen.dart` category chip tap: `HapticFeedback.selectionClick()`
- `blog/widgets/ctag.dart` tag tap: `HapticFeedback.selectionClick()`
- Events `events_screen.dart`: skeleton added for loading state (3× EventCardSkeleton)

**How to apply:** When reviewing new screens, check if they follow these patterns: skeleton loaders instead of spinners, gradient buttons for primary CTAs, `Color(0xFF60A5FA)` for university accents, pink→orange gradient rings for avatars.
