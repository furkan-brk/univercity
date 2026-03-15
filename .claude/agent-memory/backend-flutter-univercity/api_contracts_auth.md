---
name: Auth API Contracts (validated 2026-03-13)
description: Exact request/response shapes for all auth endpoints, validated against Go handler source
type: project
---

All auth endpoints return **flat JSON** (no `data` wrapper).

## POST /auth/send-otp
- Request: `{"email": "..."}`
- Response: `{"message": "...", "email_type": "edu"|"gmail", "university_domain"?: "...", "dev_otp"?: "..."}`
- dev_otp only returned when `X-Dev-Mode: true` header is set

## POST /auth/verify-otp
- Request: `{"email", "otp", "username", "display_name"}`
- Response: `{"user": {id, email, username, display_name, role, university_id?, university_domain?, university_name?}, "access_token", "refresh_token", "message"}`
- Note: user sub-object does NOT include uni_email, uni_email_verified, bio, avatar_url, followers, following, posts

## POST /auth/link-university
- Request: `{"uni_email": "..."}`
- Response: `{"message", "university_domain", "dev_otp"?}`

## POST /auth/verify-university-otp (Bearer token required)
- Request: `{"uni_email", "otp"}`
- Response: `{"message", "university_domain", "access_token", "refresh_token"}`
- Note: does NOT return a `user` object

## POST /auth/refresh
- Request: `{"refresh_token": "..."}`
- Response: `{"access_token", "refresh_token"}`

**Why:** These contracts were validated by reading the Go handler source directly.
**How to apply:** When modifying auth service Dart code, reference these shapes. Never expect `data` wrapper on auth endpoints.
