---
name: Auth connection error diagnosis
description: Connection error ("baglantihatasi") during auth sign-in/sign-up — root causes and diagnostic approach
type: project
---

Auth "baglanti hatasi" (connection error) during sign-in/sign-up has three common root causes:

1. **Physical Android device using emulator URL**: `ApiClient.baseUrl` auto-detects `10.0.2.2` for Android, which only works in the emulator. Physical devices need the host's LAN IP.

2. **Stale Cloudflare tunnel URL persisted in Hive**: The `settings` Hive box key `api_base_url` stores a runtime URL that takes priority over auto-detection. If a Cloudflare tunnel URL was saved but the tunnel expired, all requests fail silently with connection errors.

3. **Docker services not running or gateway not proxying**: Verify with `docker-compose ps` and `curl http://localhost:8000/api/v1/auth/send-otp`.

**Why:** The error message was generic ("Baglanti hatasi") with no indication of which URL was attempted, making diagnosis impossible for the user.

**How to apply:** When debugging connection errors, always check: (1) `docker-compose ps`, (2) `curl` the gateway directly, (3) check what URL the Flutter app is actually using (Hive persisted URL > dart-define > platform auto-detect). The improved `_extractError` in `auth_service.dart` now includes the target URL in connection error messages.
