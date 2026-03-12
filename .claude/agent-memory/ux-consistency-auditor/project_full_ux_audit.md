---
name: Full UX Consistency Audit (2026-03-12)
description: Comprehensive audit of all 37+ screens across 10 UX areas — 66 issues found (31 HIGH, 28 MEDIUM, 7 LOW)
type: project
---

## Full UX Consistency Audit — 66 Issues Across 10 Areas

**Why:** User requested comprehensive cross-screen audit after rapid screen creation. Many screens were built by different patterns without cross-referencing shared widgets or tokens.

**How to apply:** Use this as the master checklist when fixing inconsistencies. Prioritize the Top 5 fixes below.

### Top 5 Highest-Impact Fixes
1. ActivityScreen `_StatCard` with `Card(elevation: 30)` — replace with shared `AppStatCard`
2. Back button icon inconsistency across 7 screens (CupertinoIcons.back vs Icons.arrow_back vs default) — create shared `AppBackButton`
3. Form input fill/focus color divergence (3 fills: surfaceDim/sectionBg/inputFill, 2 focus: followBlue/primary) — standardize on `inputFill` + `primary`
4. `AppEmptyState` not adopted in 5+ screens (ChatDetail, NewMessage, EventDetail, Leaderboard, Badges)
5. AppBar title style divergence (screenTitle vs h3 vs h4 vs navTitle vs h5) — standardize on `screenTitle`

### Critical Patterns Identified
- **Scaffold backgrounds**: 5+ different tokens used, 3 resolve to same #FFFFFF. Need documented rule.
- **Bottom sheet radius**: Varies between chip(20), lg(24), md(16). Standardize on lg(24).
- **Shared widget non-adoption**: AppStatCard, AppFollowButton, AppSectionHeader, AppUniversityBadge, AppChip all have screens using local alternatives.
- **Loading states**: Gamification uses external `shimmer` package instead of project's `SkeletonLoader`. Profile screens have no skeleton at all.
- **Navigation mix**: SearchBox uses Navigator.push, HamburgerMenu mixes Navigator.pop with Get.toNamed.
- **Snackbar**: 8+ screens use inline Get.snackbar instead of shared AppSnackbar.
- **PostDetailScreen**: Uses raw `Colors.white`/`Colors.black` bypassing entire token system.

### Recommended New Shared Widgets
- `AppBackButton` — consistent back icon + Get.back()
- `AppBottomSheet` — helper wrapping showModalBottomSheet with lg radius, cardBorder handle, white bg
- `AppFormField` — wraps TextFormField with inputFill, AppRadius.input, primary focused border
- `ProfileSkeleton` — skeleton loader for profile screens
