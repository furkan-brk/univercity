package handler

import (
	"bytes"
	"encoding/json"
	"net/http"
	"testing"
)

// ---------- CreatePost request parsing ----------

func TestCreatePost_InvalidJSON(t *testing.T) {
	h := New(nil) // repo will never be called
	app := testApp(http.MethodPost, "/posts", h.CreatePost)

	resp := doReq(app, http.MethodPost, "/posts", bytes.NewBufferString("not json"))
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for malformed JSON, got %d", resp.StatusCode)
	}

	var m map[string]string
	json.NewDecoder(resp.Body).Decode(&m)
	if m["error"] != "invalid body" {
		t.Fatalf("unexpected error message: %s", m["error"])
	}
}

func TestCreatePost_MissingContent(t *testing.T) {
	h := New(nil)
	app := testApp(http.MethodPost, "/posts", h.CreatePost)

	body := jsonBody(map[string]interface{}{
		"type": "tweet",
	})
	resp := doReq(app, http.MethodPost, "/posts", body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for missing content, got %d", resp.StatusCode)
	}

	var m map[string]string
	json.NewDecoder(resp.Body).Decode(&m)
	if m["error"] != "content required" {
		t.Fatalf("unexpected error message: %s", m["error"])
	}
}

func TestCreatePost_WhitespaceOnlyContent(t *testing.T) {
	h := New(nil)
	app := testApp(http.MethodPost, "/posts", h.CreatePost)

	body := jsonBody(map[string]interface{}{
		"content": "   \t\n  ",
	})
	resp := doReq(app, http.MethodPost, "/posts", body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for whitespace-only content, got %d", resp.StatusCode)
	}
}

// ---------- GetPost request parsing ----------

func TestGetPost_InvalidUUID(t *testing.T) {
	h := New(nil)
	app := testApp(http.MethodGet, "/posts/:id", h.GetPost)

	resp := doReq(app, http.MethodGet, "/posts/not-a-uuid", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- LikePost request parsing ----------

func TestLikePost_InvalidUUID(t *testing.T) {
	h := New(nil)
	app := testApp(http.MethodPost, "/posts/:id/like", h.LikePost)

	resp := doReq(app, http.MethodPost, "/posts/xyz/like", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- SavePost request parsing ----------

func TestSavePost_InvalidUUID(t *testing.T) {
	h := New(nil)
	app := testApp(http.MethodPost, "/posts/:id/save", h.SavePost)

	resp := doReq(app, http.MethodPost, "/posts/xyz/save", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- Route registration ----------

func TestPostRoutes_Exist(t *testing.T) {
	h := New(nil)
	app := testApp(http.MethodPost, "/posts", h.CreatePost)
	app.Get("/posts/feed", h.GetFeed)
	app.Get("/posts/trending", h.GetTrendingPosts)
	app.Get("/posts/search", h.SearchPosts)
	app.Get("/posts/:id", h.GetPost)
	app.Get("/posts/user/:user_id", h.GetUserPosts)
	app.Post("/posts/:id/like", h.LikePost)
	app.Post("/posts/:id/save", h.SavePost)

	routes := app.GetRoutes()
	expected := map[string]bool{
		"POST /posts":            false,
		"GET /posts/feed":        false,
		"GET /posts/trending":    false,
		"GET /posts/search":      false,
		"GET /posts/:id":         false,
		"GET /posts/user/:user_id": false,
		"POST /posts/:id/like":   false,
		"POST /posts/:id/save":   false,
	}

	for _, r := range routes {
		key := r.Method + " " + r.Path
		if _, ok := expected[key]; ok {
			expected[key] = true
		}
	}

	for path, found := range expected {
		if !found {
			t.Errorf("expected route %q to be registered", path)
		}
	}
}
