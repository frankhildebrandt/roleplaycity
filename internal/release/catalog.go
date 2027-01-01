// Package release connects the signed client packages and the shared world to a single deployment.
package release

import (
	"crypto/ed25519"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"

	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

var Targets = []string{"darwin-arm64", "windows-amd64", "linux-amd64"}

type Build struct {
	Revision string  `json:"revision"`
	Sequence uint64  `json:"sequence"`
	Version  Version `json:"version,omitzero"`
}
type Download struct {
	SHA256 string `json:"sha256"`
	Size   int64  `json:"size"`
}
type Info struct {
	Build
	Downloads map[string]Download `json:"downloads"`
}
type Catalog struct {
	Info
	Root      string
	Blobs     map[string]string
	Manifests map[string][]byte
}

func Fingerprint(path string) (Download, error) {
	file, err := os.Open(path)
	if err != nil {
		return Download{}, err
	}
	defer file.Close()
	h := sha256.New()
	size, err := io.Copy(h, file)
	return Download{hex.EncodeToString(h.Sum(nil)), size}, err
}

func ReadInfo(dir string) (Info, error) {
	var info Info
	data, err := os.ReadFile(filepath.Join(dir, "release.json"))
	if err != nil {
		return info, err
	}
	err = json.Unmarshal(data, &info)
	return info, err
}

// ReadWorld lists the shared world of a signed release with the checksum of every file.
func ReadWorld(dir string, key ed25519.PublicKey) (map[string]string, error) {
	target := Targets[0]
	raw, err := os.ReadFile(filepath.Join(dir, target+".json"))
	if err != nil {
		return nil, err
	}
	m, err := update.Verify(raw, key, target)
	if err != nil {
		return nil, err
	}
	files := make(map[string]string)
	for _, f := range m.Files {
		if shared(f.Path) {
			files[f.Path] = f.SHA256
		}
	}
	return files, nil
}

func (c *Catalog) index(platform string, key ed25519.PublicKey) error {
	raw, err := os.ReadFile(filepath.Join(c.Root, platform+".json"))
	if err != nil {
		return err
	}
	m, err := update.Verify(raw, key, platform)
	if err != nil {
		return err
	}
	if m.Revision != c.Revision || m.Sequence != c.Sequence {
		return errors.New("release metadata mismatch")
	}
	for _, f := range m.Files {
		if _, ok := c.Blobs[f.SHA256]; ok {
			continue
		}
		path := filePath(c.Root, platform, f.Path)
		got, err := Fingerprint(path)
		if err != nil {
			return err
		}
		if got.SHA256 != f.SHA256 || got.Size != f.Size {
			return fmt.Errorf("invalid file: %s", f.Path)
		}
		c.Blobs[f.SHA256] = path
	}
	c.Manifests[platform] = raw
	zip, err := Fingerprint(filepath.Join(c.Root, "downloads", platform+".zip"))
	if err != nil {
		return err
	}
	if zip != c.Downloads[platform] {
		return errors.New("launcher checksum mismatch")
	}
	return nil
}

// Open pins the running gateway to its release even while the next one is activated.
func Open(root string, key ed25519.PublicKey) (*Catalog, error) {
	path, err := filepath.EvalSymlinks(root)
	if err != nil {
		return nil, err
	}
	info, err := ReadInfo(path)
	if err != nil {
		return nil, err
	}
	c := &Catalog{info, path, make(map[string]string), make(map[string][]byte)}
	for _, target := range Targets {
		if err = c.index(target, key); err != nil {
			return nil, err
		}
	}
	return c, nil
}

// shared reports whether a file belongs to the world that all platforms use, rather than to one client.
func shared(name string) bool {
	prefix, _, _ := strings.Cut(name, "/")
	switch prefix {
	case "engine", "games", "shaders", "assets", "LICENSE", "NOTICE.md":
		return true
	default:
		return false
	}
}

func filePath(root, target, name string) string {
	if shared(name) {
		return filepath.Join(root, "world", name)
	}
	return filepath.Join(root, "client", target, name)
}
