// The gateway terminates authenticated game sessions behind the HTTPS reverse proxy.
package main

import (
	"context"
	"crypto/ed25519"
	"encoding/hex"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"syscall"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

var publicKey string

func main() {
	data, err := os.ReadFile(filepath.Join(os.Getenv("CREDENTIALS_DIRECTORY"), "identity"))
	if err != nil {
		log.Fatal("Missing identity key")
	}
	key, err := hex.DecodeString(publicKey)
	if err != nil || len(key) != ed25519.PublicKeySize {
		log.Fatal("Missing release verification key")
	}
	dir, err := os.Getwd()
	if err != nil {
		log.Fatal(err)
	}
	catalog, err := release.Open(dir, key)
	if err != nil {
		log.Fatal(err)
	}
	guard, err := access.New(access.Config{
		BaseURL:           os.Getenv("RPC_ORIGIN"),
		ClientID:          os.Getenv("RPC_DISCORD_APP"),
		GuildID:           os.Getenv("RPC_DISCORD_GUILD"),
		ResetRoleID:       os.Getenv("RPC_DISCORD_RESET_ROLE"),
		TeamRoleID:        os.Getenv("RPC_DISCORD_TEAM_ROLE"),
		SupportRoleID:     os.Getenv("RPC_DISCORD_SUPPORT_ROLE"),
		ModerationRoleID:  os.Getenv("RPC_DISCORD_MODERATION_ROLE"),
		DevelopmentRoleID: os.Getenv("RPC_DISCORD_DEVELOPMENT_ROLE"),
		LeadershipRoleID:  os.Getenv("RPC_DISCORD_LEADERSHIP_ROLE"),
		WhitelistRoleID:   os.Getenv("RPC_DISCORD_WHITELIST_ROLE"),
		IdentityKey:       data,
		GameAddress:       "127.0.0.1:27180",
		AdmissionsDir:     "/run/roleplaycity-sessions",
		RoleSocket:        "/run/roleplaycity-roles.sock",
		JournalSocket:     "/run/roleplaycity-journal.sock",
		Version:           catalog.PublicVersion().String(),
	})
	if err != nil {
		log.Fatal(err)
	}
	grants, err := guard.ListenGrants("/run/roleplaycity-sessions/grant.sock")
	if err != nil {
		log.Fatal(err)
	}
	defer grants.Close()
	reports, err := guard.ListenJournal("/run/roleplaycity-sessions/journal.sock")
	if err != nil {
		log.Fatal(err)
	}
	defer reports.Close()
	stop, release := signal.NotifyContext(context.Background(), syscall.SIGTERM, os.Interrupt)
	defer release()
	server := &http.Server{
		Addr: "127.0.0.1:27780", Handler: routes(guard, catalog, gameReady),
		ReadHeaderTimeout: 6 * time.Second, ReadTimeout: 20 * time.Second, IdleTimeout: 60 * time.Second, WriteTimeout: 120 * time.Second, MaxHeaderBytes: 16384,
	}
	log.Println("Serving", catalog.Revision)
	go func() {
		if err := server.ListenAndServe(); !errors.Is(err, http.ErrServerClosed) {
			log.Fatal(err)
		}
	}()
	<-stop.Done()
	ending, cancel := context.WithTimeout(context.Background(), 4*time.Second)
	defer cancel()
	guard.Farewell(ending)
}

func gameReady() bool {
	value, err := os.ReadFile("/run/roleplaycity-game/ready")
	return err == nil && string(value) == "linden"
}

func routes(auth *access.Server, c *release.Catalog, ready func() bool) http.Handler {
	mux := http.NewServeMux()
	auth.Register(mux)
	mux.Handle("GET /update/", auth.Protect(updates(c)))
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Cache-Control", "no-store")
		if !ready() {
			http.Error(w, "Spielserver startet.", 503)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(c.Build)
	})
	website(mux, c)
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Content-Type-Options", "nosniff")
		w.Header().Set("Referrer-Policy", "no-referrer")
		w.Header().Set("Content-Security-Policy", "default-src 'none'; style-src 'self'; img-src 'self'; base-uri 'none'; frame-ancestors 'none'; form-action 'none'")
		mux.ServeHTTP(w, r)
	})
}

func updates(c *release.Catalog) http.Handler {
	mux := http.NewServeMux()
	for target, document := range c.Manifests {
		mux.HandleFunc("GET /update/"+target+"/manifest.json", func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "application/json")
			w.Write(document)
		})
	}
	mux.HandleFunc("GET /update/blobs/{hash}", func(w http.ResponseWriter, r *http.Request) {
		name, ok := c.Blobs[r.PathValue("hash")]
		if !ok {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("Content-Type", "application/octet-stream")
		http.ServeFile(patient(w), r, name)
	})
	return mux
}
