package main

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

// Save only the anchor from a displayed preview of this exact script. Never write executable text from the game.
func (w workshop) save(ctx context.Context, p saveInput) (string, error) {
	code, err := w.compile(ctx, p.ID)
	if err != nil {
		return "", err
	}
	current, err := w.send(ctx, "shown "+p.ID)
	if err != nil {
		return "", err
	}
	a, b := strings.SplitN(code, "\n", 4), strings.SplitN(current, "\n", 4)
	if len(a) != 4 || len(b) != 4 || a[0] != b[0] || a[1] != b[1] || a[3] != b[3] || !strings.HasPrefix(b[2], "anchor\t") {
		return "", errors.New("Paket hat sich geändert. Erneut testen")
	}
	where := strings.ReplaceAll(strings.TrimPrefix(b[2], "anchor\t"), "\t", " ")
	dir, err := w.directory(p.ID)
	if err != nil {
		return "", err
	}
	return savePoint(dir, p, where)
}

func savePoint(dir string, p saveInput, where string) (string, error) {
	if !position.MatchString(where) {
		return "", errors.New("Kein neuer MCP-Standort in der Vorschau")
	}
	x := strings.Fields(where)
	data := fmt.Sprintf("return {x = %s, z = %s, yaw = %s, lift = %s}\n", x[0], x[1], x[2], x[3])
	f, err := os.CreateTemp(dir, ".location-*.tmp")
	if err != nil {
		return "", err
	}
	defer os.Remove(f.Name())
	_, writeErr := f.WriteString(data)
	if err = f.Close(); err != nil {
		return "", err
	}
	if writeErr != nil {
		return "", writeErr
	}
	path := filepath.Join(dir, "place.lua")
	old, err := os.ReadFile(path)
	if err != nil {
		return "", err
	}
	if strings.TrimSpace(string(old)) != strings.TrimSpace(p.Before) {
		return "", errors.New("Standort wurde inzwischen geändert. Erst Diff prüfen")
	}
	if err = os.Rename(f.Name(), path); err != nil {
		return "", err
	}
	return "packages/" + p.ID + "/place.lua\n" + data, nil
}
