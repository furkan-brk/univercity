---
name: GetX UX Pattern Standards
description: Established correct vs incorrect GetX patterns observed in UniApp codebase
type: feedback
---

Correct GetX patterns to enforce in UniApp (derived from codebase audit, 2026-03-12):

**Error feedback:** Use `Get.snackbar()` with `SnackPosition.BOTTOM`, NOT `ScaffoldMessenger.of(context).showSnackBar()`. The latter is context-dependent and breaks during route transitions.

**Worker lifecycle:** Always store `ever()` return value as a `Worker` and call `.dispose()` in `dispose()`. Never call bare `ever()` in `initState()` without cleanup — they accumulate across screen rebuilds.

```dart
late Worker _myWorker;
void initState() { _myWorker = ever(controller.state, handler); }
void dispose() { _myWorker.dispose(); super.dispose(); }
```

**Session-based routing:** Use a dedicated SplashScreen/controller for initial session check + routing. Do not embed session redirect logic inside feature screens.

**Why:** Auth screens had accumulated `ever()` calls without disposal, and mixed snackbar systems causing visual inconsistency.
**How to apply:** Flag any PR that calls `ever()` in a StatefulWidget without a corresponding Worker disposal.
