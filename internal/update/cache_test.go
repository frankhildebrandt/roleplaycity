package update

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestCacheLockRespectsCancellation(t *testing.T) {
	h := host(t)
	root, err := openCache(h.opt.CacheDir, h.opt.Platform)
	if err != nil {
		t.Fatal(err)
	}
	defer root.Close()
	lock, err := acquire(t.Context(), root)
	if err != nil {
		t.Fatal(err)
	}
	defer lock.Close()
	ctx, cancel := context.WithTimeout(t.Context(), 50*time.Millisecond)
	defer cancel()
	if _, err = Install(ctx, h.opt); !errors.Is(err, context.DeadlineExceeded) {
		t.Fatalf("lock wait: %v", err)
	}
}

func TestIncompleteStageNeverActivates(t *testing.T) {
	h := host(t)
	h.publish(1, h.script("current"))
	current := h.install()
	temp := filepath.Join(filepath.Dir(current), stage)
	if err := os.Mkdir(temp, 0700); err != nil {
		t.Fatal(err)
	}
	body, err := os.ReadFile(filepath.Join(current, receipt))
	if err != nil {
		t.Fatal(err)
	}
	if err = os.WriteFile(filepath.Join(temp, receipt), body, 0600); err != nil {
		t.Fatal(err)
	}
	h.publish(2, h.script("new"))
	h.opt.Progress = func(done, total int64) {
		if done == 0 {
			if err := os.WriteFile(filepath.Join(temp, "engine", "unexpected.lua"), []byte("ignored"), 0600); err != nil {
				t.Error(err)
			}
		}
	}
	if _, err = Install(t.Context(), h.opt); !errors.Is(err, ErrIntegrity) {
		t.Fatalf("unlisted changes: %v", err)
	}
	if _, err = os.Stat(temp); !os.IsNotExist(err) {
		t.Fatal("stage retained")
	}
	expectFile(t, current, "engine/main.lua", "current")
}

func TestUnsignedFilesAndLinks(t *testing.T) {
	h := host(t)
	h.publish(1, h.script("play"))
	current := h.install()
	out := t.TempDir()
	if err := os.Symlink(out, filepath.Join(current, "assets", "extra")); err != nil {
		t.Skip("symlinks unavailable")
	}
	if _, err := Install(t.Context(), h.opt); !errors.Is(err, ErrCache) {
		t.Fatalf("nested symlink: %v", err)
	}
	h.opt.CacheDir = filepath.Join(t.TempDir(), "link")
	if err := os.Symlink(out, h.opt.CacheDir); err != nil {
		t.Fatal(err)
	}
	if _, err := Install(t.Context(), h.opt); !errors.Is(err, ErrCache) {
		t.Fatalf("cache symlink: %v", err)
	}
	if entries, err := os.ReadDir(out); err != nil || len(entries) != 0 {
		t.Fatal("write outside cache")
	}
}

func TestAuthenticationAndRedirects(t *testing.T) {
	h := host(t)
	h.publish(1, h.script("play"))
	manifest := h.opt.Platform + "/manifest.json"
	h.code[manifest] = 302
	if _, err := Install(t.Context(), h.opt); err == nil {
		t.Fatal("redirect accepted")
	}
	h.mu.Lock()
	if h.requests["elsewhere"] != 0 {
		t.Error("redirect followed")
	}
	h.code[manifest] = 401
	h.mu.Unlock()
	if _, err := Install(t.Context(), h.opt); !errors.Is(err, ErrUnauthorized) {
		t.Fatal(err)
	}
	h.mu.Lock()
	delete(h.code, manifest)
	h.code["blobs/"+digest([]byte("play"))] = 403
	h.mu.Unlock()
	if _, err := Install(t.Context(), h.opt); !errors.Is(err, ErrUnauthorized) {
		t.Fatal(err)
	}
}

func TestOnlyOlderOwnedEditionsPruned(t *testing.T) {
	h := host(t)
	h.publish(1, h.script("old"))
	first := h.install()
	h.publish(2, h.script("current"))
	second := h.install()
	unknown := filepath.Join(filepath.Dir(first), "private.txt")
	if err := os.WriteFile(unknown, []byte("untouched"), 0600); err != nil {
		t.Fatal(err)
	}
	old := time.Now().Add(-30 * time.Hour)
	if err := os.Chtimes(second, old, old); err != nil {
		t.Fatal(err)
	}
	if h.install() != second {
		t.Fatal("current changed")
	}
	if _, err := os.Stat(first); !os.IsNotExist(err) {
		t.Fatal("old release not pruned")
	}
	expectFile(t, filepath.Dir(first), "private.txt", "untouched")
}
