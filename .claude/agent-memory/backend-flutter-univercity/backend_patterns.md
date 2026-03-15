---
name: Backend Go Code Patterns
description: Handler/repo/domain structure, go.work workspace, middleware usage patterns
type: project
---

## Go module structure
- `backend/go.work` — workspace managing all services and shared packages
- Each service has its own `go.mod` with `replace` directives pointing to `../../pkg/...`
- Services import shared packages as `github.com/univercity/pkg/middleware` and `github.com/univercity/pkg/jwt`

## Handler patterns
- Handlers are structs with a `repo` field (repository pattern)
- Created via `New(db *pgxpool.Pool)` constructor
- Middleware re-exported: `var AuthMiddleware = mw.AuthMiddleware`
- Body parsing: inline struct with `c.BodyParser(&body)`
- Error responses: `c.Status(xxx).JSON(fiber.Map{"error": "message"})`
- Success responses: `c.JSON(fiber.Map{"key": value})` or `c.Status(201).JSON(data)`

## Chat WebSocket architecture
- Hub pattern: register/unregister/broadcast channels, Run() loop
- Client has ReadPump (reads from WS) and WritePump (writes + pings)
- Ping/pong: server pings every 30s, client must pong within 60s
- Client ReadPump now parses incoming JSON messages for "typing"/"read"/"ping" types
- ServeWS function takes both Hub and ChatHandler to wire message handling
- Message delivery confirmation sent back to sender on REST POST

## Migrations
- Inline SQL constants in each service's `main.go` (idempotent CREATE IF NOT EXISTS)
- Applied sequentially at startup with warning-only on failure

**How to apply:** Follow these patterns when adding new handlers, repositories, or WebSocket features. Always use the middleware package for auth, never implement JWT validation inline.
