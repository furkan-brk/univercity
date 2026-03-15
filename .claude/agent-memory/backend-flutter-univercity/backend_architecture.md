---
name: Backend Architecture Overview
description: Microservice ports, gateway routing pattern, shared middleware/jwt packages
type: project
---

## Services
- Gateway :8000 — proxy-routes `/api/v1/{service}/*` to upstream `http://{service}-service:{port}/{service}/...`
- Auth :8001 — OTP, JWT, university linking (PostgreSQL + Redis)
- User :8002 — profiles, gamification, activity/notifications
- Content :8003 — posts, stories, comments, blogs, file uploads
- Chat :8004 — conversations, messages, WebSocket hub
- Club :8005, Event :8006 (not yet implemented)

## Gateway routing
`serviceMap` in `gateway/cmd/main.go` maps path prefix to upstream. Upload routes are mapped to content-service. The gateway does NOT strip the service prefix — the upstream receives the full `/{service}/...` path.

**Why:** This matters when adding new services or endpoints. The handler path must include the service prefix (e.g., `/upload/file`, `/chat/ws`).

**How to apply:** When adding a new endpoint, ensure the route is registered under the correct group prefix in the target service's `main.go`, and that the gateway `serviceMap` has the correct entry.

## Shared packages
- `pkg/middleware` — AuthMiddleware, OptionalAuth, CurrentUserID, PaginationParams, ValidUUID
- `pkg/jwt` — JWT Validate/Generate
- Each service re-exports middleware via `handler.AuthMiddleware = mw.AuthMiddleware`

## Upload storage
Currently uses local file system at `./uploads/{bucket}/{user_id}/{uuid}.{ext}`. Not MinIO yet. Buckets: avatars (5MB), posts (50MB), stories (100MB), blogs (50MB). DELETE endpoint validates user ownership via path structure.
