package access

import (
	"context"
	"encoding/json"
	"errors"
	"html/template"
	"io"
	"net"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"sync"
	"time"

	"golang.org/x/oauth2"
)

// Login opens Discord in the system browser and waits for one PKCE-bound loopback handoff.
func Login(ctx context.Context, baseURL string, openBrowser func(string) error) (Session, error) {
	return login(ctx, baseURL, openBrowser, httpClient())
}

type result struct {
	session Session
	err     error
}

func login(ctx context.Context, baseURL string, openBrowser func(string) error, client *http.Client) (Session, error) {
	if err := ctx.Err(); err != nil {
		return Session{}, err
	}
	if !validOrigin(baseURL) {
		return Session{}, errUnavailable
	}
	l, err := net.ListenTCP("tcp4", &net.TCPAddr{IP: loopback.AsSlice()})
	if err != nil {
		return Session{}, errors.New("Lokale Anmeldung konnte nicht gestartet werden.")
	}
	defer l.Close()
	ctx, cancel := context.WithTimeout(ctx, loginTimeout)
	defer cancel()
	verifier := oauth2.GenerateVerifier()
	challenge := oauth2.S256ChallengeFromVerifier(verifier)
	done := make(chan result, 1)
	var once sync.Once
	receive := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		private(w)
		ticket := r.URL.Query().Get("ticket")
		if r.Method != "GET" || r.Host != l.Addr().String() || r.URL.Path != finishPath(challenge) || !validProof(ticket) {
			http.NotFound(w, r)
			return
		}
		once.Do(func() {
			session, err := redeem(ctx, client, baseURL, ticket, verifier)
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			page.Execute(w, err)
			done <- result{session, err}
		})
	})
	local := &http.Server{Handler: receive, ReadTimeout: 4 * time.Second, WriteTimeout: 16 * time.Second,
		IdleTimeout: time.Second, MaxHeaderBytes: 8192}
	stopped := make(chan error, 1)
	go func() { stopped <- local.Serve(l) }()
	defer local.Close()
	q := url.Values{"port": {strconv.Itoa(l.Addr().(*net.TCPAddr).Port)}, "challenge": {challenge}}
	if err := openBrowser(baseURL + startPath + "?" + q.Encode()); err != nil {
		return Session{}, errors.New("Der Systembrowser konnte nicht geöffnet werden.")
	}
	select {
	case out := <-done:
		closing, stop := context.WithTimeout(context.Background(), time.Second)
		defer stop()
		local.Shutdown(closing)
		return out.session, out.err
	case <-ctx.Done():
		if errors.Is(ctx.Err(), context.Canceled) {
			return Session{}, ctx.Err()
		}
		return Session{}, ErrUnauthorized
	case <-stopped:
		return Session{}, errUnavailable
	}
}

func redeem(ctx context.Context, client *http.Client, baseURL, ticket, verifier string) (Session, error) {
	form := url.Values{"ticket": {ticket}, "verifier": {verifier}}
	req, err := http.NewRequestWithContext(ctx, "POST", baseURL+exchangePath, strings.NewReader(form.Encode()))
	if err != nil {
		return Session{}, errUnavailable
	}
	req.Header.Set("Content-Type", "application/x-www-form-urlencoded")
	resp, err := client.Do(req)
	if err != nil {
		return Session{}, errUnavailable
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return Session{}, statusError(resp.StatusCode)
	}
	var session Session
	data, err := io.ReadAll(io.LimitReader(resp.Body, 1024))
	if err != nil || json.Unmarshal(data, &session) != nil || !session.valid() {
		return Session{}, errUnavailable
	}
	return session, nil
}

func (s Session) valid() bool {
	if !validProof(s.Token) || len(s.Name) != 16 {
		return false
	}
	for _, ch := range s.Name {
		if !(ch >= 'A' && ch <= 'Z' || ch >= '2' && ch <= '7') {
			return false
		}
	}
	return true
}

var page = template.Must(template.New("done").Parse(`<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>RoleplayCity · Anmeldung</title>
<style>body{display:grid;place-items:center;min-height:100vh;margin:0;background:#081729;color:#fff4d8;font:1rem/1.6 system-ui}
main{max-width:32rem;padding:2rem}b{color:#5ce2d2;text-transform:uppercase;letter-spacing:.13em;font-size:.83rem}h1{line-height:1.15}</style></head>
<body><main><b>RoleplayCity</b>{{if .}}<h1>Anmeldung nicht abgeschlossen</h1><p>{{.}}</p>
{{else}}<h1>Willkommen auf Lindenholm!</h1><p>Du bist angemeldet. Im Launcher kannst du jetzt weitermachen.</p>{{end}}
<p>Dieses Fenster kannst du schließen.</p></main></body></html>`))
