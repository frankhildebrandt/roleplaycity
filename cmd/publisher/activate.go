//go:build unix

package main

import (
	"context"
	"crypto/ed25519"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

// install prepares the release, gives the players notice and switches. Until then a canceled upload changes nothing.
func (p *publisher) install(ctx context.Context, archive *os.File, build release.Build, old *release.Info) error {
	releases := filepath.Join(p.root, "releases")
	if err := os.MkdirAll(releases, 0755); err != nil {
		return err
	}
	releases, err := filepath.EvalSymlinks(releases)
	if err != nil {
		return err
	}
	stage, err := os.MkdirTemp(releases, ".staging-")
	if err != nil {
		return err
	}
	defer os.RemoveAll(stage)
	pub := hex.EncodeToString(p.key.Public().(ed25519.PublicKey))
	kept, err := unpack(archive, stage, pub)
	if err != nil {
		return err
	}
	previous := ""
	if old != nil {
		previous, err = filepath.EvalSymlinks(filepath.Join(p.root, "current"))
		if err != nil || filepath.Dir(previous) != releases {
			return errors.New("invalid current target")
		}
	}
	if err = kept.link(previous, stage); err != nil {
		return err
	}
	if err = release.Prepare(stage, previous, build, p.key); err != nil {
		return err
	}
	if err = os.Chmod(stage, 0755); err != nil {
		return err
	}
	target := filepath.Join(releases, fmt.Sprintf("%d-%s", build.Sequence, build.Revision))
	if err = os.Rename(stage, target); err != nil {
		return err
	}
	if err = p.warn(ctx); err != nil {
		p.withdraw()
		return errors.Join(fmt.Errorf("canceled before the switch: %w", err), os.RemoveAll(target))
	}
	err = p.selectRelease(target)
	p.withdraw()
	if err == nil && p.ready(build) {
		prune(releases, target, previous)
		return nil
	}
	if previous != "" {
		if restore := p.selectRelease(previous); restore != nil || !p.ready(old.Build) {
			return errors.New("rollback requires operator attention")
		}
	} else {
		if removeErr := os.Remove(filepath.Join(p.root, "current")); removeErr != nil {
			return removeErr
		}
		if signalErr := p.signal(); signalErr != nil {
			return signalErr
		}
	}
	if err != nil {
		return err
	}
	return errors.New("health check failed, previous selection restored")
}

// A root-owned systemd.path unit restarts two fixed, unprivileged services.
func (p *publisher) signal() error {
	return os.WriteFile(filepath.Join(p.root, "activate"), []byte(time.Now().Format(time.RFC3339Nano)), 0644)
}

func (p *publisher) selectRelease(path string) error {
	tmp := filepath.Join(p.root, ".switch")
	if err := os.Remove(tmp); err != nil && !os.IsNotExist(err) {
		return err
	}
	if err := os.Symlink(path, tmp); err != nil {
		return err
	}
	if err := os.Rename(tmp, filepath.Join(p.root, "current")); err != nil {
		return err
	}
	return p.signal()
}

func ready(build release.Build) bool {
	client := http.Client{Timeout: time.Second, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
	for deadline := time.Now().Add(35 * time.Second); time.Now().Before(deadline); {
		time.Sleep(500 * time.Millisecond)
		res, err := client.Get("http://127.0.0.1:27780/healthz")
		if err != nil {
			continue
		}
		var status release.Build
		err = json.NewDecoder(io.LimitReader(res.Body, 1024)).Decode(&status)
		res.Body.Close()
		if res.StatusCode == 200 && err == nil && status == build {
			return true
		}
	}
	return false
}

// Keep one known-good release for rollback and touch only generated directories.
func prune(releases, current, previous string) {
	folders, _ := os.ReadDir(releases)
	valid := regexp.MustCompile("^[0-9]+-[0-9a-f]{40}$")
	for _, f := range folders {
		path := filepath.Join(releases, f.Name())
		if f.IsDir() && path != current && path != previous && valid.MatchString(f.Name()) {
			if err := os.RemoveAll(path); err != nil {
				log.Print("Could not prune old release")
			}
		}
	}
}
