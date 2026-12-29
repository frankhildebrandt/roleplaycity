package main

import (
	"errors"
	"io"
	"os"
	"path/filepath"
	"strings"
)

// Use only project-owned regular files. No user-supplied path is part of the tool interface.
func (w workshop) readSource(path string, limit int64) ([]byte, error) {
	root, err := os.OpenRoot(w.root)
	if err != nil {
		return nil, err
	}
	defer root.Close()
	part := ""
	for _, piece := range strings.Split(filepath.Clean(path), string(filepath.Separator)) {
		part = filepath.Join(part, piece)
		info, err := root.Lstat(part)
		if err != nil {
			return nil, err
		}
		if info.Mode()&os.ModeSymlink != 0 || part == path && !info.Mode().IsRegular() {
			return nil, errors.New("Nur reguläre Projektdateien ohne Verweise laden")
		}
	}
	file, err := root.Open(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	data, err := io.ReadAll(io.LimitReader(file, limit+1))
	if err != nil {
		return nil, err
	}
	if len(data) == 0 || int64(len(data)) > limit {
		return nil, errors.New("Leere oder zu große Projektdatei")
	}
	return data, nil
}

func (w workshop) snapshot(source string, names ...string) func(string) error {
	return func(folder string) error {
		for _, name := range names {
			var limit int64 = 32 << 10
			switch name {
			case "manifest.lua":
				limit = 512 << 10
			case "model.glb":
				limit = 64 << 20
			}
			data, err := w.readSource(filepath.Join(source, name), limit)
			if err != nil {
				return err
			}
			if err := os.WriteFile(filepath.Join(folder, name), data, 0600); err != nil {
				return err
			}
		}
		return nil
	}
}
