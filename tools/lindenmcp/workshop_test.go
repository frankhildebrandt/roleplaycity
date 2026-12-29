package main

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

func writeFile(t *testing.T, path, text string) {
	t.Helper()
	if err := os.MkdirAll(filepath.Dir(path), 0700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, []byte(text), 0600); err != nil {
		t.Fatal(err)
	}
}

func TestPackages(t *testing.T) {
	w := workshop{root: t.TempDir()}
	dir := filepath.Join(w.root, "packages", "kiosk")
	for _, id := range []string{"", "../kiosk", "kiosk/..", "Kiosk", "kiosk.lua", "kiosk\n", strings.Repeat("x", 25)} {
		if _, err := w.directory(id); err == nil || validID.MatchString(id) {
			t.Fatalf("accepted %q", id)
		}
	}
	writeFile(t, filepath.Join(dir, "main.lua"), "return {}")
	if _, err := w.directory("kiosk"); err == nil {
		t.Fatal("missing location")
	}
	writeFile(t, filepath.Join(dir, "place.lua"), "return {}")
	if got, err := w.directory("kiosk"); err != nil || got != dir {
		t.Fatal(got, err)
	}
	if text, err := w.list(t.Context(), empty{}); err != nil || !strings.Contains(text, "kiosk/") {
		t.Fatal(text, err)
	}
	writeFile(t, filepath.Join(dir, "main.lua"), strings.Repeat("x", 32769))
	if _, err := w.directory("kiosk"); err == nil {
		t.Fatal("oversized code")
	}
}

func TestLinks(t *testing.T) {
	w := workshop{root: t.TempDir()}
	dir := filepath.Join(w.root, "packages", "link")
	file := filepath.Join(dir, "main.lua")
	writeFile(t, file, "return {}")
	if err := os.Symlink(file, filepath.Join(dir, "place.lua")); err != nil {
		t.Skip(err)
	}
	if _, err := w.directory("link"); err == nil {
		t.Fatal("symlink accepted")
	}
}

func TestMailbox(t *testing.T) {
	w := workshop{dir: t.TempDir()}
	path := filepath.Join(w.dir, "request")
	call := func() <-chan error {
		done := make(chan error, 1)
		go func() {
			out, err := w.send(t.Context(), "status")
			if err == nil && out != "ready" {
				t.Errorf("unexpected response %q", out)
			}
			done <- err
		}()
		return done
	}
	done := call()
	deadline := time.Now().Add(4 * time.Second)
	var data []byte
	for len(data) == 0 && time.Now().Before(deadline) {
		data, _ = os.ReadFile(path)
		time.Sleep(time.Millisecond)
	}
	lines := strings.Split(string(data), "\n")
	if len(lines) != 2 || lines[1] != "status" {
		t.Fatal(lines)
	}
	id, stamp, _ := strings.Cut(lines[0], " ")
	if len(id) != 32 || len(stamp) != 13 {
		t.Fatal(lines)
	}
	if _, err := w.send(t.Context(), "reset"); err == nil {
		t.Fatal("overwritten request")
	}
	if now, err := os.ReadFile(path); err != nil || string(now) != string(data) {
		t.Fatal("request changed")
	}
	temp := filepath.Join(w.dir, "preview")
	writeFile(t, temp, "ok\nready")
	if err := os.Rename(temp, filepath.Join(w.dir, "reply-"+id)); err != nil {
		t.Fatal(err)
	}
	if err := <-done; err != nil {
		t.Fatal(err)
	}
	wait, cancel := context.WithTimeout(t.Context(), 75*time.Millisecond)
	defer cancel()
	if _, err := w.send(wait, "status"); err == nil {
		t.Fatal("expected timeout")
	}
	if files, err := os.ReadDir(w.dir); err != nil || len(files) != 0 {
		t.Fatal(files, err)
	}
}

func TestLocation(t *testing.T) {
	if !position.MatchString("20.234 -12.012 -11.12 3.000") {
		t.Fatal("valid position refused")
	}
	for _, v := range []string{"nan nan nan nan", "1 2 3 4", "0.000 0.000 0.00 0.000\nreturn 1"} {
		if position.MatchString(v) {
			t.Fatal(v)
		}
	}
}
