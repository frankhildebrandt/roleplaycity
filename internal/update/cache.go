package update

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"time"
)

const (
	stage   = ".rpc-staging"
	receipt = ".rpc-manifest"
)

func openCache(dir, platform string) (*os.Root, error) {
	if !filepath.IsAbs(dir) || runtime.GOOS == "windows" && len(filepath.VolumeName(dir)) != 2 {
		return nil, ErrCache
	}
	path := filepath.Join(dir, platform)
	if runtime.GOOS == "darwin" && (strings.HasPrefix(path, "/tmp/") || strings.HasPrefix(path, "/var/")) {
		path = "/private" + path
	}
	for p := path; p != filepath.Dir(p); p = filepath.Dir(p) {
		info, err := os.Lstat(p)
		if os.IsNotExist(err) {
			continue
		}
		if err != nil || !info.IsDir() || info.Mode()&os.ModeSymlink != 0 {
			return nil, ErrCache
		}
	}
	if err := os.MkdirAll(path, 0700); err != nil {
		return nil, cached(err)
	}
	root, err := os.OpenRoot(path)
	return root, cached(err)
}

// The operating system releases the lock even if a launcher crashes.
func acquire(ctx context.Context, root *os.Root) (*os.File, error) {
	for {
		lock, err := tryLock(root)
		if err != nil {
			return nil, cached(err)
		}
		if lock != nil {
			return lock, nil
		}
		select {
		case <-ctx.Done():
			return nil, ctx.Err()
		case <-time.After(100 * time.Millisecond):
		}
	}
}

func clearStage(root *os.Root) error {
	info, err := root.Lstat(stage)
	if errors.Is(err, os.ErrNotExist) {
		return nil
	}
	if err != nil || !info.IsDir() || info.Mode()&os.ModeSymlink != 0 {
		return ErrCache
	}
	if err := root.Remove(stage); err == nil {
		return nil
	}
	marker, err := root.Lstat(stage + "/" + receipt)
	if err != nil || !marker.Mode().IsRegular() {
		return ErrCache
	}
	return cached(root.RemoveAll(stage))
}
