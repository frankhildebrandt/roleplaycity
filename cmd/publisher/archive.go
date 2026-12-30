//go:build unix

package main

import (
	"archive/zip"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

const (
	uploadLimit   = 1536 << 20
	expandedLimit = 3072 << 20
	entryLimit    = 512 << 20
)

var packageFile = regexp.MustCompile(`^(world/(engine|games|assets|shaders)/|client/(darwin-arm64|windows-amd64|linux-amd64)/|server/licenses/)[a-zA-Z0-9_][a-zA-Z0-9_./-]*$`)

func allowedFile(name string) bool {
	if len(name) > 240 || !fs.ValidPath(name) || strings.Contains(name, "/.") {
		return false
	}
	switch name {
	case "roleplaycity-gate", "server/roleplaycity-server", "world/LICENSE", "world/NOTICE.md", "downloads/darwin-arm64.zip", "downloads/windows-amd64.zip", "downloads/linux-amd64.zip":
		return true
	default:
		return packageFile.MatchString(name)
	}
}

// Extract regular files into a newly created, private staging directory.
func unpack(archive *os.File, dir, publicKey string) error {
	stat, err := archive.Stat()
	if err != nil {
		return err
	}
	reader, err := zip.NewReader(archive, stat.Size())
	if err != nil {
		return err
	}
	if reader.Comment != publicKey {
		return errors.New("launcher and signing key disagree")
	}
	if err := checkEntries(reader.File); err != nil {
		return err
	}
	for _, file := range reader.File {
		if err := extract(file, dir); err != nil {
			return err
		}
	}
	return nil
}

// Validate the entire table of contents before creating any files in staging.
func checkEntries(files []*zip.File) error {
	if len(files) > 18000 || len(files) == 0 {
		return errors.New("invalid file count")
	}
	remaining := uint64(expandedLimit)
	for _, file := range files {
		if !file.Mode().IsRegular() || !allowedFile(file.Name) || file.UncompressedSize64 > entryLimit || file.UncompressedSize64 > remaining {
			return errors.New("invalid release entry")
		}
		remaining -= file.UncompressedSize64
	}
	return nil
}

func extract(file *zip.File, dir string) error {
	path := filepath.Join(dir, filepath.FromSlash(file.Name))
	if err := os.MkdirAll(filepath.Dir(path), 0755); err != nil {
		return err
	}
	input, err := file.Open()
	if err != nil {
		return err
	}
	defer input.Close()
	mode := os.FileMode(0644)
	if file.Name == "roleplaycity-gate" || file.Name == "server/roleplaycity-server" {
		mode = 0755
	}
	out, err := os.OpenFile(path, os.O_CREATE|os.O_EXCL|os.O_WRONLY, mode)
	if err != nil {
		return err
	}
	n, err := io.Copy(out, io.LimitReader(input, int64(file.UncompressedSize64)+1))
	closeErr := out.Close()
	if err != nil {
		return err
	}
	if n != int64(file.UncompressedSize64) {
		return fmt.Errorf("invalid length for %s", file.Name)
	}
	return closeErr
}
