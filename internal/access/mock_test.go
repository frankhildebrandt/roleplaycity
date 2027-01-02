package access

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/cookiejar"
	"net/http/httptest"
	"net/url"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"golang.org/x/oauth2"
)

type island struct {
	t       *testing.T
	edge    *httptest.Server
	game    *net.UDPConn
	gate    *Server
	api     *http.Client
	issued  sync.Map
	visitor atomic.Int32
	member  atomic.Int32
	roles   atomic.Value
	checks  atomic.Int32
}

// The test origin terminates TLS and serves a local Discord fixture and gateway.
func newIsland(t *testing.T, recheck time.Duration) *island {
	t.Helper()
	game, err := net.ListenUDP("udp4", &net.UDPAddr{IP: loopback.AsSlice()})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { game.Close() })
	mux := http.NewServeMux()
	edge := httptest.NewTLSServer(mux)
	t.Cleanup(edge.Close)
	cfg := Config{
		BaseURL: edge.URL, ClientID: "11", GuildID: "22", GameAddress: game.LocalAddr().String(),
		AdmissionsDir: t.TempDir(), IdentityKey: []byte("synthetic-profile-key-for-tests!"),
		ResetRoleID: "333", TeamRoleID: "444", SupportRoleID: "555",
		ModerationRoleID: "666", DevelopmentRoleID: "777", LeadershipRoleID: "888", GameMasterRoleID: "1234", WhitelistRoleID: "999",
	}
	gate, err := New(cfg)
	if err != nil {
		t.Fatal(err)
	}
	api := httpClient()
	api.Transport = edge.Client().Transport
	x := &island{t: t, edge: edge, game: game, gate: gate, api: api}
	x.visitor.Store(42)
	x.member.Store(200)
	x.roles.Store([]string{"111"})
	gate.poll, gate.recheck = recheck, recheck
	gate.discord.api = edge.URL + "/discord"
	gate.discord.oauth.Endpoint.AuthURL = gate.discord.api + "/authorize"
	gate.discord.oauth.Endpoint.TokenURL = gate.discord.api + "/token"
	gate.discord.client = api
	mux.HandleFunc("/discord/", x.discord)
	gate.Register(mux)
	mux.Handle("/update/", gate.Protect(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) { w.WriteHeader(204) })))
	return x
}

func (x *island) discord(w http.ResponseWriter, r *http.Request) {
	t := x.t
	switch r.URL.Path {
	case "/discord/authorize":
		q := r.URL.Query()
		if q.Get("client_id") != "11" || q.Get("redirect_uri") != x.edge.URL+callbackPath || q.Get("response_type") != "code" ||
			q.Get("scope") != "identify guilds.members.read" || !validProof(q.Get("state")) ||
			!validProof(q.Get("code_challenge")) || q.Get("code_challenge_method") != "S256" {
			t.Error("unexpected OAuth parameters")
		}
		if x.visitor.Load() == 0 {
			query := url.Values{"error": {"access_denied"}, "state": {q.Get("state")}}
			http.Redirect(w, r, x.edge.URL+callbackPath+"?"+query.Encode(), http.StatusSeeOther)
			return
		}
		code := oauth2.GenerateVerifier()
		x.issued.Store(code, q.Get("code_challenge"))
		query := url.Values{"code": {code}, "state": {q.Get("state")}}
		http.Redirect(w, r, x.edge.URL+callbackPath+"?"+query.Encode(), http.StatusSeeOther)
	case "/discord/token":
		if err := r.ParseForm(); err != nil {
			t.Error(err)
		}
		form := r.PostForm
		proof, ok := x.issued.LoadAndDelete(form.Get("code"))
		if !ok || proof != oauth2.S256ChallengeFromVerifier(form.Get("code_verifier")) || form.Has("client_secret") ||
			form.Get("client_id") != "11" || form.Get("redirect_uri") != x.edge.URL+callbackPath || r.Header.Get("Authorization") != "" {
			t.Error("unexpected OAuth token exchange")
			w.WriteHeader(400)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		fmt.Fprintf(w, `{"access_token":"fake-%d","token_type":"Bearer","expires_in":3600}`, x.visitor.Load())
	case "/discord/users/@me", "/discord/users/@me/guilds/22/member":
		id, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer fake-")
		if !ok || !snowflake(id) {
			t.Error("wrong Discord authorization")
			w.WriteHeader(401)
			return
		}
		if r.URL.Path == "/discord/users/@me" {
			json.NewEncoder(w).Encode(map[string]string{"id": id})
			return
		}
		x.checks.Add(1)
		switch status := x.member.Load(); status {
		case 200:
			json.NewEncoder(w).Encode(map[string]any{"user": map[string]string{"id": id}, "roles": x.roles.Load()})
		case 1:
			fmt.Fprintf(w, `{"user":{"id":"%s"},"pending":true}`, id)
		case 2:
			fmt.Fprint(w, `{"user":{"id":"99"}}`)
		default:
			w.WriteHeader(int(status))
		}
	default:
		t.Error("unexpected Discord endpoint")
		w.WriteHeader(404)
	}
}

func (x *island) login() (Session, error) {
	browser := *x.api
	browser.CheckRedirect = nil
	browser.Jar, _ = cookiejar.New(nil)
	ctx, cancel := context.WithTimeout(x.t.Context(), 4*time.Second)
	defer cancel()
	return login(ctx, x.edge.URL, func(url string) error {
		res, err := browser.Get(url)
		if err != nil {
			return err
		}
		defer res.Body.Close()
		page, err := io.ReadAll(res.Body)
		if strings.Contains(string(page), "fake-") || res.Request.URL.Hostname() != "127.0.0.1" ||
			res.StatusCode != 200 || res.Header.Get("Referrer-Policy") != "no-referrer" {
			x.t.Error("unexpected browser response")
		}
		return err
	}, x.api)
}

func (x *island) player(id int32) Session {
	x.t.Helper()
	x.visitor.Store(id)
	session, err := x.login()
	if err != nil {
		x.t.Fatal(err)
	}
	if session.Name != x.gate.discord.name(strconv.Itoa(int(id))) || !session.valid() {
		x.t.Fatal("incorrect or unsafe player profile")
	}
	return session
}
