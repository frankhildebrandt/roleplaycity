package access

import (
	"context"
	"errors"
	"net"
	"net/http"
	"net/url"
	"testing"
	"time"

	"golang.org/x/oauth2"
)

func TestResetRoleFollowsVerifiedGuildMembership(t *testing.T) {
	x := newIsland(t, time.Minute)
	x.gate.discord.resetRole = "333"
	session := x.player(42)
	user, ok := x.gate.sessions.get(session.Token, false)
	if !ok || user.admission() != session.Name {
		t.Fatal("unrelated role must not authorize resets")
	}
	for _, granted := range []bool{true, false} {
		x.reset.Store(granted)
		if err := x.gate.verify(t.Context(), user, true); err != nil {
			t.Fatal(err)
		}
		want := session.Name
		if granted {
			want += "\nreset"
		}
		if user.admission() != want {
			t.Fatal("admission does not match the latest verified role")
		}
	}
}

func TestBrowserCancellation(t *testing.T) {
	x := newIsland(t, time.Minute)
	x.visitor.Store(0)
	if session, err := x.login(); err != errDeclined || session.Token != "" || x.checks.Load() != 0 {
		t.Fatal("declined authorization must not create a session")
	}
	ctx, cancel := context.WithCancel(t.Context())
	defer cancel()
	var address string
	stop := func(raw string) error {
		u, err := url.Parse(raw)
		if err != nil {
			t.Fatal(err)
		}
		address = net.JoinHostPort("127.0.0.1", u.Query().Get("port"))
		cancel()
		return nil
	}
	if _, err := Login(ctx, x.edge.URL, stop); err != context.Canceled {
		t.Fatal("launcher did not cancel local callback")
	}
	listener, err := net.Listen("tcp4", address)
	if err != nil {
		t.Fatal(err)
	}
	listener.Close()
	if _, err := Login(ctx, x.edge.URL, func(string) error { t.Fatal("canceled login opened the browser"); return nil }); err != context.Canceled {
		t.Fatal("unexpected canceled browser state")
	}
}

func TestDiscordMembership(t *testing.T) {
	x := newIsland(t, time.Minute)
	for status, want := range map[int32]error{404: ErrMembership, 1: ErrMembership, 2: ErrMembership, 401: ErrUnauthorized, 500: errUnavailable} {
		x.member.Store(status)
		if s, err := x.login(); !errors.Is(err, want) || s.Token != "" {
			t.Fatalf("membership %d: wanted %v, got %v", status, want, err)
		}
	}
	x.member.Store(200)
	a, b, c := x.player(42), x.player(42), x.player(43)
	if a.Token == b.Token || a.Name != b.Name || c.Name == b.Name {
		t.Fatal("unstable profile or reused bearer")
	}
	for path, status := range map[string]int{"/update/": 401, playPath: 401, startPath + "?port=80": 400} {
		resp, err := x.api.Get(x.edge.URL + path)
		if err != nil {
			t.Fatal(err)
		}
		resp.Body.Close()
		if resp.StatusCode != status {
			t.Fatalf("%s: %d", path, resp.StatusCode)
		}
	}
	req, _ := http.NewRequest("GET", x.edge.URL+"/update/", nil)
	req.Header.Set("Authorization", "Bearer "+a.Token)
	resp, err := x.api.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != 204 {
		t.Fatalf("protected download status %d", resp.StatusCode)
	}
}

func TestBrowserBindingAndTicketLifetime(t *testing.T) {
	x := newIsland(t, time.Minute)
	follow := func(target string, cookie *http.Cookie, status int) (*url.URL, []*http.Cookie) {
		t.Helper()
		req, err := http.NewRequest("GET", target, nil)
		if err != nil {
			t.Fatal(err)
		}
		if cookie != nil {
			req.AddCookie(cookie)
		}
		resp, err := x.api.Do(req)
		if err != nil {
			t.Fatal(err)
		}
		defer resp.Body.Close()
		if resp.StatusCode != status {
			t.Fatalf("%s: %d", req.URL.Path, resp.StatusCode)
		}
		next, _ := resp.Location()
		return next, resp.Cookies()
	}
	for _, valid := range []bool{false, true} {
		proof := oauth2.GenerateVerifier()
		start := x.edge.URL + startPath + "?port=48128&challenge=" + oauth2.S256ChallengeFromVerifier(proof)
		prompt, cookies := follow(start, nil, 303)
		if len(cookies) != 1 || !cookies[0].HttpOnly || !cookies[0].Secure || cookies[0].SameSite != http.SameSiteLaxMode {
			t.Fatal("missing protected OAuth cookie")
		}
		callback, _ := follow(prompt.String(), nil, 303)
		follow(callback.String(), nil, 401)
		follow(callback.String()+"x", cookies[0], 401)
		local, _ := follow(callback.String(), cookies[0], 303)
		follow(callback.String(), cookies[0], 401)
		if local.Host != "127.0.0.1:48128" || local.Path != finishPath(oauth2.S256ChallengeFromVerifier(proof)) {
			t.Fatal("wrong launcher target")
		}
		resolve := func(candidate string) error {
			_, err := redeem(t.Context(), x.api, x.edge.URL, local.Query().Get("ticket"), candidate)
			return err
		}
		if valid {
			if err := resolve(proof); err != nil {
				t.Fatal(err)
			}
		} else if resolve(oauth2.GenerateVerifier()) != ErrUnauthorized {
			t.Fatal("incorrect verifier accepted")
		}
		if resolve(proof) != ErrUnauthorized {
			t.Fatal("replayed ticket accepted")
		}
	}
}

func TestPrivateEndpoints(t *testing.T) {
	cfg := Config{BaseURL: "https://example.test", ClientID: "11", GuildID: "22", AdmissionsDir: t.TempDir(), IdentityKey: make([]byte, 32)}
	for _, address := range []string{"0.0.0.0:1234", "192.0.2.1:1234", "127.0.0.1:0", "localhost:8080"} {
		cfg.GameAddress = address
		if _, err := New(cfg); err == nil {
			t.Fatalf("accepted %s", address)
		}
	}
	for _, base := range []string{"http://example.test", "https://guest@example.test", "https://example.test#unsafe", "https://example.test/path"} {
		if validOrigin(base) {
			t.Fatalf("accepted %s", base)
		}
	}
}

func TestExpiredCodes(t *testing.T) {
	var keys cache[string]
	if keys.put("expired", "value", time.Now().Add(-time.Minute)) {
		t.Fatal("accepted expired deadline")
	}
	if !keys.put("once", "value", time.Now().Add(10*time.Millisecond)) {
		t.Fatal("cannot allocate ticket")
	}
	time.Sleep(time.Second / 20)
	if _, ok := keys.get("once", true); ok {
		t.Fatal("accepted expired ticket")
	}
}
