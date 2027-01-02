//go:build unix

package main

import (
	"bytes"
	"context"
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"testing/synctest"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

// site is a publisher with release 1 online. The tests run it on synthetic time, so nobody waits for five minutes.
type site struct {
	*publisher
	t      *testing.T
	bundle []byte
}

func newSite(t *testing.T) *site {
	t.Helper()
	pub, key, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	dir := t.TempDir()
	p := &publisher{root: dir, players: filepath.Join(dir, "players"), key: key, ready: func(release.Build) bool { return true }}
	p.auth = func(r *http.Request, _ string) (release.Build, error) {
		var sequence uint64
		_, err := fmt.Sscan(r.Header.Get("Authorization"), &sequence)
		return release.Build{Revision: fmt.Sprintf("%040x", sequence), Sequence: sequence}, err
	}
	s := &site{publisher: p, t: t, bundle: bundle(t, pub, "world", "a")}
	if code := s.post(t.Context(), 1); code != 200 {
		t.Fatal("first release", code)
	}
	return s
}

func (s *site) request(ctx context.Context, sequence uint64, body io.Reader) *http.Request {
	r := httptest.NewRequestWithContext(ctx, "POST", "http://example.org/deploy", body)
	r.ContentLength = int64(len(s.bundle))
	r.Header.Set("X-Release-SHA256", fmt.Sprintf("%x", sha256.Sum256(s.bundle)))
	r.Header.Set("Authorization", fmt.Sprint(sequence))
	return r
}

func (s *site) post(ctx context.Context, sequence uint64) int {
	w := httptest.NewRecorder()
	s.receive(w, s.request(ctx, sequence, bytes.NewReader(s.bundle)))
	return w.Code
}

// online returns the sequence of the selected release.
func (s *site) online() uint64 {
	s.t.Helper()
	info, err := release.ReadInfo(filepath.Join(s.root, "current"))
	if err != nil {
		s.t.Fatal(err)
	}
	return info.Sequence
}

// announced returns the time in the notice, or zero without one.
func (s *site) announced() int64 {
	data, _ := os.ReadFile(s.notice())
	var at int64
	fmt.Sscan(string(data), &at)
	return at
}

// count writes the file of the game server the way the game does, never half finished.
func (s *site) count(players int) {
	tmp := s.players + ".new"
	if err := os.WriteFile(tmp, fmt.Appendf(nil, "%d %d\n", players, time.Now().Unix()), 0600); err != nil {
		s.t.Error(err)
	}
	if err := os.Rename(tmp, s.players); err != nil {
		s.t.Error(err)
	}
}

// play runs a game server until the test ends. Its player count follows from the time since the start, and a negative one
// stops the server.
func (s *site) play(players func(time.Duration) int) (stop func()) {
	start, done := time.Now(), make(chan struct{})
	s.count(players(0))
	go func() {
		for {
			select {
			case <-done:
				return
			case <-time.After(time.Second):
				if n := players(time.Since(start)); n >= 0 {
					s.count(n)
				} else {
					return
				}
			}
		}
	}()
	return func() { close(done) }
}

func always(n int) func(time.Duration) int { return func(time.Duration) int { return n } }

func until(end time.Duration, before, after int) func(time.Duration) int {
	return func(d time.Duration) int {
		if d < end {
			return before
		}
		return after
	}
}

func TestNoticePeriod(t *testing.T) {
	for name, test := range map[string]struct {
		players  func(time.Duration) int
		min, max time.Duration
	}{
		"nobody online":  {always(0), 0, 0},
		"somebody stays": {always(3), 5 * time.Minute, 5 * time.Minute},
		"everybody left": {until(2*time.Minute, 2, 0), 2 * time.Minute, 2*time.Minute + 2*time.Second},
		"server crashed": {until(2*time.Minute, 2, -1), 2 * time.Minute, 2*time.Minute + 12*time.Second},
	} {
		t.Run(name, func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				s := newSite(t)
				defer s.play(test.players)()
				start := time.Now()
				go func() {
					time.Sleep(time.Minute)
					if test.min > 0 && (s.online() != 1 || s.announced() != start.Add(5*time.Minute).Unix()) {
						t.Error("the notice must stand while the old release runs", s.online(), s.announced())
					}
				}()
				if code := s.post(t.Context(), 2); code != 200 || s.online() != 2 {
					t.Error("release", code, s.online())
				}
				if took := time.Since(start); took < test.min || took > test.max {
					t.Error("switched after", took)
				}
				if s.announced() != 0 {
					t.Error("the notice outlived the switch")
				}
				time.Sleep(time.Minute)
			})
		})
	}
}

// Whatever the count looks like, a release must not wait for a server that cannot show the notice.
func TestUnknownCount(t *testing.T) {
	for name, content := range map[string]func() string{
		"older server": nil,
		"empty":        func() string { return "" },
		"broken":       func() string { return "three people\n" },
		"no time":      func() string { return "3\n" },
		"old":          func() string { return fmt.Sprintf("3 %d\n", time.Now().Add(-11*time.Second).Unix()) },
		"future":       func() string { return fmt.Sprintf("3 %d\n", time.Now().Add(time.Hour).Unix()) },
	} {
		t.Run(name, func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				s := newSite(t)
				if content != nil {
					if err := os.WriteFile(s.players, []byte(content()), 0600); err != nil {
						t.Fatal(err)
					}
				}
				start := time.Now()
				if code := s.post(t.Context(), 2); code != 200 || s.online() != 2 || time.Since(start) != 0 {
					t.Error(code, s.online(), time.Since(start))
				}
			})
		})
	}
}

func TestCanceledNotice(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		s := newSite(t)
		defer s.play(always(1))()
		ctx, cancel := context.WithTimeout(t.Context(), time.Minute)
		defer cancel()
		start := time.Now()
		if code := s.post(ctx, 2); code != 500 || time.Since(start) != time.Minute {
			t.Error("canceled release", code, time.Since(start))
		}
		folders, err := os.ReadDir(filepath.Join(s.root, "releases"))
		if s.online() != 1 || s.announced() != 0 || err != nil || len(folders) != 1 {
			t.Error("a canceled release must leave nothing behind", s.online(), s.announced(), folders, err)
		}
		if code := s.post(t.Context(), 2); code != 200 || s.online() != 2 {
			t.Error("the release must be possible afterwards", code)
		}
	})
}

func TestNoticeBeforeRollback(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		s := newSite(t)
		defer s.play(always(1))()
		s.ready = func(b release.Build) bool {
			if s.announced() != 0 {
				t.Error("the notice must be gone before the next server starts")
			}
			return b.Sequence != 2
		}
		if code := s.post(t.Context(), 2); code != 500 || s.online() != 1 || s.announced() != 0 {
			t.Error(code, s.online(), s.announced())
		}
	})
}

func TestReleasesInQuickSuccession(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		s := newSite(t)
		defer s.play(always(1))()
		start := time.Now()
		go func() {
			time.Sleep(time.Minute)
			before := s.announced()
			if code := s.post(t.Context(), 3); code != 409 || before == 0 || s.announced() != before {
				t.Error("the second release must not disturb the first", code, before, s.announced())
			}
		}()
		if code := s.post(t.Context(), 2); code != 200 || s.online() != 2 {
			t.Error(code)
		}
		if code := s.post(t.Context(), 3); code != 200 || s.online() != 3 || time.Since(start) != 10*time.Minute {
			t.Error("the next release gives its own notice", code, time.Since(start))
		}
	})
}

// pipes connects an HTTP client and a server in memory, where synthetic time also moves their deadlines.
type pipes chan net.Conn

func (p pipes) Accept() (net.Conn, error) {
	if c, ok := <-p; ok {
		return c, nil
	}
	return nil, net.ErrClosed
}
func (p pipes) Close() error   { close(p); return nil }
func (p pipes) Addr() net.Addr { return &net.TCPAddr{} }
func (p pipes) dial(context.Context, string, string) (net.Conn, error) {
	here, there := net.Pipe()
	p <- there
	return here, nil
}

// slow hands out the last byte after a delay.
type slow struct {
	io.Reader
	delay time.Duration
}

func (s *slow) Read(b []byte) (int, error) {
	n, err := s.Reader.Read(b)
	if err == io.EOF {
		time.Sleep(s.delay)
		s.delay = 0
	}
	return n, err
}

// The deployed time limits have to allow a slow upload, the full notice and both health checks of a rollback.
func TestServerTimeouts(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		s := newSite(t)
		defer s.play(always(1))()
		s.ready = func(release.Build) bool {
			time.Sleep(36 * time.Second)
			return false
		}
		listener := make(pipes)
		server := s.server()
		go server.Serve(listener)
		defer server.Close()
		transport := &http.Transport{DialContext: listener.dial, DisableKeepAlives: true}
		send := func(ctx context.Context, sequence uint64) (string, error) {
			r := s.request(ctx, sequence, io.MultiReader(bytes.NewReader(s.bundle[:len(s.bundle)-1]), &slow{strings.NewReader(""), 230 * time.Second}, bytes.NewReader(s.bundle[len(s.bundle)-1:])))
			r.RequestURI = ""
			response, err := transport.RoundTrip(r)
			if err != nil {
				return "", err
			}
			defer response.Body.Close()
			body, err := io.ReadAll(response.Body)
			return string(body), err
		}
		start := time.Now()
		if body, err := send(t.Context(), 2); err != nil || !strings.Contains(body, "Release failed") {
			t.Error("the answer must arrive", body, err)
		}
		if took := time.Since(start); took < 10*time.Minute {
			t.Error("the notice was cut short", took)
		}

		// A lost connection reaches the waiting release through the server.
		ctx, cancel := context.WithTimeout(t.Context(), 6*time.Minute)
		defer cancel()
		if _, err := send(ctx, 3); err == nil {
			t.Error("expected a canceled request")
		}
		time.Sleep(2 * time.Second)
		if !s.mu.TryLock() {
			t.Fatal("the canceled release still waits")
		}
		s.mu.Unlock()
		if s.online() != 1 || s.announced() != 0 {
			t.Error(s.online(), s.announced())
		}
	})
}

// Without its key the new process ends at once, and still nothing of the old one stays on the screens or on the disk.
func TestStartAfterAbort(t *testing.T) {
	s := newSite(t)
	if err := s.announce(time.Now().Add(time.Minute)); err != nil {
		t.Fatal(err)
	}
	upload, stage := filepath.Join(s.root, ".upload-1"), filepath.Join(s.root, "releases", ".staging-1")
	if err := errors.Join(os.WriteFile(upload, nil, 0600), os.MkdirAll(filepath.Join(stage, "world"), 0700)); err != nil {
		t.Fatal(err)
	}
	t.Setenv("CREDENTIALS_DIRECTORY", t.TempDir())
	if _, err := start(s.root, s.players); err == nil {
		t.Error("expected a missing credential")
	}
	for _, path := range []string{s.notice(), upload, stage} {
		if _, err := os.Stat(path); !os.IsNotExist(err) {
			t.Error("left behind", path, err)
		}
	}
	if s.online() != 1 {
		t.Error("the running release must stay")
	}
}
