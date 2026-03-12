---
name: UI Consistency Overhaul Plan
description: 6-phase plan to fix color/typography/widget inconsistencies across 49 dart files, 232 hardcoded colors, 290 inline font declarations
type: project
---

## UI Consistency Overhaul (Created 2026-03-12)

**Why:** UI Designer audit found 232 hardcoded Color(0x..) instances, 464 Colors.* usages, 290 inline fontFamily declarations, 44 scattered LinearGradients across 49 files. Only 3 of 49 feature files import AppColors. Shared widgets (AppChip, AppEmptyState, AppAvatar, AppSearchBar) exist but are used in only 3 screens.

**How to apply:** Execute phases sequentially -- each phase depends on the previous. Phase 1 (tokens) unblocks everything. Phases 2+3 can run in parallel. Phase 4 needs both 2+3. Phase 6 is final audit.

### Dependency Graph
```
Phase 1 (Tokens) ──┬──► Phase 2 (Shared Widgets) ──┐
                   │                                 ├──► Phase 4 (Replace Duplicates) ──┐
                   └──► Phase 3 (Migrate Screens) ──┤                                    ├──► Phase 6 (Audit)
                                                     └──► Phase 5 (Accessibility) ───────┘
```

### Files to CREATE (Phase 1+2)
- `core/theme/app_spacing.dart`
- `core/theme/app_gradients.dart`
- `core/theme/app_shadows.dart`
- `core/theme/app_theme.dart`
- `shared/widgets/app_gradient_button.dart`
- `shared/widgets/app_stat_card.dart`
- `shared/widgets/app_user_tile.dart`
- `shared/widgets/app_network_image.dart`
- `shared/widgets/app_section_header.dart`
- `shared/widgets/app_loading_state.dart`

### Files to EXTEND (Phase 1)
- `core/theme/app_colors.dart` -- add secondaryText, hint, disabledIcon, onPrimary, overlay
- `core/theme/app_text_styles.dart` -- add body, bodyBold, caption, overline, h1, h2, h3

### Worst Offender Screens (Phase 3 Tier 1)
1. explore_screen.dart -- 71 violations
2. activity_screen.dart -- 54 violations
3. create_screen.dart -- 60+ violations
4. blog_view_screen.dart -- 36+ violations
5. leaderboard_screen.dart -- 32 violations
6. badges_screen.dart -- 28 violations
7. badge_showcase_widget.dart -- 23 violations

### Key Metrics
- Total dart files: 113
- Files needing migration: 49
- Current AppColors adoption: 10 files (20%)
- Current AppTextStyles adoption: 7 files (14%)
- Current shared widget adoption: 3 files (6%)
- Target: 100% across all metrics
