---
name: Backend response patterns (flat vs wrapped)
description: Which endpoints use flat JSON vs wrapped in data/key objects
type: project
---

## Response wrapping patterns

**Auth service** -- ALL responses are flat JSON (no wrapper).

**User service** -- Mixed:
- `GET /user/me` and `GET /user/:username` return the User struct directly (flat)
- `GET /user/search?q=` wraps in `{"users": [...]}`
- `GET /user/universities` returns array directly (flat)
- `GET /user/:id/follow` returns `{"is_following": bool}`
- Follow/unfollow return `{"message": "..."}`

**Content service** -- List endpoints use wrapper keys:
- `GET /content/posts/feed` returns `{"posts": [...], "limit", "offset"}`
- `GET /content/posts/:id` returns Post struct directly (flat)
- `POST /content/posts` returns Post struct directly (flat, 201 status)
- `POST /content/posts/:id/like` returns `{"liked": bool, "like_count": int}`
- Comments list: `{"comments": [...]}`

**Chat service**:
- `GET /chat/conversations` returns `{"conversations": [...]}`
- `GET /chat/conversations/:id/messages` returns `{"messages": [...], "limit", "offset"}`
- `POST /chat/conversations/:id/messages` returns Message struct directly (flat, 201 status)
- `POST /chat/conversations` returns `{"conversation_id": "..."}`

**Activity service**:
- `GET /activity/notifications` returns `{"notifications": [...]}`
- `GET /activity/stats` returns ActivityStats struct directly (flat: `{"new_followers", "unfollowed"}`)

**Why:** Knowing the wrapping pattern prevents parsing bugs in Flutter service classes.
**How to apply:** When writing new Flutter services, check whether the endpoint wraps in a key or returns flat.
