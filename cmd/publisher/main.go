//go:build unix

// The publisher accepts release archives from the designated GitHub Actions job.
// Activation requires POSIX replacement of directory symlinks and a systemd path unit.
package main

import (
	"context"
	"crypto/ed25519"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"sync"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

type publisher struct {
	root    string
	players string // file with the player count of the game server
	key     ed25519.PrivateKey
	auth    authenticate
	ready   func(release.Build) bool
	mu      sync.Mutex
}

func main() {
	seed, err := os.ReadFile(filepath.Join(os.Getenv("CREDENTIALS_DIRECTORY"), "signing"))
	if err != nil || len(seed) != ed25519.SeedSize {
		log.Fatal("Missing signing credential")
	}
	ctx := oidc.ClientContext(context.Background(), &http.Client{Timeout: 12 * time.Second})
	provider, err := oidc.NewProvider(ctx, issuer)
	if err != nil {
		log.Fatal("Could not load GitHub issuer metadata")
	}
	p := publisher{root: "/srv/roleplaycity", players: "/run/roleplaycity-game/players", key: ed25519.NewKeyFromSeed(seed), auth: github(provider, "https://roleplaycity.hildebrandt.io"), ready: ready}
	p.withdraw() // An earlier process may have ended while it waited.
	log.Fatal(p.server().ListenAndServe())
}

// The write timeout covers the upload, unpacking, the notice, and the health checks of the switch and of a rollback.
func (p *publisher) server() *http.Server {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /deploy", p.offer)
	mux.HandleFunc("POST /deploy", p.receive)
	return &http.Server{Addr: "127.0.0.1:27781", Handler: mux, MaxHeaderBytes: 32768, ReadHeaderTimeout: 8 * time.Second, ReadTimeout: 4 * time.Minute, WriteTimeout: 15 * time.Minute, IdleTimeout: 30 * time.Second}
}

func (p *publisher) receive(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	digest := r.Header.Get("X-Release-SHA256")
	if !digestPattern.MatchString(digest) || r.URL.RawQuery != "" {
		http.Error(w, "Missing release digest", 400)
		return
	}
	build, err := p.auth(r, digest)
	if err != nil {
		http.Error(w, "Missing or invalid workflow identity", 401)
		return
	}
	if !p.mu.TryLock() {
		http.Error(w, "A release is in progress", 409)
		return
	}
	defer p.mu.Unlock()
	var old *release.Info
	prior, err := release.ReadInfo(filepath.Join(p.root, "current"))
	if err == nil {
		old = &prior
		if build.Sequence <= prior.Sequence {
			http.Error(w, "Release already superseded", 409)
			return
		}
	} else if !os.IsNotExist(err) {
		http.Error(w, "Invalid active release", 500)
		return
	}
	if r.ContentLength > uploadLimit || r.ContentLength == 0 {
		http.Error(w, "Invalid upload length", 413)
		return
	}
	archive, err := os.CreateTemp(p.root, ".upload-")
	if err != nil {
		http.Error(w, "Cannot stage release", 500)
		return
	}
	defer os.Remove(archive.Name())
	defer archive.Close()
	checksum := sha256.New()
	_, err = io.Copy(io.MultiWriter(archive, checksum), http.MaxBytesReader(w, r.Body, uploadLimit))
	if err != nil || hex.EncodeToString(checksum.Sum(nil)) != digest {
		http.Error(w, "Invalid release upload", 400)
		return
	}
	zone, err := time.LoadLocation("Europe/Berlin")
	if err != nil {
		http.Error(w, "Release timezone unavailable", 500)
		return
	}
	build.Version, err = release.NextVersion(old, time.Now().In(zone))
	if err != nil {
		http.Error(w, "Invalid release date", 500)
		return
	}
	if err = p.install(r.Context(), archive, build, old); err != nil {
		log.Printf("Release %s failed: %v", build.Revision, err)
		http.Error(w, "Release failed. Check service logs.", 500)
		return
	}
	log.Printf("Active release %s (%s)", build.Version, build.Revision)
	fmt.Fprintln(w, build.Revision)
}
