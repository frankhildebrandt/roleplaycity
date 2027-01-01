//go:build unix

package main

import (
	"archive/zip"
	"bytes"
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/json"
	"fmt"
	"io"
	"maps"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

// without rewrites a full upload so that it leaves out the given files and names them in the list.
func without(t *testing.T, full []byte, files reused) []byte {
	t.Helper()
	source, err := zip.NewReader(bytes.NewReader(full), int64(len(full)))
	if err != nil {
		t.Fatal(err)
	}
	var output bytes.Buffer
	writer := zip.NewWriter(&output)
	if err = writer.SetComment(source.Comment); err != nil {
		t.Fatal(err)
	}
	list, err := writer.Create(reusedName)
	if err != nil {
		t.Fatal(err)
	}
	if err = json.NewEncoder(list).Encode(files); err != nil {
		t.Fatal(err)
	}
	for _, file := range source.File {
		if _, left := files[file.Name]; !left {
			if err = writer.Copy(file); err != nil {
				t.Fatal(err)
			}
		}
	}
	if err = writer.Close(); err != nil {
		t.Fatal(err)
	}
	return output.Bytes()
}

func TestReuse(t *testing.T) {
	pub, key, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	var build release.Build
	p := publisher{root: t.TempDir(), key: key, ready: func(release.Build) bool { return true }}
	p.auth = func(*http.Request, string) (release.Build, error) { return build, nil }
	send := func(seq uint64, archive []byte, want int) {
		t.Helper()
		build = release.Build{Revision: fmt.Sprintf("%040x", seq), Sequence: seq}
		r := httptest.NewRequest("POST", "/deploy", bytes.NewReader(archive))
		r.Header.Set("X-Release-SHA256", fmt.Sprintf("%x", sha256.Sum256(archive)))
		w := httptest.NewRecorder()
		p.receive(w, r)
		if w.Code != want {
			t.Fatalf("release %d: got %d, want %d (%s)", seq, w.Code, want, w.Body)
		}
	}
	offered := func(want int) reused {
		t.Helper()
		w := httptest.NewRecorder()
		p.offer(w, httptest.NewRequest("GET", "/deploy", nil))
		if w.Code != want {
			t.Fatalf("offer: got %d, want %d", w.Code, want)
		}
		var files reused
		if want == http.StatusOK {
			if err := json.NewDecoder(w.Body).Decode(&files); err != nil {
				t.Fatal(err)
			}
		}
		return files
	}

	icon := reused{"world/assets/roleplaycity.png": fmt.Sprintf("%x", sha256.Sum256([]byte("icon")))}
	offered(http.StatusNotFound)
	send(1, without(t, bundle(t, pub, "one", "a"), icon), 500)
	send(1, bundle(t, pub, "one", "a"), 200)

	live := offered(http.StatusOK)
	if len(live) != 6 || live["world/assets/roleplaycity.png"] != icon["world/assets/roleplaycity.png"] {
		t.Fatal(live)
	}
	kept := maps.Clone(live)
	delete(kept, "world/engine/main.lua")
	send(2, without(t, bundle(t, pub, "two", "a"), kept), 200)

	root := filepath.Join(p.root, "current")
	for name, want := range map[string]string{"world/engine/main.lua": "two", "world/assets/roleplaycity.png": "icon"} {
		if got, err := os.ReadFile(filepath.Join(root, name)); err != nil || string(got) != want {
			t.Fatal(name, err, string(got))
		}
	}
	if _, err := os.Stat(filepath.Join(root, reusedName)); !os.IsNotExist(err) {
		t.Fatal("the list must not become part of the release", err)
	}

	// The third release still works after the first, where its files came from, was pruned.
	send(3, without(t, bundle(t, pub, "three", "a"), kept), 200)
	if c, err := release.Open(root, pub); err != nil || c.Sequence != 3 {
		t.Fatal(c, err)
	}

	sum := icon["world/assets/roleplaycity.png"]
	for name, files := range map[string]reused{
		"stale checksum": {"world/engine/main.lua": live["world/engine/main.lua"]},
		"unknown file":   {"world/assets/missing.png": sum},
		"outside world":  {"server/roleplaycity-server": sum},
		"traversal":      {"world/assets/../../release.json": sum},
		"no checksum":    {"world/LICENSE": ""},
	} {
		t.Run(name, func(t *testing.T) { send(4, without(t, bundle(t, pub, "four", "a"), files), 500) })
	}
	if c, err := release.Open(root, pub); err != nil || c.Sequence != 3 {
		t.Fatal("a refused upload changed the active release", c, err)
	}
}

// A file that is both sent and reused is ambiguous. So is a list that does not come first.
func TestAmbiguousReuse(t *testing.T) {
	sum := strings.Repeat("a", 64)
	stage, previous := t.TempDir(), t.TempDir()
	for _, dir := range []string{stage, previous} {
		if err := os.MkdirAll(filepath.Join(dir, "world"), 0755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(filepath.Join(dir, "world/LICENSE"), []byte("text"), 0644); err != nil {
			t.Fatal(err)
		}
	}
	got, err := release.Fingerprint(filepath.Join(previous, "world/LICENSE"))
	if err != nil {
		t.Fatal(err)
	}
	if err := (reused{"world/LICENSE": got.SHA256}).link(previous, stage); !os.IsExist(err) {
		t.Fatal("replaced a file of the upload", err)
	}

	var output bytes.Buffer
	writer := zip.NewWriter(&output)
	for _, name := range []string{"world/LICENSE", reusedName} {
		f, err := writer.Create(name)
		if err != nil {
			t.Fatal(err)
		}
		if _, err = io.WriteString(f, `{"world/NOTICE.md":"`+sum+`"}`); err != nil {
			t.Fatal(err)
		}
	}
	if err := writer.Close(); err != nil {
		t.Fatal(err)
	}
	reader, err := zip.NewReader(bytes.NewReader(output.Bytes()), int64(output.Len()))
	if err != nil {
		t.Fatal(err)
	}
	if checkEntries(reader.File) == nil {
		t.Fatal("accepted a list behind other files")
	}
}
