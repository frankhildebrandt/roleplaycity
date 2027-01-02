// Package access handles Discord membership, launcher sessions and the encrypted
// transport between the two loopback-only ENet endpoints.
package access

import (
	"context"
	"encoding/base64"
	"errors"
	"net"
	"net/http"
	"net/netip"
	"net/url"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"time"
)

// Config belongs to the gateway. IdentityKey must be stable across releases.
type Config struct {
	BaseURL, ClientID, GuildID, GameAddress, AdmissionsDir string
	ResetRoleID                                            string
	TeamRoleID, SupportRoleID, ModerationRoleID            string
	DevelopmentRoleID, LeadershipRoleID                    string
	WhitelistRoleID                                        string
	// RoleSocket leads to the bot, the only service that can assign the whitelist role.
	RoleSocket string
	// JournalSocket leads to the bot as well. It keeps the logs for the team.
	JournalSocket, Version string
	IdentityKey            []byte
}

// Session is held in memory in the launcher. Token is unrelated to the Discord grant.
type Session struct{ Token, Name string }

var (
	ErrUnauthorized = errors.New("Sitzung abgelaufen. Bitte erneut mit Discord anmelden.")
	ErrMembership   = errors.New("Bitte tritt RoleplayCity auf Discord bei und schließe die Aufnahme ab.")
	ErrConnected    = errors.New("Du bist bereits mit Lindenholm verbunden.")
	errDeclined     = errors.New("Die Discord-Anmeldung wurde abgebrochen.")
	errUnavailable  = errors.New("Die Anmeldung ist gerade nicht erreichbar. Bitte versuche es erneut.")
	ErrInterrupted  = errors.New("Verbindung zu Lindenholm unterbrochen. Bitte versuche es erneut.")
)

const (
	startPath    = "/auth/discord/start"
	callbackPath = "/auth/discord/callback"
	exchangePath = "/auth/discord/exchange"
	playPath     = "/play"
	loginTimeout = 5 * time.Minute
)

type Server struct {
	discord    discord
	backend    *net.UDPAddr
	admissions string
	starts     startLimit
	attempts   cache[attempt]
	tickets    cache[ticket]
	sessions   cache[*account]
	active     sync.Map
	// Roles are polled during play. A session survives failed polls until the last success is recheck old.
	poll, recheck time.Duration
	assign        func(ctx context.Context, member, officer string) string
	journal       *chronicle
}

// New requires an HTTPS origin and a single local game socket.
func New(c Config) (*Server, error) {
	endpoint, err := netip.ParseAddrPort(c.GameAddress)
	if err != nil || endpoint.Addr() != loopback || endpoint.Port() == 0 || !filepath.IsAbs(c.AdmissionsDir) {
		return nil, errors.New("access requires a fixed 127.0.0.1 endpoint and absolute admissions directory")
	}
	if !validOrigin(c.BaseURL) || !snowflake(c.ClientID) || !snowflake(c.GuildID) || len(c.IdentityKey) != 32 ||
		(c.ResetRoleID != "" && (!snowflake(c.ResetRoleID) || c.ResetRoleID == c.GuildID)) {
		return nil, errors.New("access requires an HTTPS origin, Discord IDs and a 32-byte identity key")
	}
	roles, err := c.teamRoles()
	if err != nil {
		return nil, err
	}
	return &Server{
		discord:    newDiscord(c, roles),
		backend:    net.UDPAddrFromAddrPort(endpoint),
		admissions: c.AdmissionsDir,
		poll:       15 * time.Second,
		recheck:    2 * time.Minute,
		assign:     assignOver(c.RoleSocket),
		journal:    newChronicle(c.JournalSocket, c.Version),
	}, nil
}

func validOrigin(raw string) bool {
	u, err := url.Parse(raw)
	return err == nil && u.Scheme == "https" && u.Hostname() != "" && u.User == nil && raw == "https://"+u.Host
}

func snowflake(id string) bool {
	n, err := strconv.ParseUint(id, 10, 64)
	return err == nil && n != 0 && strconv.FormatUint(n, 10) == id
}

func validProof(raw string) bool {
	if len(raw) != 43 {
		return false
	}
	proof, err := base64.RawURLEncoding.Strict().DecodeString(raw)
	return err == nil && len(proof) == 32
}

// Refuse redirects before sending any credential to an unexpected recipient.
func httpClient() *http.Client {
	return &http.Client{Timeout: 12 * time.Second, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
}

// Register adds the browser flow, desktop exchange and authenticated socket.
func (s *Server) Register(mux *http.ServeMux) {
	mux.HandleFunc("GET "+startPath, s.start)
	mux.HandleFunc("GET "+callbackPath, s.callback)
	mux.HandleFunc("POST "+exchangePath, s.exchange)
	mux.HandleFunc("GET "+playPath, s.play)
}

func (s *Server) authenticated(r *http.Request) *account {
	token, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
	if !ok || len(r.Header.Values("Authorization")) != 1 || !validProof(token) {
		return nil
	}
	user, _ := s.sessions.get(token, false)
	return user
}

// Protect authenticates launcher downloads without browser cookies.
func (s *Server) Protect(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Cache-Control", "private, no-store")
		user := s.authenticated(r)
		if user == nil {
			deny(w, ErrUnauthorized)
			return
		}
		if err := s.verify(r.Context(), user, false); err != nil {
			deny(w, err)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func deny(w http.ResponseWriter, err error) {
	code := http.StatusServiceUnavailable
	switch err {
	case ErrUnauthorized:
		w.Header().Set("WWW-Authenticate", "Bearer")
		code = http.StatusUnauthorized
	case ErrMembership:
		code = http.StatusForbidden
	case ErrConnected:
		code = http.StatusConflict
	case errDeclined:
		code = http.StatusUnprocessableEntity
	}
	http.Error(w, err.Error(), code)
}

func statusError(status int) error {
	switch status {
	case http.StatusUnauthorized:
		return ErrUnauthorized
	case http.StatusForbidden:
		return ErrMembership
	case http.StatusConflict:
		return ErrConnected
	case http.StatusUnprocessableEntity:
		return errDeclined
	default:
		return errUnavailable
	}
}
