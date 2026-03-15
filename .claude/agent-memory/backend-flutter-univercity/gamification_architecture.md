---
name: Gamification Cross-Service Architecture
description: How gamification points/badges flow across content and user services, and frontend XP refresh pattern
type: project
---

## Cross-service point awarding
Content service (port 8003) awards points directly via shared PostgreSQL — no inter-service HTTP calls needed. Helper function `addPoints(db, userID, delta)` in `content/internal/handler/gamification.go` runs in a goroutine (non-blocking, best-effort).

**Why:** Both services share the same PostgreSQL database, so direct SQL is simpler and faster than HTTP. The goroutine ensures the main request is never delayed by gamification logic.

**How to apply:** When adding new XP-earning actions in any service that shares the DB, replicate the `addPoints` pattern. If a service uses a different DB, use the `POST /user/gamification/add-points` HTTP endpoint instead.

## Point values
| Action | Points | Handler location |
|--------|--------|-----------------|
| Post create | +10 | content/handler/post_handler.go |
| Comment create | +5 | content/handler/comment_handler.go |
| Story create | +5 | content/handler/story_handler.go |
| Blog create | +20 | content/handler/blog_handler.go |

## Badge system
- Badges table uses `required_points` threshold
- `checkAndAwardBadges()` runs after every point change, awards all qualifying badges via `INSERT ... WHERE NOT EXISTS`
- Badge categories: level, post_count, comment_count, streak, general
- Backend returns `current_progress` field (user's total_points capped at badge's required_points)

## Frontend XP refresh pattern
After any XP-earning action, controllers call:
```dart
if (Get.isRegistered<GamificationController>()) {
  Get.find<GamificationController>().refreshPoints().ignore();
}
```
This is fire-and-forget — no loading state, no error snackbar. Already wired in: create_screen (post), comment_controller, story_controller, blog_controller.

## API contract: Gamification endpoints
- `GET /user/gamification/points` — returns flat `UserPoints` JSON
- `GET /user/gamification/leaderboard?university_id=&limit=` — returns `{"leaderboard": [...]}`
- `GET /user/gamification/my-rank?university_id=` — returns flat `LeaderboardEntry` JSON
- `GET /user/gamification/badges` — returns `{"badges": [...]}`
- `POST /user/gamification/add-points` — authenticated, body `{"points": N, "reason": "..."}`, returns updated UserPoints
