---
name: UniApp Current Project State
description: Complete inventory of UniApp features, screens, and their implementation status as of 2026-03-12 after Sprint A
type: project
---

## UniApp Feature Inventory (C:/Projeler/Univercity/univercity/)

**Why:** Baseline snapshot to track what is complete vs placeholder, and what needs work next.
**How to apply:** Reference this before suggesting new work so we don't duplicate or overwrite existing screens.

### ALL FEATURES NOW FUNCTIONAL

**feed/** -- Dual-feed (InUni/Between), Nallagram PostCard, pagination, stories.
**profile/** -- Avatar, gamification, stats, edit, user profile, upload.
**clubs/** -- List, detail, create.
**events/** -- Scope chips, cards, attendance toggle, pagination, location picker.
**activity/** -- Gradient stat cards, suggestion list, mock fallback.
**gamification/** -- Leaderboard, badges, widgets.
**story/** -- Full viewer with PageView, progress bars.
**create/** -- Tweet + Photo composer, scope selector.
**blog/** -- Mock data, categories, featured/popular/latest sections, blog view screen.
**settings/** -- Full iOS-style settings.
**auth/** -- Full OTP flow.
**comments/** -- Controller + Service registered.
**chat/** -- Full UI: conversation list, search/filter, online indicators, unread badges, message bubbles, date separators, send. Mock data.
**explore/** -- Redesigned: trending grid, tab chips, university discovery cards, trending tags, combined search.

### DI (InitialBinding) -- All registered
Services: Auth, Post, User, Story, Club, Event, Gamification, Comment, Activity, Chat, Explore
Controllers: Auth, Feed, Profile, Story, Club, Event, Gamification, Activity, Comment, File, Chat, Explore

### REMAINING GAPS
1. Image upload (MinIO)
2. Story creation screen
3. Blog editor/creation
4. Dark mode
5. WebSocket real-time for chat
6. Saved posts screen
7. Push notifications
8. Follow/unfollow API integration
