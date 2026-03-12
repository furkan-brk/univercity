---
name: Backend-Frontend JSON field name mismatches
description: Pattern of JSON field name mismatches between Go backend structs and Flutter Dart models, especially in chat service
type: project
---

The Go backend and Flutter frontend have a recurring pattern of JSON field name mismatches. The Go struct tags define the canonical field names, but Dart models sometimes use different names.

**Why:** The backend and frontend were likely developed in parallel or by different contributors without a shared API contract/spec. This causes silent data loss since Dart null-safe defaults (e.g., `?? ''`) mask the missing fields.

**How to apply:** When debugging "empty data" or "missing field" issues, always cross-reference the Go struct `json:"..."` tags in `backend/services/*/internal/domain/*.go` against the Dart `fromJson` key names. The Go tags are the source of truth since they define the actual HTTP response.

Known instances fixed:
- Chat Message: Go `content` vs Dart `text`, Go `sender_username` vs Dart `sender_name`
