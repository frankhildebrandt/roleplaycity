package update

import (
	"bytes"
	"io/fs"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

// Set RPC_TEST_CLIENT_ROOT to a locally built package with its runtime assets.
func TestPackagedClient(t *testing.T) {
	source := os.Getenv("RPC_TEST_CLIENT_ROOT")
	if source == "" {
		t.Skip("set RPC_TEST_CLIENT_ROOT to exercise a native build")
	}
	h := host(t)
	h.requests = make(map[string]int)
	h.data = make(map[string][]byte)
	m := Manifest{Platform: h.opt.Platform, Revision: strings.Repeat("a", 40), Sequence: 1}
	var size int64
	err := fs.WalkDir(os.DirFS(source), ".", func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() {
			if path != "." && !allowed(path+"/file", m.Platform) {
				return fs.SkipDir
			}
			return nil
		}
		if !allowed(path, m.Platform) || strings.HasPrefix(d.Name(), ".") {
			return nil
		}
		data, err := os.ReadFile(filepath.Join(source, path))
		if err != nil {
			return err
		}
		sum := digest(data)
		h.data["blobs/"+sum] = data
		size += int64(len(data))
		m.Files = append(m.Files, File{Path: path, Size: int64(len(data)), SHA256: sum})
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	sign := func() {
		h.mu.Lock()
		defer h.mu.Unlock()
		body, err := Sign(m, h.key)
		if err != nil {
			t.Fatal(err)
		}
		h.data[m.Platform+"/manifest.json"] = body
		h.requests = make(map[string]int)
	}
	sign()
	first := h.install()
	if h.install() != first {
		t.Fatal("cache miss on identical release")
	}
	t.Logf("%d packaged files, %d bytes", len(m.Files), size)
	m.Sequence++
	m.Revision = strings.Repeat("b", 40)
	var changed string
	for i, f := range m.Files {
		if f.Path == "engine/main.lua" {
			changed = string(h.data["blobs/"+f.SHA256]) + "\n-- Update fixture\n"
			m.Files[i] = file(f.Path, changed)
			h.data["blobs/"+m.Files[i].SHA256] = []byte(changed)
		}
	}
	sign()
	latest := h.install()
	h.checkDownloads(changed)
	cmd := exec.CommandContext(t.Context(), filepath.Join(latest, binary(m.Platform)), "--help")
	cmd.Dir = latest
	if out, err := cmd.CombinedOutput(); err != nil || !bytes.Contains(out, []byte("roleplaycity client")) {
		t.Fatalf("installed native client: %v, %s", err, out)
	}
}
