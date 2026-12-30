package main

import (
	"context"
	"errors"
	"fmt"
	"path/filepath"
	"strings"
	"testing"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

const testOrigin = "https://launcher.invalid"

func configured(t *testing.T) {
	t.Helper()
	oldKey, oldURL := publicKey, baseURL
	t.Cleanup(func() { publicKey, baseURL = oldKey, oldURL })
	publicKey, baseURL = strings.Repeat("12", 32), testOrigin
	home := t.TempDir()
	for _, key := range []string{"HOME", "XDG_CONFIG_HOME", "XDG_DATA_HOME", "LOCALAPPDATA"} {
		t.Setenv(key, home)
	}
}

func TestPinnedReleaseSettings(t *testing.T) {
	configured(t)
	opt, err := settings(baseURL, publicKey)
	if err != nil || opt.BaseURL != testOrigin || len(opt.PublicKey) != 32 || !filepath.IsAbs(opt.CacheDir) ||
		filepath.Base(opt.CacheDir) != "Game" || filepath.Base(filepath.Dir(opt.CacheDir)) != "RoleplayCity" {
		t.Fatal("wrong release settings")
	}
	for _, key := range []string{"", strings.Repeat("0", 64), strings.Repeat("f", 63), strings.Repeat("A", 64), strings.Repeat("x", 64)} {
		if _, err := settings(baseURL, key); !errors.Is(err, errConfig) {
			t.Error("accepted invalid verification key")
		}
	}
	for _, base := range []string{"http://launcher.invalid", "https://launcher.invalid/", "https://name@launcher.invalid", "https://launcher.invalid?x"} {
		if _, err := settings(base, publicKey); !errors.Is(err, errConfig) {
			t.Error("accepted invalid origin")
		}
	}
}

func runScript(t *testing.T, app controller, commands ...string) string {
	t.Helper()
	input := make(chan string, len(commands))
	for _, action := range commands {
		input <- action
	}
	close(input)
	var phases []string
	show := func(phase string, n int, text string) {
		if n < 0 || n > 100 || text == "" || strings.ContainsAny(text, "\t\r\n") || strings.Contains(text, "test-private") {
			t.Errorf("invalid %s status", phase)
		}
		phases = append(phases, phase)
	}
	open := func() (*panel, error) {
		ctx, cancel := context.WithCancel(t.Context())
		return &panel{ctx: ctx, commands: input, show: show, close: func() error { cancel(); return nil }}, nil
	}
	if err := app.run(t.Context(), open); err != nil {
		t.Fatal(err)
	}
	return strings.Join(phases, " ")
}

func TestRecheckBeforeEveryGame(t *testing.T) {
	configured(t)
	var installs, starts int
	s := access.Session{Token: "test-private", Name: "TestUser"}
	app := controller{
		login: func(context.Context) (access.Session, error) { return s, nil },
		install: func(_ context.Context, opt update.Options) (string, error) {
			if opt.Token != s.Token || opt.BaseURL != testOrigin {
				t.Fatal("missing session or unexpected service")
			}
			installs++
			opt.Progress(0, 0)
			return fmt.Sprintf("release-%d", installs), nil
		},
		play: func(_ context.Context, session access.Session, dir string, started func()) error {
			starts++
			if session != s || dir != fmt.Sprintf("release-%d", starts+1) {
				t.Error("game used an outdated installation")
			}
			started()
			return nil
		},
	}
	got := runScript(t, app, "play", "login", "retry", "login", "play", "play")
	want := "login auth download download ready download download playing ready download download playing ready"
	if got != want || installs != 3 || starts != 2 {
		t.Fatalf("unexpected sequence %q", got)
	}
}

func TestRetryRequiresVerification(t *testing.T) {
	configured(t)
	installs := 0
	app := controller{
		login: func(context.Context) (access.Session, error) { return access.Session{Token: "test-private"}, nil },
		install: func(context.Context, update.Options) (string, error) {
			installs++
			if installs == 1 || installs == 3 {
				return "", fmt.Errorf("test-private: %w", update.ErrIntegrity)
			}
			return "checked", nil
		},
		play: func(_ context.Context, _ access.Session, _ string, started func()) error {
			if installs != 4 {
				t.Fatal("launched without verification")
			}
			started()
			return nil
		},
	}
	got := runScript(t, app, "login", "play", "retry", "play", "retry")
	if got != "login auth download error download ready download error download playing ready" {
		t.Fatal(got)
	}
}

func TestAccessChangesClearSession(t *testing.T) {
	configured(t)
	logins := 0
	app := controller{
		login: func(context.Context) (access.Session, error) {
			logins++
			return access.Session{Token: fmt.Sprintf("test-private-%d", logins)}, nil
		},
		install: func(_ context.Context, opt update.Options) (string, error) {
			if opt.Token != fmt.Sprintf("test-private-%d", logins) {
				t.Fatal("reused a revoked credential")
			}
			if logins == 1 {
				return "", update.ErrUnauthorized
			}
			return "checked", nil
		},
		play: func(context.Context, access.Session, string, func()) error { return access.ErrMembership },
	}
	got := runScript(t, app, "login", "retry", "login", "play", "retry", "play", "login")
	if got != "login auth download login auth download ready download playing login auth download ready" || logins != 3 {
		t.Fatal(got)
	}
}

func TestNoRawErrorInWindow(t *testing.T) {
	configured(t)
	app := controller{login: func(context.Context) (access.Session, error) { return access.Session{}, errors.New("test-private") }}
	if got := runScript(t, app, "login"); got != "login auth login" {
		t.Fatal(got)
	}
	for _, err := range []error{access.ErrMembership, access.ErrConnected, access.ErrUnauthorized, update.ErrCache, update.ErrIntegrity, update.ErrDowngrade, errGame, errConfig} {
		msg := notice(fmt.Errorf("test-private: %w", err), "")
		if msg == "" || strings.Contains(msg, "test-private") {
			t.Error("missing or unsafe UI message")
		}
	}
}

func TestProgress(t *testing.T) {
	var events []string
	show := progress(func(phase string, n int, msg string) { events = append(events, fmt.Sprintf("%s %d %s", phase, n, msg)) })
	for _, n := range []int64{0, 500, 700, 1_500_000, 3_000_000, 3_000_000} {
		show(n, 3_000_000)
	}
	if len(events) != 3 || !strings.Contains(events[1], "download 50 ") || !strings.HasSuffix(events[1], "1,5 MB von 3,0 MB") ||
		!strings.HasPrefix(events[2], "download 100 ") {
		t.Fatal(events)
	}
}
