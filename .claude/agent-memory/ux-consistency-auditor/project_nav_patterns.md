---
name: Navigation & State Patterns Audit
description: UX issues in nav.dart and bottom tab navigation, audited 2026-03-12
type: project
---

Key navigation UX issues found in `univercity/lib/nav.dart` (2026-03-12):

1. **No IndexedStack for tab preservation** — `body: _pages[_selectedIndex]` rebuilds widgets on every tab switch. Scroll position and local state are lost. Fix: use `IndexedStack(index: _selectedIndex, children: _pages)`.

2. **Paper plane (DM) button is non-functional** — AppBar action `onPressed: () {}` is empty. Creates dead interaction. Should be hidden or show "coming soon" if chat not ready.

3. **AppBar only on tab 0 (Home)** — other tabs manage their own headers or have none. This is intentional but creates inconsistent header behavior across tabs.

4. **Section switching (IN UNI / BETWEEN)** — handled via HamburgerMenu drawer, title is tappable but opens drawer not a direct toggle. Pattern is clever but may be non-obvious to new users.

**Why:** Discovered during initial auth+nav audit.
**How to apply:** When reviewing any tab or navigation changes, check for IndexedStack usage and non-functional actions.
