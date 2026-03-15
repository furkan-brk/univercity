---
name: Sprint Final UX Audit (2026-03-13)
description: Comprehensive audit after major sprint -- 38 issues (3 Critical, 19 Medium, 16 Low) across auth flow, logout, loading, Turkish strings, dialogs, navigation
type: project
---

## Sprint Final Audit Results: 38 total issues

**Why:** Large sprint touched auth state machine, logout flow, shared widgets, Turkish strings, error handling, colors, and navigation. Need to verify all changes are consistent before shipping.

**How to apply:** These findings are the current outstanding UX debt. Prioritize Critical items (Turkish strings in event_detail_screen, club_detail_screen) first, then Medium items (AppConfirmDialog adoption, raw CircularProgressIndicator replacement, AppBackButton on UniversityLinkScreen).

### Key patterns established this sprint:
- Auth state machine with `ever(authState)` is the canonical navigation pattern
- `AppLoadingIndicator` is the standard -- but only adopted in 2/~10 eligible screens
- `AppErrorWidget` exists but only used in 1 screen; `AppEmptyState` with error icon used everywhere else
- `AppConfirmDialog` was created but has ZERO callers -- dead code
- Logout dialogs are manually duplicated in hamburger_menu.dart and settings_screen.dart
- `showDialog()` still used in 3 files instead of `Get.dialog()`
- Turkish character issues remain in event_detail_screen.dart (months, weekdays) and club_detail_screen.dart, comments_screen.dart

### Top 5 fixes:
1. Turkish strings in event_detail_screen.dart (Critical)
2. Adopt AppConfirmDialog for logout dialogs (Medium, kills 60+ LOC duplication)
3. Replace raw CircularProgressIndicator in 4 detail screens (Medium)
4. Fix event_detail_screen.dart null-event fallback to use AppEmptyState (Medium)
5. Remove non-functional AppBackButton from UniversityLinkScreen (Medium)
