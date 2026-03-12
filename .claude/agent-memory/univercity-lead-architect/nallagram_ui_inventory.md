---
name: Nallagram UI Inventory
description: Complete list of Nallagram screens/widgets with UI patterns worth adapting to UniApp
type: project
---

## Nallagram UI Reference (C:/Projeler/Nallagram/)

**Why:** Nallagram is the upstream UI reference. We only take the visual layer, never Firebase/backend.
**How to apply:** When building or upgrading a UniApp screen, check Nallagram's version first for UI patterns.

### SCREENS

**auth/**
- `welcome_screen.dart` — Hero tag 'logo', app name text
- `login_screen.dart` — ModalProgressHUD wrapper, Billabong font logo (70px), gradient buttons (pink-red-orange, purple-deepPurple-blue), email+password TextFields with grey.shade100 fill + rounded corners. Error message display.
- `register_screen.dart` — exists (not read)

**feed/**
- `home_screen.dart` — ListView.builder with index 0 = _StoryRow. Infinite scroll (loads more near end). RefreshIndicator.
- `post_card.dart` — VISUAL HIGHLIGHT: 450px tall rounded card (radius 32), full-bleed image, gradient overlay, author info as ListTile on top with white text, bottom action row (like blur pill + comment icon + bookmark). BackdropFilter blur on like button. Double-tap to like. Animated like container (red/grey). Very Instagram-like "card" layout.

**feed/widgets/**
- `story_widget.dart` (StoryWid) — 60x60 rounded square (radius 20), purple-orange gradient border ring, white inner padding, CachedNetworkImage or asset or initial letter. Name below in Metropolis 11px bold.

**explore/**
- `explore_screen.dart` — Search bar + horizontal tag chips (color-coded categories: Travel/Tech/Flutter/Design/etc.) + search results list. ExploreController with `isSearching` + `searchResults`.

**profile/**
- `profile_screen.dart` — 80x80 rounded rect avatar (radius 25, red.shade100 bg), stats row (Posts|Followers|Following) with ellipsis separators, display name uppercase, bio, Edit Profile + Settings buttons side by side, 3-column post grid with rounded containers.
- `user_profile_screen.dart` — Same avatar pattern + stats, Follow button (blueAccent), loads via UserService.getByUsername().
- `edit_profile_screen.dart` — exists (not read)

**chat/**
- `chat_home_screen.dart` — AppBar with video_camera + paperplane actions linking to calls/newMessage. Empty state with large commentDots icon. "Real-time messaging coming soon" placeholder.
- `calls_screen.dart` — Simple "coming soon" scaffold.
- `new_message_screen.dart` — exists (not read)

**story/**
- `story_screen.dart` — Uses story_view package. StoryView widget with StoryItem.text items. onComplete and onVerticalSwipeComplete (swipe down = back).

**blog/**
- `blog_home_screen.dart` — Featured + Popular + Latest sections + Discover tag grid (3 columns, colored tags).
- `blog_view_screen.dart` — exists (not read)
- widgets: `blog_element.dart`, `ctag.dart`, `featured_blog.dart`

**activity/**
- `activity_screen.dart` — Two stat cards (New Followers pink gradient, Unfollowed purple gradient) with rounded corners + elevation shadow. Follow suggestions list with CircleAvatar + userPlus icon.

**create/**
- `create_screen.dart` — Two gradient buttons (Gallery / Camera). _PostComposer: 200x200 image preview (rounded 32), caption TextField, location TextField, Share button.

**settings/**
- `settings_screen.dart` — ListView with Account/Notifications/Privacy/Help + Divider + Logout (red).

**comments/**
- `comments_screen.dart` — exists (not read)

### NAVIGATION (nav.dart)
Uses CurvedNavigationBar (curved_navigation_bar package): bg grey.shade200, active button bg redAccent.shade100, color white.
AppBar shows app name + blog gradient icon + chat paperPlane.
5 items: home/search/create/heart/person

### KEY NALLAGRAM UI PATTERNS
1. **Gradient buttons**: pink→redAccent→orange or purple→deepPurple→blueAccent, borderRadius 20
2. **Metropolis font** throughout (weight 100/400/700)
3. **Rounded rect avatars**: radius 25 (not circles)
4. **Post card**: 450px full-height card, image behind gradient overlay, frosted glass actions
5. **Story ring**: gradient border (purple-to-orange), rounded square not circle
6. **Stat cards on Activity**: gradient cards with elevation shadow (pink/purple)
7. **Colors**: redAccent as primary accent throughout
8. **CurvedNavigationBar**: used in Nallagram nav (not in UniApp)
9. **ModalProgressHUD**: loading overlay on auth screens

### WHAT NALLAGRAM HAS THAT UNIAPP LACKS
- Rounded rect avatars (UniApp uses CircleAvatar)
- CurvedNavigationBar (UniApp uses flat BottomNavigationBar)
- Full image PostCard with gradient overlay (UniApp has flat card)
- Activity screen with stat cards + follow suggestions (UniApp is placeholder)
- Gradient buttons on auth/create screens
- `story_view` package-based story player (UniApp has custom PageView)
- Blog gradient icon in AppBar
- Category tag chips on Explore
- Full chat UI (both are stubs but Nallagram has slightly more structure)
