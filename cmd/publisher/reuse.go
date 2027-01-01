//go:build unix

package main

import (
	"archive/zip"
	"crypto/ed25519"
	"encoding/json"
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"strings"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

const (
	worldFolder = "world/"
	reusedName  = "reused.json"
	reusedLimit = 8 << 20
)

// reused maps files that an upload leaves out to the checksum the active release must have for them.
type reused map[string]string

// offer lists the world files of the active release, so that an upload can leave them out.
func (p *publisher) offer(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	catalog, err := release.ReadWorld(filepath.Join(p.root, "current"), p.key.Public().(ed25519.PublicKey))
	if os.IsNotExist(err) {
		http.Error(w, "No active release", http.StatusNotFound)
		return
	}
	if err != nil {
		http.Error(w, "Invalid active release", http.StatusInternalServerError)
		return
	}
	files := make(reused, len(catalog))
	for name, sum := range catalog {
		files[worldFolder+name] = sum
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(files)
}

func readReused(file *zip.File) (reused, error) {
	if !file.Mode().IsRegular() || file.UncompressedSize64 > reusedLimit {
		return nil, fmt.Errorf("invalid %s", reusedName)
	}
	input, err := file.Open()
	if err != nil {
		return nil, err
	}
	defer input.Close()
	var files reused
	if err := json.NewDecoder(input).Decode(&files); err != nil {
		return nil, err
	}
	for name, sum := range files {
		if !strings.HasPrefix(name, worldFolder) || !allowedFile(name) || !digestPattern.MatchString(sum) {
			return nil, fmt.Errorf("invalid entry in %s", reusedName)
		}
	}
	return files, nil
}

// link takes the files over from the previous release without copying them. Releases are never changed after activation.
func (files reused) link(previous, stage string) error {
	if len(files) > 0 && previous == "" {
		return fmt.Errorf("no release to reuse files from")
	}
	for name, sum := range files {
		source, target := filepath.Join(previous, name), filepath.Join(stage, name)
		got, err := release.Fingerprint(source)
		if err != nil {
			return err
		}
		if got.SHA256 != sum {
			return fmt.Errorf("active release has another version of %s", name)
		}
		if err := os.MkdirAll(filepath.Dir(target), 0755); err != nil {
			return err
		}
		if err := os.Link(source, target); err != nil {
			return err
		}
	}
	return nil
}
