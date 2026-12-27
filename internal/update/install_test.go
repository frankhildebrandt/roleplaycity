package update

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"slices"
	"sync"
	"testing"
)

func expectFile(t *testing.T, dir, path, text string) {
	t.Helper()
	body, err := os.ReadFile(filepath.Join(dir, path))
	if err != nil || string(body) != text {
		t.Fatalf("file %s mismatch: %v", path, err)
	}
}

func TestIncrementalUpdates(t *testing.T) {
	h := host(t)
	files := h.script("v1()")
	h.publish(1, files)
	var progress []int64
	var needed int64
	h.opt.Progress = func(done, total int64) {
		if done > total {
			t.Error("progress overflow")
		}
		progress = append(progress, done)
		needed = total
	}
	first := h.install()
	if !filepath.IsAbs(first) {
		t.Fatal("non-absolute game directory")
	}
	h.checkDownloads("client-v1", "same-bytes", "v1()", "sky-v1", "init()")
	if !slices.IsSorted(progress) || progress[0] != 0 || progress[len(progress)-1] != needed || needed != 35 {
		t.Fatalf("invalid byte progress: %v, %d", progress, needed)
	}
	for path, body := range files {
		expectFile(t, first, path, body)
	}
	progress = nil
	h.publish(1, files)
	if h.install() != first || needed != 0 || !slices.Equal(progress, []int64{0}) {
		t.Fatal("same version was reinstalled")
	}
	h.checkDownloads()

	files["engine/main.lua"] = "v2()"
	h.publish(2, files)
	progress = nil
	second := h.install()
	if second == first || needed != 4 {
		t.Fatalf("Lua update is not isolated: %d bytes", needed)
	}
	h.checkDownloads("v2()")
	expectFile(t, first, "engine/main.lua", "v1()")
	expectFile(t, second, "engine/main.lua", "v2()")
	delete(files, "assets/b.glb")
	files["assets/renamed.glb"] = files["assets/a.glb"]
	h.publish(3, files)
	third := h.install()
	h.checkDownloads()
	if _, err := os.Stat(filepath.Join(third, "assets/b.glb")); !os.IsNotExist(err) {
		t.Fatal("obsolete file retained")
	}
	expectFile(t, third, "assets/renamed.glb", "same-bytes")

	files[binary(h.opt.Platform)] = "client-v2"
	h.publish(4, files)
	fourth := h.install()
	h.checkDownloads("client-v2")
	expectFile(t, fourth, binary(h.opt.Platform), "client-v2")
}

func TestLocalCorruptionIsRepaired(t *testing.T) {
	h := host(t)
	files := h.script("v1()")
	h.publish(5, files)
	first := h.install()
	if err := os.WriteFile(filepath.Join(first, "engine/main.lua"), []byte("no()"), 0600); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(first, "engine/extra.lua"), []byte("ignored"), 0600); err != nil {
		t.Fatal(err)
	}
	h.publish(5, files)
	repaired := h.install()
	if repaired == first {
		t.Fatal("corrupt version reused")
	}
	expectFile(t, repaired, "engine/main.lua", "v1()")
	h.checkDownloads("v1()")
	if _, err := os.Stat(filepath.Join(repaired, "engine/extra.lua")); !os.IsNotExist(err) {
		t.Fatal("extra file executed")
	}
	if h.install() != repaired {
		t.Fatal("repeat repair")
	}
}

func TestFailedOrOlderUpdatesKeepCurrent(t *testing.T) {
	h := host(t)
	h.publish(9, h.script("current"))
	current := h.install()
	refuse := func(ctx context.Context, want error) {
		t.Helper()
		dir, err := Install(ctx, h.opt)
		if dir != "" || !errors.Is(err, want) {
			t.Fatalf("expected %v, got %v", want, err)
		}
		if _, err = os.Stat(filepath.Join(filepath.Dir(current), stage)); !os.IsNotExist(err) {
			t.Fatal("stale stage")
		}
		expectFile(t, current, "engine/main.lua", "current")
	}
	h.publish(8, h.script("old"))
	refuse(t.Context(), ErrDowngrade)
	h.publish(9, h.script("different"))
	refuse(t.Context(), ErrDowngrade)
	h.publish(10, h.script("next"))
	h.data["blobs/"+digest([]byte("next"))] = []byte("oops")
	refuse(t.Context(), ErrIntegrity)
	h.publish(10, h.script("next"))
	ctx, cancel := context.WithCancel(t.Context())
	defer cancel()
	h.opt.Progress = func(done, total int64) {
		if done > 0 {
			cancel()
		}
	}
	refuse(ctx, context.Canceled)
	h.opt.Progress = nil
	h.publish(9, h.script("current"))
	if h.install() != current {
		t.Fatal("failed upgrade changed current version")
	}
}

func TestConcurrentInstall(t *testing.T) {
	h := host(t)
	h.publish(12, h.script("version"))
	dirs := make(chan string, 6)
	var wg sync.WaitGroup
	for range cap(dirs) {
		wg.Go(func() {
			path, err := Install(t.Context(), h.opt)
			if err != nil {
				t.Error(err)
			}
			dirs <- path
		})
	}
	wg.Wait()
	close(dirs)
	first := <-dirs
	for path := range dirs {
		if path == "" || path != first {
			t.Error("inconsistent editions")
		}
	}
	h.checkDownloads("client-v1", "same-bytes", "version", "sky-v1", "init()")
}
