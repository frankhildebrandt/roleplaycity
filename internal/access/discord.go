package access

import (
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/base32"
	"encoding/json"
	"io"
	"net/http"
	"slices"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"golang.org/x/oauth2"
)

type discord struct {
	oauth           oauth2.Config
	client          *http.Client
	api, memberPath string
	resetRole       string
	teamRoles       []teamRole
	key             [32]byte
	resume          atomic.Int64
}

func newDiscord(c Config, roles []teamRole) discord {
	return discord{
		oauth: oauth2.Config{
			ClientID: c.ClientID,
			Endpoint: oauth2.Endpoint{
				AuthURL:   "https://discord.com/oauth2/authorize",
				TokenURL:  "https://discord.com/api/oauth2/token",
				AuthStyle: oauth2.AuthStyleInParams,
			},
			RedirectURL: c.BaseURL + callbackPath,
			Scopes:      []string{"identify", "guilds.members.read"},
		},
		api:        "https://discord.com/api/v10",
		memberPath: "/users/@me/guilds/" + c.GuildID + "/member",
		resetRole:  c.ResetRoleID,
		teamRoles:  roles,
		client:     httpClient(), key: [32]byte(c.IdentityKey),
	}
}

// The server-side key keeps the public, stable profile name unlinkable to a known Discord ID.
func (d *discord) name(id string) string {
	mac := hmac.New(sha256.New, d.key[:])
	mac.Write([]byte(id))
	return base32.StdEncoding.EncodeToString(mac.Sum(nil)[:10])
}

// The Discord ID never leaves the gateway except towards the bot.
type account struct {
	name, id, accessToken string
	expires               time.Time
	wake                  chan struct{}
	mu                    sync.Mutex
	checked               time.Time
	revoked               error
	canReset              bool
	teamRoles             []string
}

type identity struct{ ID string }

func (s *Server) authorize(ctx context.Context, code, verifier string) (*account, error) {
	d := &s.discord
	ctx = context.WithValue(ctx, oauth2.HTTPClient, d.client)
	grant, err := d.oauth.Exchange(ctx, code, oauth2.VerifierOption(verifier))
	if err != nil || !grant.Valid() || !strings.EqualFold(grant.TokenType, "Bearer") || len(grant.AccessToken) > 4096 {
		return nil, errUnavailable
	}
	var me identity
	if err = d.read(ctx, grant.AccessToken, "/users/@me", &me); err != nil {
		return nil, err
	}
	if !snowflake(me.ID) {
		return nil, errUnavailable
	}
	end := time.Now().Add(4 * time.Hour)
	if !grant.Expiry.IsZero() && grant.Expiry.Before(end) {
		end = grant.Expiry
	}
	user := &account{name: d.name(me.ID), id: me.ID, wake: make(chan struct{}, 1), accessToken: grant.AccessToken, expires: end}
	if err = s.verify(ctx, user, true); err != nil {
		return nil, err
	}
	return user, nil
}

// Coalesce membership checks on parallel downloads. Joining always checks Discord afresh.
func (s *Server) verify(ctx context.Context, a *account, force bool) error {
	a.mu.Lock()
	defer a.mu.Unlock()
	if a.revoked != nil {
		return a.revoked
	}
	if !time.Now().Before(a.expires) {
		return ErrUnauthorized
	}
	if !force && time.Since(a.checked) < s.recheck {
		return nil
	}
	var member struct {
		User    identity
		Pending bool
		Roles   []string
	}
	d := &s.discord
	if err := d.read(ctx, a.accessToken, d.memberPath, &member); err != nil {
		if err == ErrMembership || err == ErrUnauthorized {
			a.revoked = err
		}
		return err
	}
	if member.Pending || !snowflake(member.User.ID) || d.name(member.User.ID) != a.name {
		a.revoked = ErrMembership
		return a.revoked
	}
	a.canReset = d.resetRole != "" && slices.Contains(member.Roles, d.resetRole)
	a.teamRoles = d.memberTeamRoles(member.Roles)
	a.checked = time.Now()
	return nil
}

func (d *discord) read(ctx context.Context, token, path string, value any) error {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, d.api+path, nil)
	if err != nil {
		return errUnavailable
	}
	req.Header.Set("Authorization", "Bearer "+token)
	req.Header.Set("User-Agent", "RoleplayCity/1.0 (+https://github.com/frankhildebrandt/roleplaycity)")
	resp, err := d.client.Do(req)
	if err != nil {
		return errUnavailable
	}
	defer resp.Body.Close()
	switch resp.StatusCode {
	case http.StatusOK:
		body, err := io.ReadAll(io.LimitReader(resp.Body, 65537))
		if err != nil || len(body) > 65536 || json.Unmarshal(body, value) != nil {
			return errUnavailable
		}
		return nil
	case http.StatusUnauthorized:
		return ErrUnauthorized
	case http.StatusForbidden, http.StatusNotFound:
		return ErrMembership
	case http.StatusTooManyRequests:
		seconds, err := strconv.ParseFloat(resp.Header.Get("Retry-After"), 64)
		if err != nil || !(seconds >= 1) {
			seconds = 1
		}
		pause := time.Duration(min(seconds, 60) * float64(time.Second))
		d.resume.Store(time.Now().Add(pause).UnixNano())
		return errUnavailable
	default:
		return errUnavailable
	}
}

// Logins may still try. Only the periodic polls wait until Discord accepts requests again.
func (d *discord) throttled() bool { return time.Now().UnixNano() < d.resume.Load() }
