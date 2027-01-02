package access

import (
	"context"
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestOptionalTeamRoleIDs(t *testing.T) {
	cfg := Config{
		BaseURL: "https://example.test", ClientID: "11", GuildID: "22", ResetRoleID: "333",
		GameAddress: "127.0.0.1:27180", AdmissionsDir: t.TempDir(), IdentityKey: make([]byte, 32),
	}
	gate, err := New(cfg)
	if err != nil || len(gate.discord.memberTeamRoles([]string{"", "team", "333", "444"})) != 0 {
		t.Fatal("unconfigured roles must be disabled", err)
	}
	fields := []struct {
		name string
		id   *string
	}{
		{"team", &cfg.TeamRoleID},
		{"support", &cfg.SupportRoleID},
		{"moderation", &cfg.ModerationRoleID},
		{"development", &cfg.DevelopmentRoleID},
		{"leadership", &cfg.LeadershipRoleID},
		{"gamemaster", &cfg.GameMasterRoleID},
		{"whitelist", &cfg.WhitelistRoleID},
	}
	invalid := []string{"team", "0", "041", "+41", "41 ", "18446744073709551616", cfg.ClientID, cfg.GuildID, cfg.ResetRoleID}
	for i, field := range fields {
		for _, bad := range invalid {
			*field.id = bad
			if _, err := New(cfg); err == nil {
				t.Fatalf("%s accepted invalid ID %q", field.name, bad)
			}
		}
		*field.id = "444"
		gate, err := New(cfg)
		if err != nil {
			t.Fatal(err)
		}
		if got := gate.discord.memberTeamRoles([]string{"444"}); len(got) != 1 || got[0] != field.name {
			t.Fatalf("expected only %s, got %v", field.name, got)
		}
		for _, other := range fields[i+1:] {
			*other.id = *field.id
			if _, err := New(cfg); err == nil {
				t.Fatalf("%s and %s accepted the same ID", field.name, other.name)
			}
			*other.id = ""
		}
		*field.id = ""
	}
}

func TestTeamRolesAtLoginAndDuringPlay(t *testing.T) {
	x := newIsland(t, 40*time.Millisecond)
	x.roles.Store([]string{"888", "111", "999", "1234", "666", "333", "555", "444", "555", "777"})
	session := x.player(42)
	user, ok := x.gate.sessions.get(session.Token, false)
	if !ok || user.admission() != session.Name+"\nreset\nteam\nsupport\nmoderation\ndevelopment\nleadership\ngamemaster\nwhitelist" {
		t.Fatal("login must keep only verified roles, once each, in admission order")
	}

	x.roles.Store([]string{"555"})
	ctx, cancel := context.WithTimeout(t.Context(), 6*time.Second)
	defer cancel()
	err := session.play(ctx, x.edge.URL, func(context.Context, int) error {
		files, err := os.ReadDir(x.gate.admissions)
		if err != nil || len(files) != 1 {
			t.Fatal("expected a single active admission", err)
		}
		path := filepath.Join(x.gate.admissions, files[0].Name())
		if data, err := os.ReadFile(path); err != nil || string(data) != session.Name+"\nsupport" {
			t.Fatal("join must already reflect changes since login", err)
		}
		x.roles.Store([]string{"888", "444"})
		awaitAdmission(t, path, session.Name+"\nteam\nleadership")
		x.roles.Store([]string{"888"})
		awaitAdmission(t, path, session.Name+"\nleadership")
		x.roles.Store([]string{"111", "support", "leadership", "admin"})
		awaitAdmission(t, path, session.Name)
		x.roles.Store([]string{"333", "666"})
		awaitAdmission(t, path, session.Name+"\nreset\nmoderation")
		x.roles.Store([]string{"1234"})
		awaitAdmission(t, path, session.Name+"\ngamemaster")
		x.roles.Store([]string{"999"})
		awaitAdmission(t, path, session.Name+"\nwhitelist")
		x.roles.Store([]string{"111"})
		awaitAdmission(t, path, session.Name)
		return nil
	}, x.api)
	if err != nil {
		t.Fatal(err)
	}
	x.checkCleanup()
	x.member.Store(2)
	if err := x.gate.verify(ctx, user, true); err != ErrMembership || user.admission() != session.Name {
		t.Fatal("a mismatched identity must revoke all grants", err)
	}
}

// Neither an outage nor a rate limit may look like a withdrawn whitelist.
func TestRolesSurviveShortOutage(t *testing.T) {
	x := newIsland(t, time.Minute)
	x.gate.poll = 20 * time.Millisecond
	x.roles.Store([]string{"999"})
	session := x.player(42)
	ctx, cancel := context.WithTimeout(t.Context(), 6*time.Second)
	defer cancel()
	err := session.play(ctx, x.edge.URL, func(live context.Context, _ int) error {
		files, err := os.ReadDir(x.gate.admissions)
		if err != nil || len(files) != 1 {
			t.Fatal("expected a single active admission", err)
		}
		path := filepath.Join(x.gate.admissions, files[0].Name())
		x.member.Store(500)
		for before := x.checks.Load(); x.checks.Load() < before+3; time.Sleep(5 * time.Millisecond) {
			if live.Err() != nil {
				t.Fatal("a short outage ended the session")
			}
		}
		awaitAdmission(t, path, session.Name+"\nwhitelist")

		x.member.Store(429)
		for !x.gate.discord.throttled() {
			time.Sleep(5 * time.Millisecond)
		}
		before := x.checks.Load()
		time.Sleep(200 * time.Millisecond)
		if x.checks.Load() != before || live.Err() != nil {
			t.Fatal("polling must pause without ending the session")
		}
		x.member.Store(200)
		x.roles.Store([]string{"111"})
		x.gate.discord.resume.Store(0)
		awaitAdmission(t, path, session.Name)
		return nil
	}, x.api)
	if err != nil {
		t.Fatal(err)
	}
}

func awaitAdmission(t *testing.T, path, want string) {
	t.Helper()
	deadline := time.Now().Add(1500 * time.Millisecond)
	for {
		// Opening the old record while it is being replaced can block the rename on Windows.
		info, err := os.Stat(path)
		var record []byte
		if err == nil && info.Size() == int64(len(want)) {
			record, err = os.ReadFile(path)
			if err == nil && string(record) == want {
				return
			}
		}
		if time.Now().After(deadline) {
			if err != nil {
				t.Fatal(err)
			}
			t.Fatalf("admission %q (%d bytes), want %q", record, info.Size(), want)
		}
		time.Sleep(5 * time.Millisecond)
	}
}
