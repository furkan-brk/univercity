---
name: Logout navigation bug pattern
description: Logout flow has two bugs — LateInitializationError in welcome_screen.dart and reactive listener race condition in nav.dart
type: project
---

The logout flow involves multiple reactive listeners and async operations across auth_controller.dart, nav.dart, and welcome_screen.dart. Two bugs were found:

1. `welcome_screen.dart` line 22: `late final Worker _sessionWorker` is not initialized when `isAuthenticated` is true (early return at line 43-47), but `dispose()` unconditionally accesses it.

2. `nav.dart` line 50-54: The `ever()` worker calls `Get.offAllNamed()` synchronously during the reactive notification cycle, which conflicts with the `Obx` rebuild in the same widget. Wrapping in `addPostFrameCallback` defers navigation.

**Why:** The logout button appeared non-functional because navigation was silently failing due to these two issues.
**How to apply:** When adding reactive navigation triggers (ever/once/debounce workers that call Get.offAllNamed or similar), always defer with addPostFrameCallback to avoid conflicts with Obx rebuilds. Always make Workers nullable if their initialization is conditional.
