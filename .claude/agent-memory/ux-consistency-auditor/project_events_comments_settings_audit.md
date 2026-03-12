---
name: Events, Comments, Settings Screens Audit (2026-03-12)
description: UX audit findings for events_screen, event_detail_screen, comments_screen, settings_screen against clubs/activity reference screens
type: project
---

Key findings from audit of newly implemented screens:

**events_screen.dart**: Solid consistency. Metropolis font, elevation:0, gray border cards, blueAccent, Turkish text. Two issues: scope filter chip labels missing diacritics ("Universitede" vs "Üniversitede"), empty state has no retry button (reference pattern in clubs_screen has one). GestureDetector used for attend button inside card instead of InkWell — tap target not 48dp guaranteed.

**event_detail_screen.dart**: StatefulWidget used unnecessarily (state is all in GetX controller). Nested Scaffold inside Obx loading state — renders a Scaffold inside a Scaffold, which is a layout bug. SliverAppBar foregroundColor is white when expanded but becomes invisible against white background on collapse — back button unreadable. _formatDate and _formatTime are duplicated from events_screen rather than shared utilities.

**comments_screen.dart**: Manual dependency registration inside build() (Get.lazyPut inside StatelessWidget.build) — violates GetX binding pattern, will re-register on every rebuild. TextEditingController created inside build() — will be recreated on every rebuild causing cursor/text loss. Uses Navigator.pop() instead of Get.back() in bottom sheet (two navigation systems mixed). Error state missing entirely — only loading and empty states handled.

**settings_screen.dart**: Background color is `Color(0xFFF7F7F7)` (off-white/gray) while all other screens use `Colors.white` — breaks visual consistency. AppBar title fontWeight is w700 vs w800 used in events/clubs screens. Toggle state (_pushNotifications, _emailNotifications, _privateAccount) is local StatefulWidget setState — not persisted to any store or controller. Logout dialog uses Get.dialog but cancel uses Get.back while bottom sheet in comments uses Navigator.pop — mixed navigation APIs.

**Reference screens**: clubs_screen missing Metropolis fontFamily on card text (uses default font). activity_screen catches Get.find exception with try/catch instead of binding — acceptable pattern but worth standardizing.

**Why:** These issues were found during the 2026-03-12 UX consistency audit pass of newly implemented feature screens.

**How to apply:** When reviewing future screens, specifically check: (1) TextEditingController lifecycle, (2) GetX binding vs manual lazyPut in build(), (3) Scaffold nesting in Obx, (4) Navigator.pop vs Get.back consistency, (5) background color is always Colors.white.
