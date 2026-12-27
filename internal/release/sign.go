package release

import (
	"bytes"
	"crypto/ed25519"
	"encoding/json"
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"strings"

	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

// Keep the exact native binaries when only the world or Lua scripts changed.
// Current runtime notices include the source URL for this release.
func reuseNative(dir, old string) error {
	identity, err := os.ReadFile(filepath.Join(dir, "native.sha256"))
	if err != nil {
		return err
	}
	if len(strings.TrimSpace(string(identity))) != 64 {
		return errors.New("invalid build fingerprint")
	}
	if old == "" {
		return nil
	}
	before, err := os.ReadFile(filepath.Join(old, "native.sha256"))
	if err != nil || !bytes.Equal(before, identity) {
		return nil
	}
	entries, err := os.ReadDir(dir)
	if err != nil {
		return err
	}
	for _, child := range entries {
		name := child.Name()
		if child.IsDir() || name == "native.sha256" {
			continue
		}
		src, dst := filepath.Join(old, name), filepath.Join(dir, name)
		if err := os.Link(src, dst+".previous"); err != nil {
			return err
		}
		if err := os.Rename(dst+".previous", dst); err != nil {
			return err
		}
	}
	return nil
}

func inventory(dir string) ([]update.File, error) {
	var files []update.File
	err := filepath.WalkDir(dir, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() {
			return nil
		}
		name, err := filepath.Rel(dir, path)
		if err != nil {
			return err
		}
		if name == "native.sha256" {
			return nil
		}
		if !d.Type().IsRegular() {
			return errors.New("non-regular package file")
		}
		data, err := Fingerprint(path)
		if err != nil {
			return err
		}
		files = append(files, update.File{Path: filepath.ToSlash(name), Size: data.Size, SHA256: data.SHA256})
		return nil
	})
	return files, err
}

func Prepare(root, old string, build Build, key ed25519.PrivateKey) error {
	info := Info{Build: build, Downloads: make(map[string]Download)}
	for _, required := range []string{"roleplaycity-gate", "server/roleplaycity-server", "world/engine/main.lua", "world/games/linden/init.lua", "world/assets/roleplaycity.png", "world/assets/launcher/lindenkai.jpg", "world/LICENSE", "world/NOTICE.md"} {
		st, err := os.Stat(filepath.Join(root, required))
		if err != nil || !st.Mode().IsRegular() || st.Size() == 0 {
			return errors.New("missing " + required)
		}
	}
	content, err := inventory(filepath.Join(root, "world"))
	if err != nil {
		return err
	}
	for _, target := range Targets {
		previous := ""
		if old != "" {
			previous = filepath.Join(old, "client", target)
		}
		client := filepath.Join(root, "client", target)
		if err := reuseNative(client, previous); err != nil {
			return err
		}
		native, err := inventory(client)
		if err != nil {
			return err
		}
		manifest := update.Manifest{Platform: target, Revision: build.Revision, Sequence: build.Sequence, Files: append(native, content...)}
		signed, err := update.Sign(manifest, key)
		if err != nil {
			return err
		}
		if err = os.WriteFile(filepath.Join(root, target+".json"), signed, 0644); err != nil {
			return err
		}
		zip, err := Fingerprint(filepath.Join(root, "downloads", target+".zip"))
		if err != nil {
			return err
		}
		info.Downloads[target] = zip
	}
	data, err := json.Marshal(info)
	if err != nil {
		return err
	}
	if err = os.WriteFile(filepath.Join(root, "release.json"), data, 0644); err != nil {
		return err
	}
	_, err = Open(root, key.Public().(ed25519.PublicKey))
	return err
}
