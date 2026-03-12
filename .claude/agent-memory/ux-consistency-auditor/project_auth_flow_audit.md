---
name: Auth Flow UX Audit Findings
description: Critical UX issues found in the Authentication Flow (Welcome→Email→OTP→UniversityLink→Nav), audited 2026-03-12
type: project
---

Auth flow has 4 critical issues found during initial audit (2026-03-12):

1. **No session redirect from Welcome screen** — `initialRoute: Routes.welcome` always shows welcome, `checkSession()` runs async in AuthController but no `ever()` listener exists in Welcome to redirect logged-in users to Nav. Every app launch shows welcome screen unnecessarily.

2. **Login and Register share OTP screen without differentiation** — `_showProfileFields = true` always; login users must fill "Ad Soyad" and "@kullaniciadi" fields. Auto-complete (Pinput `onCompleted`) fires `_submit()` which immediately throws "Ad ve kullanıcı adı zorunludur" for login users. `mode` argument is never passed from EmailAuth to OTP screen.

3. **`ever()` listeners not disposed in StatefulWidgets** — `email_auth_screen.dart`, `otp_screen.dart`, `university_link_screen.dart` all call `ever()` in `initState()` without storing the Worker reference for disposal. These accumulate across navigations and can cause multiple `Get.toNamed()` calls.

4. **UniversityLink screen has no AppBar/back navigation** — user is trapped; only exit is "Şimdi değil" (skip) or completing the flow.

**Why:** These were discovered during first comprehensive audit of the auth feature directory.
**How to apply:** When reviewing any new auth-related screens or PRs touching auth flow, verify these patterns are not repeated.
