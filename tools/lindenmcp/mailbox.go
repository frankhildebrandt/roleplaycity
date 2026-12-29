package main

import (
	"context"
	"crypto/rand"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"time"
)

// Publish one complete request, without overwriting an in-flight call from a second editor.
func (w workshop) send(ctx context.Context, payload string) (string, error) {
	return w.exchange(ctx, payload, nil)
}

func (w workshop) exchange(ctx context.Context, payload string, snapshot func(string) error) (string, error) {
	if len(payload) > 4140 {
		return "", errors.New("Anfrage zu groß")
	}
	if err := os.MkdirAll(w.dir, 0700); err != nil {
		return "", err
	}
	id := randomID()
	if snapshot != nil {
		dir := filepath.Join(w.dir, "probe-"+id)
		if err := os.Mkdir(dir, 0700); err != nil {
			return "", err
		}
		defer os.RemoveAll(dir)
		if err := snapshot(dir); err != nil {
			return "", err
		}
	}
	return w.request(ctx, id, payload)
}

func (w workshop) request(ctx context.Context, id, payload string) (string, error) {
	temporary := filepath.Join(w.dir, "edit-"+id)
	path := filepath.Join(w.dir, "request")
	reply := filepath.Join(w.dir, "reply-"+id)
	message := fmt.Sprintf("%s %d\n%s", id, time.Now().UnixMilli(), payload)
	if err := os.WriteFile(temporary, []byte(message), 0600); err != nil {
		return "", err
	}
	defer os.Remove(temporary)
	if err := os.Link(temporary, path); err != nil {
		if errors.Is(err, os.ErrExist) {
			return "", fmt.Errorf("Eine andere Anfrage läuft. Falls die Werkstatt beendet wurde, %s prüfen", path)
		}
		return "", err
	}
	defer os.Remove(path)
	defer os.Remove(reply)
	ctx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	ticker := time.NewTicker(35 * time.Millisecond)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return "", errors.New("Keine Antwort. M im Solo-Labor, in der Bauansicht oder unter F5 → Lua drücken")
		case <-ticker.C:
			f, err := os.Open(reply)
			if errors.Is(err, os.ErrNotExist) {
				continue
			}
			if err != nil {
				return "", err
			}
			data, err := io.ReadAll(io.LimitReader(f, 8193))
			f.Close()
			if err != nil {
				return "", err
			}
			state, body, ok := strings.Cut(string(data), "\n")
			if !ok || len(data) > 8192 {
				return "", errors.New("Ungültige Spielantwort")
			}
			if state != "ok" {
				return "", errors.New(body)
			}
			return body, nil
		}
	}
}

func randomID() string {
	var id [16]byte
	rand.Read(id[:])
	return fmt.Sprintf("%x", id)
}
