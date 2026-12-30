package update

import (
	"crypto/ed25519"
	"fmt"
	"net/http"
	"net/http/httptest"
	"runtime"
	"strings"
	"sync"
	"testing"
)

type repository struct {
	t        *testing.T
	opt      Options
	key      ed25519.PrivateKey
	mu       sync.Mutex
	data     map[string][]byte
	requests map[string]int
	code     map[string]int
}

func host(t *testing.T) *repository {
	t.Helper()
	pub, key := keys(t)
	h := &repository{t: t, key: key, code: map[string]int{}}
	srv := httptest.NewUnstartedServer(h)
	srv.EnableHTTP2 = true
	srv.StartTLS()
	t.Cleanup(srv.Close)
	platform := "darwin-arm64"
	switch runtime.GOOS {
	case "windows":
		platform = "windows-amd64"
	case "linux":
		platform = "linux-amd64"
	}
	h.opt = Options{BaseURL: srv.URL, Token: "local-fixture", Platform: platform, CacheDir: t.TempDir(), PublicKey: pub, Client: srv.Client()}
	return h
}

func (h *repository) script(code string) map[string]string {
	return map[string]string{
		binary(h.opt.Platform): "client-v1", "engine/main.lua": code, "assets/a.glb": "same-bytes",
		"assets/b.glb": "same-bytes", "shaders/sky.fs": "sky-v1", "games/linden/init.lua": "init()",
	}
}

func (h *repository) publish(sequence uint64, files map[string]string) {
	h.t.Helper()
	h.mu.Lock()
	defer h.mu.Unlock()
	m := Manifest{Platform: h.opt.Platform, Revision: fmt.Sprintf("%040x", sequence), Sequence: sequence}
	h.data = make(map[string][]byte)
	h.requests = make(map[string]int)
	for path, contents := range files {
		f := file(path, contents)
		m.Files = append(m.Files, f)
		h.data["blobs/"+f.SHA256] = []byte(contents)
	}
	body, err := Sign(m, h.key)
	if err != nil {
		h.t.Fatal(err)
	}
	h.data[m.Platform+"/manifest.json"] = body
}

func (h *repository) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	if r.Method != "GET" || r.Header.Get("Authorization") != "Bearer "+h.opt.Token ||
		!strings.HasPrefix(r.URL.Path, "/update/") || r.URL.RawQuery != "" || r.TLS == nil {
		h.t.Error("unexpected download request")
		w.WriteHeader(401)
		return
	}
	key := strings.TrimPrefix(r.URL.Path, "/update/")
	h.mu.Lock()
	h.requests[key]++
	data, ok := h.data[key]
	status := h.code[key]
	h.mu.Unlock()
	if status == 302 {
		http.Redirect(w, r, "/update/elsewhere", 302)
		return
	}
	if status != 0 {
		w.WriteHeader(status)
		return
	}
	if !ok {
		w.WriteHeader(404)
		return
	}
	w.Write(data)
}

func (h *repository) install() string {
	h.t.Helper()
	dir, err := Install(h.t.Context(), h.opt)
	if err != nil {
		h.t.Fatal(err)
	}
	return dir
}

func (h *repository) checkDownloads(contents ...string) {
	h.t.Helper()
	h.mu.Lock()
	defer h.mu.Unlock()
	seen := 0
	for name, count := range h.requests {
		if strings.HasPrefix(name, "blobs/") {
			seen += count
		}
	}
	if seen != len(contents) {
		h.t.Fatalf("unexpected blob downloads: %d, want %d", seen, len(contents))
	}
	for _, body := range contents {
		if h.requests["blobs/"+digest([]byte(body))] != 1 {
			h.t.Fatalf("missing or repeated download for %q", body)
		}
	}
}
