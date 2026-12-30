//go:build unix

package main

import (
	"archive/zip"
	"bytes"
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

func TestBuildIdentity(t *testing.T) {
	sha := strings.Repeat("a", 40)
	job := claims{Repository: repository, RepositoryID: "1513194925", OwnerID: "458175", Ref: mainRef, Event: "push", Workflow: workflow, WorkflowSHA: sha, SHA: sha, Run: "3", Attempt: "2"}
	sub := "repo:frankhildebrandt@458175/roleplaycity@1513194925:ref:" + mainRef
	if v, err := job.build(sub); err != nil || v.Revision != sha || v.Sequence != 3_000_002 {
		t.Fatal(v, err)
	}
	if _, err := job.build("repo:" + repository + ":pull_request"); err == nil {
		t.Fatal("unexpected subject")
	}
	for name, change := range map[string]func(*claims){
		"repo":      func(c *claims) { c.RepositoryID = "1" },
		"owner":     func(c *claims) { c.OwnerID = "1" },
		"event":     func(c *claims) { c.Event = "pull_request_target" },
		"branch":    func(c *claims) { c.Ref = "refs/heads/test" },
		"workflow":  func(c *claims) { c.Workflow = "another.yml" },
		"reusable":  func(c *claims) { c.JobWorkflow = "another.yml" },
		"wrong SHA": func(c *claims) { c.SHA = strings.Repeat("b", 40) },
		"overflow":  func(c *claims) { c.Attempt = "1000000" },
	} {
		c := job
		change(&c)
		if _, err := c.build(sub); err == nil {
			t.Fatal("accepted", name)
		}
	}
}

func bundle(t *testing.T, key ed25519.PublicKey, version, identity string) []byte {
	t.Helper()
	var output bytes.Buffer
	writer := zip.NewWriter(&output)
	if err := writer.SetComment(hex.EncodeToString(key)); err != nil {
		t.Fatal(err)
	}
	files := map[string]string{
		"roleplaycity-gate": "gateway", "server/roleplaycity-server": "server", "world/engine/main.lua": version,
		"world/games/linden/init.lua": "init", "world/assets/roleplaycity.png": "icon", "world/assets/launcher/lindenkai.jpg": "view",
		"world/LICENSE": "license", "world/NOTICE.md": "source",
	}
	for _, target := range release.Targets {
		binary := "roleplaycity"
		if target == "windows-amd64" {
			binary += ".exe"
		}
		files["client/"+target+"/"+binary] = target + version
		files["client/"+target+"/native.sha256"] = strings.Repeat(identity, 64) + "\n"
		files["downloads/"+target+".zip"] = "launcher" + target
	}
	for path, data := range files {
		f, err := writer.Create(path)
		if err != nil {
			t.Fatal(err)
		}
		if _, err = fmt.Fprint(f, data); err != nil {
			t.Fatal(err)
		}
	}
	if err := writer.Close(); err != nil {
		t.Fatal(err)
	}
	return output.Bytes()
}

func TestPublication(t *testing.T) {
	pub, key, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	dir := t.TempDir()
	var build release.Build
	p := publisher{root: dir, key: key, ready: func(b release.Build) bool { return b.Sequence != 3 }}
	p.auth = func(r *http.Request, digest string) (release.Build, error) {
		if r.Header.Get("Authorization") != "Bearer fixture" {
			return release.Build{}, unauthorized
		}
		return build, nil
	}
	run := func(seq uint64, archive []byte, auth string, digest string, want int) {
		t.Helper()
		build = release.Build{Revision: fmt.Sprintf("%040x", seq), Sequence: seq}
		r := httptest.NewRequest("POST", "https://example.org/deploy", bytes.NewReader(archive))
		if digest == "" {
			digest = fmt.Sprintf("%x", sha256.Sum256(archive))
		}
		r.Header.Set("X-Release-SHA256", digest)
		r.Header.Set("Authorization", auth)
		w := httptest.NewRecorder()
		p.receive(w, r)
		if w.Code != want {
			t.Fatalf("expected %d, received %d (%s)", want, w.Code, w.Body.String())
		}
	}
	before := bundle(t, pub, "initial", "a")
	run(1, before, "", "", 401)
	run(1, before, "Bearer fixture", strings.Repeat("0", 64), 400)
	if _, err = os.Stat(filepath.Join(dir, "current")); !os.IsNotExist(err) {
		t.Fatal("unexpected switch")
	}
	run(1, before, "Bearer fixture", "", 200)
	run(1, before, "Bearer fixture", "", 409)
	run(2, bundle(t, pub, "revised", "a"), "Bearer fixture", "", 200)
	root := filepath.Join(dir, "current")
	check := func(seq uint64, version, binary string) {
		t.Helper()
		c, err := release.Open(root, pub)
		if err != nil || c.Sequence != seq {
			t.Fatal(err, c)
		}
		if c.Version.Number != map[uint64]int{2: 2, 4: 3}[seq] {
			t.Fatal("only successful activations count", seq, c.Version)
		}
		for path, want := range map[string]string{"world/engine/main.lua": version, "client/windows-amd64/roleplaycity.exe": "windows-amd64" + binary} {
			got, err := os.ReadFile(filepath.Join(root, path))
			if err != nil || string(got) != want {
				t.Fatal(path, err, string(got))
			}
		}
	}
	check(2, "revised", "initial")
	run(3, bundle(t, pub, "broken", "b"), "Bearer fixture", "", 500)
	check(2, "revised", "initial")
	run(4, bundle(t, pub, "next", "c"), "Bearer fixture", "", 200)
	check(4, "next", "next")
	entries, err := os.ReadDir(filepath.Join(dir, "releases"))
	if err != nil || len(entries) != 2 {
		t.Fatal(err, entries)
	}
}

func TestUploadSize(t *testing.T) {
	p := publisher{root: t.TempDir(), auth: func(*http.Request, string) (release.Build, error) {
		return release.Build{Sequence: 1}, nil
	}}
	for size, want := range map[int64]int{2048 << 20: 400, (2048 << 20) + 1: 413} {
		r := httptest.NewRequest("POST", "/deploy", strings.NewReader("invalid archive"))
		r.ContentLength = size
		r.Header.Set("X-Release-SHA256", strings.Repeat("0", 64))
		w := httptest.NewRecorder()
		p.receive(w, r)
		if w.Code != want {
			t.Errorf("upload of %d bytes: got %d, want %d", size, w.Code, want)
		}
	}
}

func TestReleaseSizes(t *testing.T) {
	file := func(name string, size uint64) *zip.File {
		return &zip.File{FileHeader: zip.FileHeader{Name: "world/assets/" + name, UncompressedSize64: size}}
	}
	var files []*zip.File
	for i := 0; i < 8; i++ {
		files = append(files, file(fmt.Sprint(i), 512<<20))
	}
	if err := checkEntries(files); err != nil {
		t.Fatal(err)
	}
	if err := checkEntries(append(files, file("d", 1))); err == nil {
		t.Error("accepted a release larger than 4096 MiB")
	}
	if err := checkEntries([]*zip.File{file("a", 512<<20+1)}); err == nil {
		t.Error("accepted an individual file larger than 512 MiB")
	}
}

func TestPaths(t *testing.T) {
	for _, bad := range []string{"world/engine/../else", "world/engine/.hidden", "server/data", "launcher", "/root", "client/darwin-arm64/a\\b", "world/../other", "downloads/not-a-target.zip"} {
		if allowedFile(bad) {
			t.Error(bad)
		}
	}
}
