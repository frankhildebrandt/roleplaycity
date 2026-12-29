package main

import (
	"context"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"time"
)

var (
	validID  = regexp.MustCompile("^[a-z][a-z0-9_]{0,23}$")
	position = regexp.MustCompile("^-?[0-9]+[.][0-9]{3} -?[0-9]+[.][0-9]{3} -?[0-9]+[.][0-9]{2} -?[0-9]+[.][0-9]{3}$")
)

func (w workshop) directory(id string) (string, error) {
	if !validID.MatchString(id) {
		return "", errors.New("Ungültige Paketkennung")
	}
	dir := filepath.Join(w.root, "packages", id)
	for _, name := range []string{filepath.Dir(dir), dir, filepath.Join(dir, "place.lua"), filepath.Join(dir, "main.lua")} {
		info, err := os.Lstat(name)
		if err != nil {
			return "", err
		}
		if info.Mode()&os.ModeSymlink != 0 {
			return "", errors.New("Paketdateien dürfen keine Verweise sein")
		}
		if name != dir && name != filepath.Dir(dir) && (!info.Mode().IsRegular() || info.Size() > 32768) {
			return "", fmt.Errorf("Erwartet Lua-Quelltext bis 32 KiB in %s", name)
		}
	}
	return dir, nil
}

// Use exactly the same recipe compiler as the workshop. Run only trusted local project sources.
func (w workshop) compile(ctx context.Context, id string) (string, error) {
	if _, err := w.directory(id); err != nil {
		return "", err
	}
	ctx, cancel := context.WithTimeout(ctx, 4*time.Second)
	defer cancel()
	cmd := exec.CommandContext(ctx, w.game, "checkpack", id)
	cmd.Dir = w.root
	out, err := cmd.Output()
	if err != nil {
		if exit := new(exec.ExitError); errors.As(err, &exit) {
			return "", fmt.Errorf("Paket %s: %.1024s", id, strings.TrimSpace(string(exit.Stderr)))
		}
		return "", fmt.Errorf("Lokalen Client bauen: %w", err)
	}
	code := strings.ReplaceAll(string(out), "\r\n", "\n")
	if len(code) > 4096 || !strings.HasPrefix(code, "package\t1\t"+id+"\t") {
		return "", errors.New("Versionskonflikt oder ungültige Paketdaten")
	}
	return code, nil
}

func (w workshop) preview(ctx context.Context, p previewInput) (string, error) {
	code, err := w.compile(ctx, p.ID)
	if err != nil {
		return "", err
	}
	if p.At != "" && p.At != "file" {
		if p.At != "feet" && p.At != "ahead" && p.At != "aim" {
			return "", errors.New("Ort muss file, feet, ahead oder aim sein")
		}
		where, err := w.send(ctx, "anchor "+p.At)
		if err != nil {
			return "", err
		}
		if !position.MatchString(where) {
			return "", errors.New("Ungültige Position")
		}
		rows := strings.Split(code, "\n")
		if len(rows) < 3 || !strings.HasPrefix(rows[2], "anchor\t") {
			return "", errors.New("Standort fehlt")
		}
		rows[2] = "anchor\t" + strings.ReplaceAll(where, " ", "\t")
		code = strings.Join(rows, "\n")
	}
	result, err := w.send(ctx, "put\n"+code)
	if err != nil {
		return "", err
	}
	return result + "\n" + code, nil
}
