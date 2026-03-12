---
name: Common crash patterns in UniApp
description: Recurring crash-causing patterns found in Flutter codebase - null JSON casts, worker leaks, method name collisions
type: project
---

Systematic crash audit conducted on 2026-03-12 found these recurring patterns:

1. **Unsafe `as String` casts in fromJson**: All model files had `json['field'] as String` without null safety. Backend can return null for any field. Fixed across all models (Post, AppUser, AppNotification, Event, Story, Club, ChatConversation, ChatMessage, Badge, UserPoints, LeaderboardEntry).

2. **Unguarded `DateTime.parse` in fromJson**: All models called `DateTime.parse(json['created_at'] as String)` which crashes if `created_at` is null. Fixed with null check fallback to `DateTime.now()`.

3. **Worker leak in ExploreScreen**: `ever()` worker in `_ExploreState.initState()` was not stored or disposed, causing memory leak and potential post-dispose crashes.

4. **Method name collision**: `ActivityController.refresh()` shadowed `GetxController.refresh()`, causing the reactive framework's refresh mechanism to be overridden. Renamed to `refreshData()`.

5. **Unsafe `as String?` argument casting**: `CommentsPage` route in `app_pages.dart` used `Get.arguments as String?` which throws TypeError if arguments is non-null but not a String. Fixed with `is String` type check.

6. **Missing try/catch in toggleLike**: `FeedController.toggleLike` had no error handling - if the API threw a non-DioException, the app crashed. Fixed with optimistic UI + try/catch with rollback.

**Why:** These are the most common crash patterns in any Flutter+backend project where the backend contract is still evolving.

7. **RenderFlex overflow patterns (2026-03-12)**: Multiple screens had overflow-prone layouts:
   - `create_screen.dart`: Column with many cards not wrapped in SingleChildScrollView - overflows on small screens
   - `app_stat_card.dart`: Fixed `height: 101` too tight when icon variant used - changed to `minHeight` constraint
   - `explore_screen.dart` `_UniversityCard`: Row with city + domain text not wrapped in Flexible - overflows horizontally
   - `home_screen.dart` `_FeaturedBanner`: Fixed height 140 with Column content that can overflow - added clip + maxLines
   - `post_card.dart` `_UniBadge`: Text in Row without Flexible/overflow handling

**How to apply:** When adding new models or fromJson factories, always use `as String? ?? ''` for required String fields and null-check DateTime fields before parsing. Always dispose GetX workers. Never shadow GetxController lifecycle methods. For layouts: never use fixed height without clip or flexible constraints; always wrap Text in Flexible inside Row widgets; use SingleChildScrollView for non-scrollable Columns with many children.
