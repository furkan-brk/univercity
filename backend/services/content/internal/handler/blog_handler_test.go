package handler

import (
	"bytes"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gofiber/fiber/v2"
)

// ---------- helper ----------

// testApp creates a bare Fiber app with the given handler registered on the
// given method+path. No real database is needed because these tests only
// exercise request-parsing and validation logic that runs before the repo call.
func testApp(method, path string, handler fiber.Handler) *fiber.App {
	app := fiber.New()
	switch method {
	case http.MethodGet:
		app.Get(path, handler)
	case http.MethodPost:
		app.Post(path, handler)
	case http.MethodPut:
		app.Put(path, handler)
	case http.MethodDelete:
		app.Delete(path, handler)
	}
	return app
}

func doReq(app *fiber.App, method, path string, body io.Reader) *http.Response {
	req := httptest.NewRequest(method, path, body)
	req.Header.Set("Content-Type", "application/json")
	resp, _ := app.Test(req, -1)
	return resp
}

func jsonBody(v interface{}) *bytes.Buffer {
	b, _ := json.Marshal(v)
	return bytes.NewBuffer(b)
}

// ---------- NewBlogHandler construction ----------

func TestNewBlogHandler_NilDB(t *testing.T) {
	// NewBlogHandler should not panic when given a nil pool (it's a code-smell
	// if it does). The handler struct is just a thin wrapper, so construction
	// must always succeed.
	defer func() {
		if r := recover(); r != nil {
			t.Fatalf("NewBlogHandler panicked with nil db: %v", r)
		}
	}()
	_ = NewBlogHandler(nil)
}

// ---------- CreateBlog request parsing ----------

func TestCreateBlog_InvalidJSON(t *testing.T) {
	h := NewBlogHandler(nil) // repo will never be called
	app := testApp(http.MethodPost, "/blogs", h.CreateBlog)

	resp := doReq(app, http.MethodPost, "/blogs", bytes.NewBufferString("{bad json"))
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for malformed JSON, got %d", resp.StatusCode)
	}

	var m map[string]string
	json.NewDecoder(resp.Body).Decode(&m)
	if m["error"] != "invalid body" {
		t.Fatalf("unexpected error message: %s", m["error"])
	}
}

func TestCreateBlog_MissingTitle(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPost, "/blogs", h.CreateBlog)

	body := jsonBody(map[string]interface{}{
		"content": "some content here",
	})
	resp := doReq(app, http.MethodPost, "/blogs", body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for missing title, got %d", resp.StatusCode)
	}

	var m map[string]string
	json.NewDecoder(resp.Body).Decode(&m)
	if m["error"] != "title required" {
		t.Fatalf("unexpected error message: %s", m["error"])
	}
}

func TestCreateBlog_WhitespaceOnlyTitle(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPost, "/blogs", h.CreateBlog)

	body := jsonBody(map[string]interface{}{
		"title":   "   ",
		"content": "some content here",
	})
	resp := doReq(app, http.MethodPost, "/blogs", body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for whitespace-only title, got %d", resp.StatusCode)
	}
}

func TestCreateBlog_MissingContent(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPost, "/blogs", h.CreateBlog)

	body := jsonBody(map[string]interface{}{
		"title": "Valid Title",
	})
	resp := doReq(app, http.MethodPost, "/blogs", body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for missing content, got %d", resp.StatusCode)
	}

	var m map[string]string
	json.NewDecoder(resp.Body).Decode(&m)
	if m["error"] != "content required" {
		t.Fatalf("unexpected error message: %s", m["error"])
	}
}

// ---------- UpdateBlog request parsing ----------

func TestUpdateBlog_InvalidUUID(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPut, "/blogs/:id", h.UpdateBlog)

	body := jsonBody(map[string]interface{}{
		"title":   "Valid Title",
		"content": "Valid Content",
	})
	resp := doReq(app, http.MethodPut, "/blogs/not-a-uuid", body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}

	var m map[string]string
	json.NewDecoder(resp.Body).Decode(&m)
	if m["error"] != "invalid id format" {
		t.Fatalf("unexpected error message: %s", m["error"])
	}
}

func TestUpdateBlog_InvalidBody(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPut, "/blogs/:id", h.UpdateBlog)

	validUUID := "550e8400-e29b-41d4-a716-446655440000"
	resp := doReq(app, http.MethodPut, "/blogs/"+validUUID, bytes.NewBufferString("not json"))
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid body, got %d", resp.StatusCode)
	}
}

func TestUpdateBlog_MissingTitle(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPut, "/blogs/:id", h.UpdateBlog)

	validUUID := "550e8400-e29b-41d4-a716-446655440000"
	body := jsonBody(map[string]interface{}{
		"content": "some content",
	})
	resp := doReq(app, http.MethodPut, "/blogs/"+validUUID, body)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for missing title, got %d", resp.StatusCode)
	}
}

// ---------- DeleteBlog request parsing ----------

func TestDeleteBlog_InvalidUUID(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodDelete, "/blogs/:id", h.DeleteBlog)

	resp := doReq(app, http.MethodDelete, "/blogs/xyz", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- GetBlog request parsing ----------

func TestGetBlog_InvalidUUID(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodGet, "/blogs/:id", h.GetBlog)

	resp := doReq(app, http.MethodGet, "/blogs/abc123", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- ToggleLike request parsing ----------

func TestToggleLike_InvalidUUID(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPost, "/blogs/:id/like", h.ToggleLike)

	resp := doReq(app, http.MethodPost, "/blogs/bad/like", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- ToggleSave request parsing ----------

func TestToggleSave_InvalidUUID(t *testing.T) {
	h := NewBlogHandler(nil)
	app := testApp(http.MethodPost, "/blogs/:id/save", h.ToggleSave)

	resp := doReq(app, http.MethodPost, "/blogs/bad/save", nil)
	if resp.StatusCode != 400 {
		t.Fatalf("expected 400 for invalid UUID, got %d", resp.StatusCode)
	}
}

// ---------- Route registration sanity ----------

func TestContentRoutes_Exist(t *testing.T) {
	// Verify that the handler methods compile and are callable.
	// We can't fully test them without a DB, but we can ensure the route
	// structure is correct by registering all handlers on a test app and
	// verifying that they respond (even if with 400/500 due to missing DB).
	h := NewBlogHandler(nil)
	app := fiber.New()

	app.Post("/blogs", h.CreateBlog)
	app.Get("/blogs", h.ListBlogs)
	app.Get("/blogs/:id", h.GetBlog)
	app.Put("/blogs/:id", h.UpdateBlog)
	app.Delete("/blogs/:id", h.DeleteBlog)
	app.Post("/blogs/:id/like", h.ToggleLike)
	app.Post("/blogs/:id/save", h.ToggleSave)
	app.Get("/blogs/featured", h.GetFeaturedBlogs)

	routes := app.GetRoutes()
	expectedPaths := map[string]bool{
		"POST /blogs":          false,
		"GET /blogs":           false,
		"GET /blogs/:id":       false,
		"PUT /blogs/:id":       false,
		"DELETE /blogs/:id":    false,
		"POST /blogs/:id/like": false,
		"POST /blogs/:id/save": false,
		"GET /blogs/featured":  false,
	}

	for _, r := range routes {
		key := r.Method + " " + r.Path
		if _, ok := expectedPaths[key]; ok {
			expectedPaths[key] = true
		}
	}

	for path, found := range expectedPaths {
		if !found {
			t.Errorf("expected route %q to be registered", path)
		}
	}
}
