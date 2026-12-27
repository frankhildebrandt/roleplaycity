package access

import (
	"encoding/json"
	"net/http"
	"net/url"
	"strconv"
	"time"

	"golang.org/x/oauth2"
)

const cookieName = "__Host-rpc-login"

type attempt struct {
	port                uint16
	challenge, verifier string
}

type ticket struct {
	challenge string
	account   *account
	err       error
}

func browserCookie(w http.ResponseWriter, value string, seconds int) {
	http.SetCookie(w, &http.Cookie{Name: cookieName, Value: value, Path: "/", MaxAge: seconds,
		HttpOnly: true, Secure: true, SameSite: http.SameSiteLaxMode})
}

func private(w http.ResponseWriter) {
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("Referrer-Policy", "no-referrer")
	w.Header().Set("X-Content-Type-Options", "nosniff")
	w.Header().Set("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'")
}

// Separate proofs bind the browser to Discord's callback and the ticket to the launcher.
func (s *Server) start(w http.ResponseWriter, r *http.Request) {
	private(w)
	q := r.URL.Query()
	port, err := strconv.ParseUint(q.Get("port"), 10, 16)
	challenge := q.Get("challenge")
	if r.Method != "GET" || err != nil || port < 1024 || !validProof(challenge) {
		http.Error(w, "Bitte starte die Anmeldung im Launcher.", http.StatusBadRequest)
		return
	}
	if !s.starts.allow(r) {
		w.Header().Set("Retry-After", "60")
		http.Error(w, "Zu viele Anmeldungen. Bitte warte eine Minute.", http.StatusTooManyRequests)
		return
	}
	id, state := oauth2.GenerateVerifier(), oauth2.GenerateVerifier()
	a := attempt{port: uint16(port), challenge: challenge, verifier: oauth2.GenerateVerifier()}
	if !s.attempts.put(id+state, a, time.Now().Add(loginTimeout)) {
		deny(w, errUnavailable)
		return
	}
	browserCookie(w, id, int(loginTimeout.Seconds()))
	target := s.discord.oauth.AuthCodeURL(state, oauth2.S256ChallengeOption(a.verifier))
	http.Redirect(w, r, target, http.StatusSeeOther)
}

func (s *Server) callback(w http.ResponseWriter, r *http.Request) {
	private(w)
	c, err := r.Cookie(cookieName)
	state := r.URL.Query().Get("state")
	if r.Method != "GET" || err != nil || !validProof(c.Value) || !validProof(state) {
		deny(w, ErrUnauthorized)
		return
	}
	a, ok := s.attempts.get(c.Value+state, true)
	if !ok {
		deny(w, ErrUnauthorized)
		return
	}
	browserCookie(w, "", -1)
	t := ticket{challenge: a.challenge, err: errDeclined}
	q := r.URL.Query()
	if code := q.Get("code"); !q.Has("error") && len(code) > 0 && len(code) <= 1024 {
		t.account, t.err = s.authorize(r.Context(), code, a.verifier)
	}
	handoff := oauth2.GenerateVerifier()
	if !s.tickets.put(handoff, t, time.Now().Add(time.Minute)) {
		deny(w, errUnavailable)
		return
	}
	target := url.URL{Scheme: "http", Host: "127.0.0.1:" + strconv.Itoa(int(a.port)), Path: finishPath(a.challenge), RawQuery: "ticket=" + handoff}
	http.Redirect(w, r, target.String(), http.StatusSeeOther)
}

func finishPath(challenge string) string { return "/finish/" + challenge }

// Consume each ticket exactly once. No bearer credentials travel through the browser.
func (s *Server) exchange(w http.ResponseWriter, r *http.Request) {
	private(w)
	r.Body = http.MaxBytesReader(w, r.Body, 1024)
	if r.Header.Get("Origin") != "" || r.URL.RawQuery != "" || r.ParseForm() != nil {
		deny(w, ErrUnauthorized)
		return
	}
	code, verifier := r.PostForm.Get("ticket"), r.PostForm.Get("verifier")
	if !validProof(code) || !validProof(verifier) {
		deny(w, ErrUnauthorized)
		return
	}
	t, ok := s.tickets.get(code, true)
	if !ok || t.challenge != oauth2.S256ChallengeFromVerifier(verifier) {
		deny(w, ErrUnauthorized)
		return
	}
	if t.err != nil {
		deny(w, t.err)
		return
	}
	session := Session{Token: oauth2.GenerateVerifier(), Name: t.account.name}
	if !s.sessions.put(session.Token, t.account, t.account.expires) {
		deny(w, errUnavailable)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(session)
}
