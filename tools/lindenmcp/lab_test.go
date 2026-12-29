package main

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestProbeFiles(t *testing.T) {
	w := workshop{root: t.TempDir(), dir: t.TempDir()}
	path := filepath.Join("packages", "lotse")
	source := filepath.Join(w.root, path, "labor.lua")
	writeFile(t, source, "return function() end")
	writeFile(t, filepath.Join(w.root, path, "place.lua"), "return {x=2,z=3}")
	writeFile(t, filepath.Join(w.root, path, "unrelated"), "unrelated")
	info, err := w.list(t.Context(), empty{})
	if err != nil || !strings.Contains(info, "labor.lua") || strings.Contains(info, "unrelated") {
		t.Fatalf("unexpected source list %s, %v", info, err)
	}
	target := t.TempDir()
	stage := w.snapshot(path, "labor.lua", "place.lua")
	if err := stage(target); err != nil {
		t.Fatal(err)
	}
	writeFile(t, source, "return false")
	data, err := os.ReadFile(filepath.Join(target, "labor.lua"))
	if err != nil || string(data) != "return function() end" {
		t.Fatalf("staging changed %q, %v", data, err)
	}
	entries, err := os.ReadDir(target)
	if err != nil || len(entries) != 2 {
		t.Fatalf("copied unrelated files %v %v", entries, err)
	}
	for _, bad := range []string{"", strings.Repeat("a", 32769)} {
		writeFile(t, source, bad)
		if err := stage(t.TempDir()); err == nil {
			t.Fatal("invalid source accepted")
		}
		if _, err := w.reload(t.Context(), scriptInput{ID: "lotse"}); err == nil {
			t.Fatal("invalid request sent")
		}
		files, err := os.ReadDir(w.dir)
		if err != nil || len(files) != 0 {
			t.Fatalf("stale mailbox after failed copy: %v, %v", files, err)
		}
	}
}

func TestProbeRejectsFileLinks(t *testing.T) {
	w := workshop{root: t.TempDir()}
	writeFile(t, filepath.Join(w.root, "other", "test"), "return 1")
	if err := os.Symlink("other", filepath.Join(w.root, "link")); err != nil {
		t.Skip(err)
	}
	if err := os.Symlink(filepath.Join("other", "test"), filepath.Join(w.root, "script")); err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"script", filepath.Join("link", "test"), "other"} {
		if _, err := w.readSource(name, 32768); err == nil {
			t.Fatalf("accepted %q", name)
		}
	}
}

func TestProbeNames(t *testing.T) {
	w := workshop{root: t.TempDir(), dir: filepath.Join(t.TempDir(), "mailbox")}
	ctx := t.Context()
	for _, id := range []string{"", "../file", "a b", "a/b", "a\\b", "a\n", "1", "A", strings.Repeat("a", 97)} {
		if _, err := w.model(ctx, modelInput{ID: id}); err == nil {
			t.Fatal(id)
		}
		if _, err := w.reload(ctx, scriptInput{ID: id}); err == nil {
			t.Fatal(id)
		}
		if _, err := w.saveLab(ctx, saveInput{ID: id}); err == nil {
			t.Fatal(id)
		}
		if _, err := w.event(ctx, eventInput{Name: id}); err == nil {
			t.Fatal(id)
		}
	}
	for _, value := range []string{"enter\nreset", "alarm\u0000", strings.Repeat("a", 257)} {
		if _, err := w.event(ctx, eventInput{Name: "use", Value: value}); err == nil {
			t.Fatal("bad event")
		}
	}
	if _, err := w.reload(ctx, scriptInput{ID: "lotse", At: "root"}); err == nil {
		t.Fatal("bad anchor")
	}
	for _, r := range []int{-1, 129} {
		if _, err := w.nearby(ctx, nearbyInput{Radius: r}); err == nil {
			t.Fatal(r)
		}
	}
	if _, err := os.Stat(w.dir); !os.IsNotExist(err) {
		t.Fatal("opened the mailbox")
	}
}
