// Command launcher coordinates the native window, verified releases and game sessions.
package main

import (
	"context"
	"crypto/ed25519"
	"encoding/hex"
	"errors"
	"fmt"
	"net/url"
	"os"
	"os/signal"
	"path/filepath"
	"runtime"
	"strings"
	"syscall"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

// The release build pins the verification key. Forks can supply their own HTTPS origin.
var (
	baseURL   = "https://roleplaycity.hildebrandt.io"
	publicKey string
	errConfig = errors.New("invalid launcher configuration")
)

func main() {
	ctx, cancel := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	err := start(ctx, os.Args[1:])
	cancel()
	if err != nil {
		message := windowFailure(err)
		fmt.Fprintln(os.Stderr, message)
		if len(os.Args) == 1 {
			showWindowFailure(message)
		}
		os.Exit(1)
	}
}

func start(ctx context.Context, args []string) error {
	exe, err := os.Executable()
	if err != nil {
		return err
	}
	if len(args) == 1 && args[0] == "--check" {
		if _, err := settings(baseURL, publicKey); err != nil {
			return err
		}
		cmd := window(ctx, exe)
		cmd.Args = append(cmd.Args, "--check")
		cmd.Stdout, cmd.Stderr = os.Stdout, os.Stderr
		return cmd.Run()
	}
	if len(args) == 2 && args[0] == "--preview" {
		prefix, err := filepath.Abs(args[1])
		if err != nil {
			return err
		}
		cmd := window(ctx, exe)
		cmd.Args = append(cmd.Args, "--preview", prefix)
		cmd.Stdout, cmd.Stderr = os.Stdout, os.Stderr
		return cmd.Run()
	}
	if len(args) != 0 {
		return errConfig
	}
	app := controller{
		login: func(ctx context.Context) (access.Session, error) {
			return access.Login(ctx, baseURL, func(link string) error { return openBrowser(ctx, link) })
		},
		install: update.Install,
		play:    play,
	}
	return app.run(ctx, func() (*panel, error) {
		return openPanel(ctx, window(ctx, exe))
	})
}

func settings(origin, key string) (update.Options, error) {
	u, err := url.Parse(origin)
	if err != nil || u.Scheme != "https" || u.Hostname() == "" || u.User != nil || origin != "https://"+u.Host {
		return update.Options{}, errConfig
	}
	decoded, err := hex.DecodeString(key)
	if err != nil || key != strings.ToLower(key) || len(decoded) != ed25519.PublicKeySize || strings.Trim(key, "0") == "" {
		return update.Options{}, errConfig
	}
	dir, err := dataDir()
	if err != nil || !filepath.IsAbs(dir) {
		return update.Options{}, update.ErrCache
	}
	return update.Options{
		BaseURL: origin, PublicKey: decoded, Platform: runtime.GOOS + "-" + runtime.GOARCH,
		CacheDir: filepath.Join(dir, "RoleplayCity", "Game"),
	}, nil
}

// Game files are data, not settings, wherever the system distinguishes between the two.
func dataDir() (string, error) {
	switch runtime.GOOS {
	case "windows":
		return os.UserCacheDir()
	case "darwin":
		return os.UserConfigDir()
	}
	if dir := os.Getenv("XDG_DATA_HOME"); filepath.IsAbs(dir) {
		return dir, nil
	}
	home, err := os.UserHomeDir()
	return filepath.Join(home, ".local", "share"), err
}
