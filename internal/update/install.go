package update

import (
	"bytes"
	"context"
	"crypto/ed25519"
	"errors"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"slices"
)

type Options struct {
	BaseURL, Token, Platform, CacheDir string
	PublicKey                          ed25519.PublicKey
	Progress                           func(done, total int64)
	Client                             *http.Client
}

// Install returns an absolute directory only after all files have been verified.
// The progress callback runs serially and reports only newly downloaded bytes.
func Install(ctx context.Context, opt Options) (string, error) {
	if opt.Token == "" {
		return "", ErrUnauthorized
	}
	u, err := url.Parse(opt.BaseURL)
	if err != nil || u.Scheme != "https" || u.Hostname() == "" || u.User != nil || opt.BaseURL != "https://"+u.Host ||
		!platformOK(opt.Platform) || len(opt.PublicKey) != ed25519.PublicKeySize {
		return "", ErrIntegrity
	}
	if err = ctx.Err(); err != nil {
		return "", err
	}
	cache, err := openCache(opt.CacheDir, opt.Platform)
	if err != nil {
		return "", err
	}
	defer cache.Close()
	lock, err := acquire(ctx, cache)
	if err != nil {
		return "", err
	}
	defer lock.Close()

	remote := newSource(opt)
	body, err := remote.manifest(ctx, opt.Platform)
	if err != nil {
		return "", err
	}
	m, err := Verify(body, opt.PublicKey, opt.Platform)
	if err != nil {
		return "", err
	}
	latest, err := current(cache, opt)
	if err != nil {
		return "", err
	}
	same := latest.manifest.Sequence == m.Sequence
	if latest.manifest.Sequence > m.Sequence || same && (m.Revision != latest.manifest.Revision || !slices.Equal(m.Files, latest.manifest.Files)) {
		return "", ErrDowngrade
	}
	local, complete, err := latest.files(ctx, cache)
	if err != nil {
		return "", err
	}
	if err = ctx.Err(); err != nil {
		return "", err
	}
	if same && complete {
		remote.report(0)
		if err = ctx.Err(); err != nil {
			return "", err
		}
		return filepath.Join(cache.Name(), latest.path), nil
	}
	name, err := latest.next(m.Sequence)
	if err != nil {
		return "", err
	}
	return publish(ctx, cache, name, remote, m, local, body)
}

func cached(err error) error {
	if err == nil {
		return nil
	}
	if errors.Is(err, context.Canceled) || errors.Is(err, context.DeadlineExceeded) {
		return err
	}
	return errors.Join(ErrCache, err)
}

func publish(ctx context.Context, cache *os.Root, name string, remote *source, m Manifest, local map[string]string, body []byte) (string, error) {
	if err := cache.Mkdir(stage, 0700); err != nil {
		return "", cached(err)
	}
	defer cache.RemoveAll(stage)
	if err := cache.WriteFile(stage+"/"+receipt, bytes.TrimSpace(body), 0600); err != nil {
		return "", cached(err)
	}
	if err := remote.stage(ctx, cache, m, local); err != nil {
		return "", err
	}
	pending := release{path: stage, manifest: m}
	if _, complete, err := pending.files(ctx, cache); err != nil {
		return "", err
	} else if !complete {
		return "", ErrIntegrity
	}
	if err := ctx.Err(); err != nil {
		return "", err
	}
	if err := cache.Rename(stage, name); err != nil {
		return "", cached(err)
	}
	return filepath.Join(cache.Name(), name), nil
}
