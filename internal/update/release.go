package update

import (
	"context"
	"fmt"
	"io"
	"io/fs"
	"os"
	"regexp"
	"strconv"
	"time"
)

type release struct {
	path       string
	generation uint64
	manifest   Manifest
}

var releaseName = regexp.MustCompile(`^v[0-9]{20}-[0-9]{6}$`)

func (r release) next(sequence uint64) (string, error) {
	var generation uint64
	if sequence == r.manifest.Sequence {
		generation = r.generation + 1
	}
	if generation > 999999 {
		return "", ErrCache
	}
	return fmt.Sprintf("v%020d-%06d", sequence, generation), nil
}

// The highest signed directory is the current release. Publishing never replaces
// a file in a running client's directory, including on Windows.
func current(cache *os.Root, opt Options) (release, error) {
	if err := clearStage(cache); err != nil {
		return release{}, err
	}
	entries, err := fs.ReadDir(cache.FS(), ".")
	if err != nil {
		return release{}, cached(err)
	}
	var latest release
	var superseded time.Time
	for i := len(entries) - 1; i >= 0; i-- {
		entry := entries[i]
		if !releaseName.MatchString(entry.Name()) {
			continue
		}
		if !entry.IsDir() || entry.Type()&os.ModeSymlink != 0 {
			return release{}, ErrCache
		}
		if latest.path == "" {
			latest, err = readRelease(cache, entry.Name(), opt)
			if err != nil {
				return release{}, err
			}
		} else if !superseded.IsZero() && time.Since(superseded) > 24*time.Hour {
			if _, err := readRelease(cache, entry.Name(), opt); err == nil {
				cache.RemoveAll(entry.Name())
			}
		}
		if info, err := entry.Info(); err == nil {
			superseded = info.ModTime()
		}
	}
	return latest, nil
}

func readRelease(cache *os.Root, name string, opt Options) (release, error) {
	path := name + "/" + receipt
	info, err := cache.Lstat(path)
	if err != nil || !info.Mode().IsRegular() || info.Size() > manifestLimit {
		return release{}, ErrCache
	}
	body, err := cache.ReadFile(path)
	if err != nil {
		return release{}, cached(err)
	}
	m, err := Verify(body, opt.PublicKey, opt.Platform)
	if err != nil {
		return release{}, err
	}
	seq, err := strconv.ParseUint(name[1:21], 10, 64)
	if err != nil || m.Sequence != seq {
		return release{}, ErrIntegrity
	}
	n, _ := strconv.ParseUint(name[22:], 10, 64)
	return release{path: name, generation: n, manifest: m}, nil
}

// Only verified files can be reused. Unknown paths force a clean materialization.
func (r release) files(ctx context.Context, cache *os.Root) (map[string]string, bool, error) {
	if r.path == "" {
		return nil, false, nil
	}
	dir, err := cache.OpenRoot(r.path)
	if err != nil {
		return nil, false, cached(err)
	}
	defer dir.Close()
	expected := make(map[string]File)
	for _, f := range r.manifest.Files {
		expected[f.Path] = f
	}
	sources := make(map[string]string)
	complete := true
	err = fs.WalkDir(dir.FS(), ".", func(path string, e fs.DirEntry, err error) error {
		if err != nil {
			return cached(err)
		}
		if ctx.Err() != nil {
			return ctx.Err()
		}
		if e.Type()&os.ModeSymlink != 0 {
			return ErrCache
		}
		if e.IsDir() || path == receipt {
			return nil
		}
		if !e.Type().IsRegular() {
			return ErrCache
		}
		file, ok := expected[path]
		if !ok {
			complete = false
			return nil
		}
		in, err := dir.Open(path)
		if err != nil {
			return cached(err)
		}
		defer in.Close()
		info, err := in.Stat()
		if err != nil || !info.Mode().IsRegular() {
			return ErrCache
		}
		if info.Size() != file.Size || (file.executable() && info.Mode()&0111 == 0 && r.manifest.Platform != "windows-amd64") {
			complete = false
			return nil
		}
		if err = copyVerified(ctx, io.Discard, in, file); err != nil {
			if err != ErrIntegrity {
				return cached(err)
			}
			complete = false
			return nil
		}
		delete(expected, path)
		sources[file.SHA256] = r.path + "/" + path
		return nil
	})
	return sources, complete && len(expected) == 0, err
}
