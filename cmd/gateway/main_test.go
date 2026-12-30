package main

import (
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

func TestPublicSurface(t *testing.T) {
	auth, err := access.New(access.Config{BaseURL: "https://example.org", ClientID: "1", GuildID: "2", GameAddress: "127.0.0.1:27180", AdmissionsDir: t.TempDir(), IdentityKey: make([]byte, 32)})
	if err != nil {
		t.Fatal(err)
	}
	build := release.Build{Revision: strings.Repeat("a", 40), Sequence: 1, Version: release.Version{Year: 2026, Month: 12, Number: 3}}
	c := &release.Catalog{Info: release.Info{Build: build, Downloads: map[string]release.Download{
		"darwin-arm64": {SHA256: "abc", Size: 1000000}, "windows-amd64": {SHA256: "def", Size: 2000000}, "linux-amd64": {SHA256: "123", Size: 3000000},
	}}}
	c.Manifests = map[string][]byte{"darwin-arm64": []byte("first"), "windows-amd64": []byte("second"), "linux-amd64": []byte("third")}
	online := false
	mux := routes(auth, c, func() bool { return online })
	for path, want := range map[string]int{"/": 200, "/privacy": 200, "/terms": 200, "/changelog": 200, "/style.css": 200, "/healthz": 503, "/play": 401, "/update/darwin-arm64/manifest.json": 401, "/update/blobs/foo": 401, "/auth/discord/start": 400, "/auth/discord/callback": 401, "/engine/main.lua": 404, "/downloads/foo": 404, "/deploy": 404, "/downloads/RoleplayCity-darwin-arm64.zip.sha256": 200} {
		r := httptest.NewRequest("GET", "https://example.org"+path, nil)
		w := httptest.NewRecorder()
		mux.ServeHTTP(w, r)
		if w.Code != want || w.Header().Get("Referrer-Policy") != "no-referrer" {
			t.Error(path, w.Code, want)
		}
		if path == "/changelog" && (w.Header().Get("X-RoleplayCity-Revision") != build.Revision || !strings.HasPrefix(w.Body.String(), "# ")) {
			t.Error("Missing versioned release notes")
		}
		if path == "/" {
			for _, word := range []string{"RoleplayCity-darwin-arm64.zip", "RoleplayCity-windows-amd64.zip", "RoleplayCity-linux-amd64.zip", "Linux<small>x64", "Version 2026.12.3", "</html>"} {
				if !strings.Contains(w.Body.String(), word) {
					t.Error("page lacks", word)
				}
			}
		}
	}
	online = true
	w := httptest.NewRecorder()
	mux.ServeHTTP(w, httptest.NewRequest("GET", "https://example.org/healthz", nil))
	if w.Code != 200 || !strings.Contains(w.Body.String(), build.Revision) {
		t.Error(w.Code, w.Body.String())
	}
}
