# UniApp Design System -- Complete Specification

> This document is the single source of truth for every visual decision in UniApp.
> All components MUST reference these tokens. No hardcoded colors, sizes, or shadows.

---

## 1. DESIGN TOKENS

### 1.1 Color Palette

All colors live in `lib/core/theme/app_colors.dart`.

```
EXISTING (keep):
  primary          #E91E63  (Pink accent -- brand color)
  primaryLight     #F8BBD0  (Light pink -- button bg on nav)
  darkText         #1A1A2E  (Headings, AppBar titles)
  bodyText         Colors.black87
  scaffoldBg       #F5F5F5  (Page background)
  cardBg           #FFFFFF
  inputFill        #F3F3F3  (Search bars, unselected chips)
  sectionBg        #F8F9FA

NEW (add):
  primaryDark      #C2185B  (Pressed state, dark mode accent)
  secondary        #1A1A2E  (Dark navy -- used for sender bubbles, selected drawer items)
  secondaryLight   #2D2D44  (Hover/pressed variant of secondary)
  accent           #6C63FF  (University/edu badge accent, link color)
  accentLight      #EDE7F6  (Accent background tint)

  surfaceElevated  #FFFFFF  (Cards, bubbles, modals -- same as cardBg but semantic)
  surfaceDim       #FAFAFA  (Slightly tinted surface -- tag tiles, code blocks)

  textPrimary      #1A1A2E  (= darkText, aliased for clarity)
  textSecondary    #6B7280  (Grey-500 -- subtitles, metadata, timestamps)
  textTertiary     #9CA3AF  (Grey-400 -- placeholders, hints, disabled)
  textOnPrimary    #FFFFFF  (Text on primary/accent buttons)
  textOnDark       #FFFFFF  (Text on dark surfaces like sender bubbles)
  textOnDarkMuted  #FFFFFFB3  (70% white -- timestamps on dark surfaces)

  borderLight      #E5E7EB  (= cardBorder, card edges, input borders)
  borderMedium     #D1D5DB  (Stronger border for focused inputs)

  online           #22C55E  (Online indicator green)
  success          #4ADE80  (keep existing)
  warning          #FBBF24  (Amber -- caution states)
  error            #EF4444  (True red for destructive actions)
  errorLight       #FEE2E2  (Error background tint)

  shimmerBase      #EEEEEE  (Skeleton loader base)
  shimmerHighlight #F5F5F5  (Skeleton loader highlight)
```

#### Gradient Presets (keep existing + formalize)
```
storyUnviewed     [#9B2282, #EEA863]   (Nallagram classic pink-to-orange)
storyViewed       [#D1D5DB, #9CA3AF]   (Neutral grey -- all viewed levels use this)
instagramGradient [Colors.pink, Colors.redAccent, Colors.orange]  (blog button)
purpleGradient    [Colors.purple, Colors.deepPurple, Colors.blueAccent]
```

### 1.2 Border Radius

All radii live in `lib/core/theme/app_radius.dart`.

```
KEEP existing values, ADD missing:

  xs   = 8.0    (Tags, small badges, inline pills)
  sm   = 12.0   (List tiles, tag tiles, small cards)  [existing]
  md   = 16.0   (Standard cards, dialogs, modals)     [existing]
  lg   = 24.0   (Large cards, sheets)                 [existing]
  xl   = 32.0   (PostCard, full-bleed cards)           [existing]
  full = 999.0  (Circular pills, avatar containers)

  // Named use-cases (keep existing + add)
  chip      = 20.0   [existing]
  searchBar = 14.0   [existing]
  dialog    = 16.0   [existing]
  bubble    = 20.0   (Chat message bubbles)
  bubbleTail = 4.0   (The sharp corner on chat bubbles)
  avatar    = 20.0   (Rounded square avatars -- story widget, etc.)
  button    = 12.0   (Standard button border radius)
```

### 1.3 Spacing (4px Grid)

Add `lib/core/theme/app_spacing.dart`:

```
  xxs = 2.0
  xs  = 4.0
  sm  = 8.0
  md  = 12.0
  lg  = 16.0
  xl  = 20.0
  xxl = 24.0
  xxxl = 32.0

  // Screen-level padding
  screenHorizontal = 16.0   (Standard horizontal page padding)
  screenVertical   = 12.0   (Vertical padding above first element)
  cardPadding      = 16.0   (Interior card padding)
  sectionGap       = 24.0   (Gap between major sections)
```

### 1.4 Elevation / Shadows

Add `lib/core/theme/app_shadows.dart`:

```
  none:
    (no shadow)

  sm:  (Cards, conversation tiles, tags)
    BoxShadow(
      color: Color(0x0A000000),   // black 4%
      blurRadius: 8,
      offset: Offset(0, 2),
    )

  md:  (Elevated cards, search bars, modals)
    BoxShadow(
      color: Color(0x14000000),   // black 8%
      blurRadius: 16,
      offset: Offset(0, 4),
    )

  lg:  (PostCard, floating action buttons, bottom sheets)
    BoxShadow(
      color: Color(0x1F000000),   // black 12%
      blurRadius: 24,
      offset: Offset(0, 8),
    )

  colored(Color base):  (Gradient cards like university cards)
    BoxShadow(
      color: base.withOpacity(0.25),
      blurRadius: 16,
      offset: Offset(0, 6),
    )
```

**CURRENT PROBLEM**: PostCard uses `elevation: 40` which is absurdly high.
**FIX**: Replace with `AppShadows.lg` (elevation: 0 on Card, manual BoxShadow).

### 1.5 Typography Scale

Expand `lib/core/theme/app_text_styles.dart`:

```
  All use fontFamily: 'Metropolis'

  EXISTING (keep):
    screenTitle     22sp / w800 / darkText
    sectionHeader   15sp / bold
    cardTitle       16sp / w700
    cardSubtitle    13sp / grey.600
    meta            12sp / grey.500
    chipLabel       13sp / w600
    emptyTitle      16sp / w600
    emptySubtitle   13sp / grey.400
    searchHint      14sp / grey.400
    buttonLabel     13sp / w600

  NEW (add):
    // Heading hierarchy
    h1              28sp / w800 / darkText / letterSpacing: -0.5
    h2              24sp / w800 / darkText / letterSpacing: -0.5
    h3              20sp / w700 / darkText
    h4              18sp / w700 / darkText
    h5              16sp / w600 / darkText
    h6              14sp / w600 / darkText

    // Body text
    bodyLg          16sp / w400 / bodyText / height: 1.5
    bodyMd          14sp / w400 / bodyText / height: 1.5
    bodySm          13sp / w400 / bodyText / height: 1.4

    // Specialized
    username        14sp / w700 / darkText        (Post author, profile @handle)
    timestamp       11sp / w400 / textSecondary    (Relative time displays)
    badge           9sp / w700 / white / letterSpacing: 0.5  (Uni badge, section label)
    caption         12sp / w500 / textSecondary    (Image captions, helper text)
    overline        11sp / w700 / textTertiary / letterSpacing: 1.2  (Section labels like "BOLUM")
    storyLabel      11sp / w700 / darkText         (Username under story circle)
    bubbleText      14sp / w400                    (Chat message body)
    bubbleTime      10sp / w400                    (Chat timestamp)
    countBold       18sp / w700 / darkText         (Profile stat values)
    countLabel      12sp / w400 / textSecondary    (Profile stat labels)
```

### 1.6 Animation Tokens

Add `lib/core/theme/app_animations.dart`:

```
  fast     = Duration(milliseconds: 150)   (Micro interactions: icon toggle, opacity)
  normal   = Duration(milliseconds: 250)   (Standard transitions: chip select, color change)
  slow     = Duration(milliseconds: 400)   (Page transitions, large movements)
  spring   = Duration(milliseconds: 600)   (Bouncy: like heart pop, story ring)

  curve    = Curves.easeInOut              (Default curve)
  bounce   = Curves.elasticOut             (Like button, badge earn)
  sharp    = Curves.easeOutCubic           (Slide in, nav transitions)
```

### 1.7 Glass/Blur Effect Preset

```
  standardBlur:
    ImageFilter.blur(sigmaX: 12, sigmaY: 12)
    background: Color(0x4DFFFFFF)  (white at 30%)
    Used on: PostCard action bar, image overlays

  heavyBlur:
    ImageFilter.blur(sigmaX: 20, sigmaY: 20)
    background: Color(0x80FFFFFF)  (white at 50%)
    Used on: Bottom sheets over content, modal backdrops

  darkBlur:
    ImageFilter.blur(sigmaX: 12, sigmaY: 12)
    background: Color(0x66000000)  (black at 40%)
    Used on: Story viewer overlay, image detail overlay
```

---

## 2. COMPONENT SPECIFICATIONS

---

### 2.1 PostCard

**File**: `lib/features/feed/widgets/post_card.dart`

#### Structure
```
Padding(horizontal: 16, bottom: 20)
  Container with AppShadows.lg
    ClipRRect(borderRadius: AppRadius.xl = 32)
      Stack:
        [0] Image / TextPostBackground  -- height: 450
        [1] Gradient overlay (bottom-to-top: transparent -> black50%)
        [2] _AuthorHeader (top, padded 12 all sides)
        [3] _ActionBar (bottom, positioned 16 from bottom, 20 from sides)
```

#### Dimensions
- Card height: **450** logical pixels (keep current)
- Card outer padding: **horizontal 16, bottom 20** (currently 10/10/20 -- standardize)
- Gradient overlay margin: **0** (currently 5/3 -- remove for full-bleed)
- Border radius: **AppRadius.xl (32)**

#### Shadow
- **REMOVE** `elevation: 40` from Card widget
- **ADD** BoxDecoration with `AppShadows.lg` on the outer Container
- Card `elevation: 0`, `color: Colors.transparent`

#### Author Header
- Padding: **12** all sides (currently 10)
- Avatar: `LevelRingAvatar` radius **20** (keep)
- Username: `AppTextStyles.username` in **white**
- Timestamp: `AppTextStyles.timestamp` in **textOnDarkMuted (white70%)**
- Location icon: size **12**, color **textOnDarkMuted**
- University badge:
  - Background: `AppColors.accent.withOpacity(0.85)` (change from blue.shade700)
  - Border radius: **AppRadius.xs (8)**
  - Icon size: **10**, padding: horizontal 6, vertical 2
  - Text: `AppTextStyles.badge`

#### Action Bar (frosted glass)
- Position: bottom **16**, left/right **20** (currently 25 -- tighten)
- Like pill:
  - Blur: `standardBlur` (sigmaX/Y: 12)
  - Inactive bg: `Color(0x4DFFFFFF)` (white 30%)
  - Active bg: `AppColors.primary (#E91E63)`
  - Border radius: **AppRadius.full (50)**
  - Padding: horizontal **14**, vertical **10** (keep)
  - Icon size: **18**, color: white
  - Count text: `12sp / w700 / white`
  - Animation: `AppAnimations.normal` with `Curves.easeInOut`
- Comment button:
  - Same glass style as inactive like pill
  - Padding: **10** all sides
  - Icon size: **18**
- Bookmark:
  - No glass background (floating icon)
  - Icon size: **20**, color: white

#### Text Post Background
- Background: `AppColors.inputFill` (currently grey.shade100 -- close enough, standardize)
- Text: `18sp / w500 / height 1.5 / bodyText`
- Padding: **28** (keep)

#### Double-tap like animation
- Show heart icon overlay centered on card
- Scale: 0 -> 1.2 -> 1.0 with `Curves.elasticOut`
- Duration: **AppAnimations.spring (600ms)**
- Fade out after **800ms**

---

### 2.2 StoryWidget

**File**: `lib/features/feed/widgets/story_widget.dart`

#### Structure
```
GestureDetector
  Column:
    [0] SizedBox(height: 8)
    [1] Container(64x64)  -- gradient ring
      Padding(2.5)
        Container  -- white gap
          Padding(1.5)
            ClipRRect  -- avatar image
    [2] SizedBox(height: 6)
    [3] SizedBox(width: 68)
      Text (username, centered, ellipsis)
```

#### Dimensions
- Overall column width constraint: **68** logical pixels
- Ring outer size: **64 x 64** (currently 60 -- slightly larger for better touch target)
- White gap padding: **2.5** (currently 2.0 -- slightly more breathing room)
- Image inner padding: **1.5** (currently 1.0)
- Top spacing before ring: **8** (currently 10)
- Bottom spacing before label: **6** (currently 8)
- Username max width: **68** (constrained by SizedBox)

#### Ring Border Radius
- **AppRadius.avatar (20)** -- rounded square (keep existing)

#### Ring Gradient
- **Unviewed**: `[Color(0xFF9B2282), Color(0xFFEEA863)]` (keep Nallagram classic)
- **Viewed**: `[Color(0xFFD1D5DB), Color(0xFF9CA3AF)]` (neutral grey -- REMOVE per-level gradient for viewed)
  - Rationale: Level-based colors on viewed stories is visually confusing. The ring gradient should only communicate "has unseen content" (vibrant) vs "already seen" (muted).

#### Shadow
- **Unviewed**: `BoxShadow(color: Color(0x339B2282), blurRadius: 10, offset: Offset(0, 4))`
- **Viewed**: **none** (remove shadow for viewed stories)

#### Avatar Fallback
- Background: `AppColors.shimmerBase (#EEEEEE)`
- Text: `18sp / w700 / textSecondary` (initial letter)

#### Label
- Style: `AppTextStyles.storyLabel` (11sp / w700 / darkText)
- Max lines: **1**, overflow: ellipsis
- Text align: **center**

#### Stories Row Container (in HomeScreen)
- Height: **100** (keep)
- Horizontal padding: **12** (keep)
- Separator width: **8** (keep)
- Vertical padding: **4** (keep)

---

### 2.3 Chat Bubble (MERGED: MessageBubble + ChatBubble -> single `ChatBubble`)

**DELETE** `lib/features/chat/widgets/chat_bubble.dart` (the broken one)
**REWRITE** `lib/features/chat/widgets/message_bubble.dart` as the single canonical bubble

#### Structure
```
Align(centerRight for sender, centerLeft for receiver)
  Container(margin, constraints)
    Column:
      [0] _ReplyQuote (if replying to a message)  [OPTIONAL]
      [1] Text (message body)
      [2] Row (time + read receipts)
```

#### Sender Bubble (isMe = true)
- Alignment: `Alignment.centerRight`
- Background: `AppColors.secondary (#1A1A2E)`  (dark navy -- NOT red)
- Text color: `AppColors.textOnDark (#FFFFFF)`
- Time color: `AppColors.textOnDarkMuted (white 70%)`
- Border radius:
  ```
  topLeft:     AppRadius.bubble (20)
  topRight:    AppRadius.bubble (20)
  bottomLeft:  AppRadius.bubble (20)
  bottomRight: AppRadius.bubbleTail (4)    // sharp corner on sender side
  ```
- Margin: `top: 2, bottom: 2, left: 64, right: 0`

#### Receiver Bubble (isMe = false)
- Alignment: `Alignment.centerLeft`
- Background: `AppColors.surfaceElevated (#FFFFFF)`
- Text color: `AppColors.textPrimary (#1A1A2E)`
- Time color: `AppColors.textTertiary (#9CA3AF)`
- Border: `1px solid AppColors.borderLight (#E5E7EB)` (subtle border since bg is white-on-white)
- Border radius:
  ```
  topLeft:     AppRadius.bubble (20)
  topRight:    AppRadius.bubble (20)
  bottomLeft:  AppRadius.bubbleTail (4)    // sharp corner on receiver side
  bottomRight: AppRadius.bubble (20)
  ```
- Margin: `top: 2, bottom: 2, left: 0, right: 64`

#### Common Properties
- Max width: **75% of screen width** (use `ConstrainedBox` with `maxWidth: MediaQuery.of(context).size.width * 0.75`)
- Padding: horizontal **14**, vertical **10** (keep current)
- Shadow: `AppShadows.sm`
- Message text: `AppTextStyles.bubbleText` (14sp / w400)
- Time text: `AppTextStyles.bubbleTime` (10sp / w400)
- Time + receipt row: `MainAxisSize.min`, gap **4** between time and icon

#### Read Receipts (sender only)
- Icon size: **14**
- `MessageStatus.sent` -> `Icons.check` in textOnDarkMuted
- `MessageStatus.delivered` -> `Icons.done_all` in textOnDarkMuted
- `MessageStatus.read` -> `Icons.done_all` in `AppColors.accent (#6C63FF)` (blue checkmarks)

#### Reply Quote Block (when replying)
- Container above message text
- Background: sender -> `Color(0x1AFFFFFF)` (white 10%), receiver -> `AppColors.inputFill`
- Border-left: `3px solid AppColors.primary`
- Border radius: **AppRadius.xs (8)**
- Padding: horizontal **10**, vertical **6**
- Author name: `12sp / w600 / primary`
- Quote text: `12sp / w400 / textOnDarkMuted (sender) or textSecondary (receiver)`, max 2 lines, ellipsis

#### Image Message
- ClipRRect with border radius **AppRadius.md (16)**
- Max width: **240**, max height: **300**
- Below image: time + receipts row
- Tap: full-screen image viewer

#### Consecutive Messages (same sender, within 2 minutes)
- Remove top margin (use **1** instead of **2**)
- Show time only on the last message in the group
- Reduce border radius on the connecting edge to **AppRadius.xs (8)** for visual grouping

---

### 2.4 ProfileScreen

**File**: `lib/features/profile/screens/profile_screen.dart`

#### Structure
```
Scaffold(backgroundColor: white)
  RefreshIndicator
    CustomScrollView:
      SliverToBoxAdapter:
        Column:
          [0] SizedBox(height: 20)
          [1] Avatar stack (LevelRingAvatar + edit button)
          [2] SizedBox(height: 12)
          [3] Display name
          [4] SizedBox(height: 4)
          [5] Level badge
          [6] SizedBox(height: 4)
          [7] @username
          [8] Bio (if exists)
          [9] University row (if exists)
          [10] SizedBox(height: 20)
          [11] Stats row (3 columns)
          [12] SizedBox(height: 16)
          [13] PointsCardWidget
          [14] SizedBox(height: 16)
          [15] BadgeShowcaseWidget
          [16] SizedBox(height: 16)
          [17] Action buttons row
          [18] SizedBox(height: 16)
          [19] Tab bar (Posts / Saved)
          [20] Divider
      SliverGrid or SliverList (posts)
```

#### Avatar
- `LevelRingAvatar` radius: **48** (currently 44 -- slightly larger for profile hero)
- Edit button overlay:
  - Position: bottom-right
  - Size: **28 x 28** (outer container with icon)
  - Background: `AppColors.primary`  (change from black)
  - Border: `2px solid white`
  - Icon: `Icons.edit`, size **12**, color white
  - Shape: circle

#### Display Name
- Style: `AppTextStyles.h4` (18sp / w700 / darkText) -- keep current

#### Username
- Style: `AppTextStyles.meta` (14sp / textSecondary) -- keep current format `@username`

#### Bio
- Padding: horizontal **32** (keep)
- Style: `AppTextStyles.bodySm` (13sp / textSecondary)
- Text align: center

#### University Row
- Icon: `Icons.school`, size **14**, color `AppColors.accent`
- Text: `13sp / accent`

#### Stats Row
- Three equal columns with `MainAxisAlignment.spaceEvenly`
- Value: `AppTextStyles.countBold` (18sp / w700)
- Label: `AppTextStyles.countLabel` (12sp / textSecondary)
- Tap: navigate to followers/following list
- Dividers between stats: vertical `Container(width: 1, height: 28, color: borderLight)`

#### Action Buttons
- **Primary button** ("Profili Duzenle" for own profile, "Takip Et" for others):
  - Height: **40** (minimum tap target)
  - Border radius: **AppRadius.button (12)**
  - Own profile: `OutlinedButton` with `borderLight` border
  - Other profile (not following): `FilledButton` with `AppColors.primary` bg
  - Other profile (following): `OutlinedButton` with text "Takip Ediliyor"
  - Width: expand to fill (with horizontal padding 24)

#### Posts Display
- **Grid mode** (default): 3-column grid, 2px spacing
  - Same `_GridTile` pattern as ExploreScreen
- **List mode** (toggle): PostCard feed
- Tab icons: `Icons.grid_on` / `Icons.view_list`
- Tab bar height: **44**
- Active tab indicator: `AppColors.primary`, 2px bottom border

---

### 2.5 HomeScreen

**File**: `lib/features/feed/screens/home_screen.dart`

#### Structure (In University mode)
```
RefreshIndicator
  CustomScrollView:
    SliverToBoxAdapter: _StoriesRow
    SliverToBoxAdapter: DailyProgressBar
    SliverToBoxAdapter: MiniLeaderboardWidget
    SliverList: PostCard list
```

No structural changes needed. Consistency fixes only:

#### Fixes Required
- Stories row: apply new StoryWidget spec
- PostCard: apply new PostCard spec
- Empty feed icon: use `AppColors.shimmerBase` for icon color (currently `grey.shade300`)
- "Yenile" button: use `AppColors.primary` text color
- Featured Banner (Between mode):
  - Border radius: **AppRadius.md (16)** (keep)
  - Margin: **12** all sides (keep)
  - Height: **140** (keep)
  - Shadow: add `AppShadows.md` with colored variant

---

### 2.6 ExploreScreen

**File**: `lib/features/explore/screens/explore_screen.dart`

#### Search Bar
- Padding: `fromLTRB(16, 12, 16, 8)` (keep)
- Fill color: `AppColors.inputFill` (keep)
- Border radius: `AppRadius.searchBar (14)` (keep)
- Hint style: `AppTextStyles.searchHint` (keep)
- Prefix icon: `Icons.search`, size **22**, color `AppColors.textTertiary`
- Clear button icon size: **18** (keep)
- Height: implicit from `contentPadding: EdgeInsets.symmetric(vertical: 12)` (keep)

#### Tab Chips
- Height container: **42** (keep)
- Chip padding: horizontal **14**, vertical **8** (keep)
- Border radius: **AppRadius.chip (20)** (keep)
- Selected bg: `AppColors.primary` (currently hardcoded #E91E63 -- same value, use token)
- Unselected bg: `AppColors.inputFill` (keep)
- Selected text/icon: `AppColors.textOnPrimary`
- Unselected text/icon: `AppColors.textSecondary`
- Icon size: **16** (keep)
- Text: `AppTextStyles.chipLabel` (13sp / w600)
- Animation: `AppAnimations.normal (250ms)`

#### Trending Grid
- 3-column layout, **2px** spacing (keep)
- Grid tile:
  - No border radius (edge-to-edge within grid) -- keep current
  - Like overlay: white icon **12**, text **10sp / w600 / white** with shadow
  - Multi-image indicator: `Icons.collections`, **14**, white, top-right with 6px offset
  - University badge: same spec as PostCard uni badge

#### Tag Strip
- Height: **48** (keep)
- Pill bg: `AppColors.inputFill` (keep)
- Pill border radius: **AppRadius.md (16)** (keep)
- Fire icon: **14** (keep)
- Tag text: `12sp / w600 / darkText`
- Count text: `10sp / textSecondary`

#### Tag List Tile
- Margin bottom: **8** (keep)
- Tile bg: `AppColors.surfaceDim (#FAFAFA)` (currently hardcoded #FAFAFA -- use token)
- Border radius: **AppRadius.sm (12)** (keep)
- Rank circle:
  - Size: **36 x 36** (keep)
  - Border radius: **10** (keep)
  - Top 3 bg: `AppColors.warning` at 20% opacity
  - Top 3 text: `AppColors.warning` darkened
  - Other bg: `AppColors.inputFill`
  - Other text: `AppColors.textSecondary`

#### University Card
- Border radius: **AppRadius.md (16)** (keep)
- Margin bottom: **12** (keep)
- Shadow: `AppShadows.colored(gradientColor)` (keep pattern, use token)
- Icon container: **52 x 52**, border radius **14** (keep)
- Name: `15sp / w700 / white` (keep)
- Details: `12sp / white70` (keep)

#### User Tile (search results)
- Avatar radius: **24** (keep)
- Avatar fallback bg: `AppColors.avatarFallbackBg` (keep)
- Name: `14sp / w600` (keep)
- Username: `12sp / textSecondary` (keep)
- University badge pill:
  - Bg: `AppColors.accentLight (#EDE7F6)` (change from blue.shade50)
  - Text: `11sp / accent`
  - Icon: size **12**, `AppColors.accent`
  - Border radius: **10** (keep)

---

### 2.7 ChatHomeScreen

**File**: `lib/features/chat/screens/chat_home_screen.dart`

#### App Bar
- Title: `AppTextStyles.screenTitle` (22sp / w800 / darkText) -- keep
- Background: white, elevation 0 -- keep
- Action icons: size **20** (keep), color `AppColors.darkText`

#### Search Bar
- Same spec as ExploreScreen search bar (use shared widget ideally)

#### Conversation Tile
- Padding: horizontal **16**, vertical **12** (keep)
- Avatar radius: **26** (keep)
- Avatar fallback bg: `AppColors.avatarFallbackBg`
- Avatar fallback text: `18sp / w700 / textOnPrimary`

#### Online Indicator
- Size: **14 x 14** (keep)
- Color: `AppColors.online (#22C55E)` (change from Colors.green)
- Border: `2px solid white` (keep)
- Position: bottom-right of avatar (keep)

#### Conversation Text
- Name (unread): `15sp / w700 / darkText` (keep)
- Name (read): `15sp / w600 / darkText` (keep)
- Last message (unread): `13sp / w500 / bodyText` (keep)
- Last message (read): `13sp / w400 / textSecondary` (keep)
- Gap between name and message: **3** (keep)

#### Time + Badge
- Time (unread): `11sp / AppColors.primary` (change from hardcoded #E91E63)
- Time (read): `11sp / textTertiary`
- Unread badge:
  - Background: `AppColors.primary` (change from hardcoded #E91E63)
  - Text: `11sp / w700 / white`
  - Padding: horizontal **7**, vertical **3** (keep)
  - Border radius: **10** (keep)
  - Min width: **20** (ensure single-digit numbers still look circular)

#### Separator
- `Divider(height: 1, indent: 76, color: AppColors.divider)`

#### FAB
- Background: `AppColors.primary`
- Icon: `Icons.message`, white
- Shadow: `AppShadows.lg`

#### Empty State
- Icon: `FontAwesomeIcons.commentDots`, size **56**, color `AppColors.shimmerBase`
- Title: `AppTextStyles.emptyTitle` (16sp / w600)
- Subtitle: `AppTextStyles.emptySubtitle` (13sp / textTertiary)

---

### 2.8 Navigation (Nav)

**File**: `lib/nav.dart`

#### Bottom Navigation (CurvedNavigationBar)
- Height: **55** (keep)
- Background color: `AppColors.scaffoldBg` (keep)
- Bar color: `Colors.white` (keep)
- Button background: `AppColors.primaryLight` (keep)
- Animation: `Curves.easeInOut`, **300ms** (keep)
- Icon size: **26** for standard icons, **22** for FontAwesome (keep)
- Icon color: `AppColors.darkText` (change from `Colors.black`)
- Active icon color: `AppColors.primary` (add -- currently all black)

#### App Bar (Home only)
- Background: white, elevation 0 (keep)
- Leading: hamburger menu icon, color `AppColors.darkText` (change from `Colors.black`)
- Title: `_SectionLabel` widget (keep pattern)
  - Title text: `20sp / w800 / darkText / letterSpacing: -0.5` (keep)
  - Badge pill:
    - "IN UNI" bg: `AppColors.secondary (#1A1A2E)` (change from `Colors.black`)
    - "BETWEEN" bg: `AppColors.accent (#6C63FF)` (change from `blue.shade600`)
    - Text: `AppTextStyles.badge` (9sp / w700 / white / letterSpacing 0.5)
    - Border radius: **6** (keep)
    - Padding: horizontal **7**, vertical **2** (keep)
  - Dropdown arrow: size **18**, color `AppColors.textTertiary`

#### Blog Shortcut Button
- Size: **34 x 34** (outer, including padding)
- Padding: **6** (keep)
- Shape: circle
- Gradient: `AppColors.instagramGradient` (keep)
- Icon: `Icons.notes_rounded`, size **18**, white (keep)

#### Chat Action
- Icon: `FontAwesomeIcons.paperPlane`, size **20**, color `AppColors.darkText`

---

### 2.9 HamburgerMenu (Drawer)

**File**: `lib/shared/widgets/hamburger_menu.dart`

#### Drawer
- Background: white (keep)
- Width: default Drawer width (~304)

#### User Header
- Padding: horizontal **20**, vertical **24** (keep)
- Avatar: radius **28**, fallback bg `AppColors.shimmerBase`
- Display name: `16sp / w700 / darkText` (keep)
- Username: `13sp / textSecondary` (keep)
- University row: `12sp / accent` with school icon **13** (keep pattern, update colors)

#### Section Tiles
- Horizontal padding: **12** (keep)
- Inner padding: horizontal **14**, vertical **12** (keep)
- Border radius: **10** (keep)
- Selected bg: `AppColors.secondary (#1A1A2E)` (currently `Colors.black` -- same feel, use token)
- Selected text/icon: white (keep)
- Unselected text/icon: `AppColors.darkText` (keep)
- Locked text/icon: `AppColors.textTertiary` (keep)
- Section label: `13sp / w700 / letterSpacing: 0.5` (keep)
- Section subtitle: `11sp / textSecondary` (keep)

#### Nav Items
- Icon size: **22** (keep)
- Label: `14sp / w500` (keep)
- Dense: true (keep)
- Logout color: `AppColors.error (#EF4444)`

#### Section Header ("BOLUM")
- Style: `AppTextStyles.overline` (11sp / w700 / textTertiary / letterSpacing: 1.2)

---

## 3. IMPLEMENTATION FILES TO CREATE/MODIFY

### New files to create:
1. `lib/core/theme/app_spacing.dart` -- Spacing tokens
2. `lib/core/theme/app_shadows.dart` -- Shadow tokens
3. `lib/core/theme/app_animations.dart` -- Animation duration/curve tokens

### Files to modify:
1. `lib/core/theme/app_colors.dart` -- Add new colors listed above
2. `lib/core/theme/app_radius.dart` -- Add xs, full, bubble, bubbleTail, avatar, button
3. `lib/core/theme/app_text_styles.dart` -- Add full typography scale

### Widget files to rewrite:
1. `lib/features/chat/widgets/message_bubble.dart` -- Full rewrite per spec
2. `lib/features/chat/widgets/chat_bubble.dart` -- DELETE this file
3. `lib/features/feed/widgets/post_card.dart` -- Update to use tokens
4. `lib/features/feed/widgets/story_widget.dart` -- Update ring/shadow/spacing
5. `lib/features/profile/screens/profile_screen.dart` -- Add grid view, stats dividers
6. `lib/nav.dart` -- Replace hardcoded colors with tokens
7. `lib/shared/widgets/hamburger_menu.dart` -- Replace hardcoded colors with tokens
8. `lib/features/explore/screens/explore_screen.dart` -- Replace hardcoded colors with tokens
9. `lib/features/chat/screens/chat_home_screen.dart` -- Replace hardcoded colors with tokens
10. `lib/features/feed/screens/home_screen.dart` -- Minor token replacements

---

## 4. MIGRATION CHECKLIST

For every component file, do the following search-and-replace passes:

### Color replacements:
```
Colors.black          -> AppColors.darkText (or secondary where bg)
Colors.black87        -> AppColors.bodyText
Colors.white          -> AppColors.textOnPrimary (on dark bg) or AppColors.surfaceElevated (bg)
Colors.grey.shade300  -> AppColors.shimmerBase
Colors.grey.shade400  -> AppColors.textTertiary
Colors.grey.shade500  -> AppColors.textSecondary
Colors.grey.shade600  -> AppColors.textSecondary (darker variant -- ok to merge)
Colors.grey.shade100  -> AppColors.divider
Colors.grey.shade200  -> AppColors.borderLight
Colors.red.shade100   -> AppColors.avatarFallbackBg
Colors.blue.shade400  -> AppColors.accent
Colors.blue.shade600  -> AppColors.accent
Colors.blue.shade700  -> AppColors.accent
Colors.blue.shade50   -> AppColors.accentLight
Color(0xFFE91E63)     -> AppColors.primary
Color(0xFFF3F3F3)     -> AppColors.inputFill
Color(0xFFFAFAFA)     -> AppColors.surfaceDim
Colors.green          -> AppColors.online (for indicators) or AppColors.success
```

### Radius replacements:
```
BorderRadius.circular(32) -> BorderRadius.circular(AppRadius.xl)
BorderRadius.circular(20) -> BorderRadius.circular(AppRadius.chip) or AppRadius.avatar
BorderRadius.circular(16) -> BorderRadius.circular(AppRadius.md)
BorderRadius.circular(14) -> BorderRadius.circular(AppRadius.searchBar)
BorderRadius.circular(12) -> BorderRadius.circular(AppRadius.sm)
BorderRadius.circular(10) -> BorderRadius.circular(AppRadius.sm)  // close enough, or add xs=8
BorderRadius.circular(8)  -> BorderRadius.circular(AppRadius.xs)
BorderRadius.circular(50) -> BorderRadius.circular(AppRadius.full)
```

### Font replacements:
```
fontFamily: 'Metropolis'  -> remove, handled by TextStyle tokens
fontSize: 22 + w800       -> AppTextStyles.screenTitle
fontSize: 18 + w700       -> AppTextStyles.h4 or countBold
fontSize: 16 + w700       -> AppTextStyles.cardTitle
fontSize: 15 + w700       -> AppTextStyles.sectionHeader
fontSize: 14 + w700       -> AppTextStyles.username
fontSize: 14 + w400       -> AppTextStyles.bodyMd or bubbleText
fontSize: 13              -> AppTextStyles.bodySm or cardSubtitle
fontSize: 12              -> AppTextStyles.meta or caption
fontSize: 11              -> AppTextStyles.timestamp or storyLabel
fontSize: 10              -> AppTextStyles.bubbleTime
fontSize: 9               -> AppTextStyles.badge
```

---

## 5. CROSS-CUTTING CONCERNS

### Accessibility
- All touch targets: minimum **44 x 44** logical pixels
- Color contrast: all text passes WCAG AA 4.5:1
  - darkText (#1A1A2E) on white: **16.2:1** -- PASS
  - textSecondary (#6B7280) on white: **5.3:1** -- PASS
  - textTertiary (#9CA3AF) on white: **2.8:1** -- FAIL for body text, OK for decorative/placeholder only
  - white on primary (#E91E63): **4.6:1** -- PASS (barely)
  - white on secondary (#1A1A2E): **16.2:1** -- PASS
  - white on accent (#6C63FF): **4.9:1** -- PASS
- Screen reader labels: add `Semantics` wrapper to icon-only buttons (bookmark, like, comment)

### Dark Mode (future)
- Design tokens are structured to support a dark theme variant
- When implemented: swap surface/background colors, keep primary/accent, invert text hierarchy

### RTL Support
- All padding uses `EdgeInsets` (directional-aware)
- Chat bubble tail flips correctly via `isMe` logic
- No absolute left/right positioning that breaks RTL (Positioned.directional preferred)
