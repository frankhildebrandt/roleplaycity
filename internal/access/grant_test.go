package access

import (
	"context"
	"encoding/binary"
	"io"
	"net"
	"os"
	"path/filepath"
	"runtime"
	"testing"
	"time"
)

func TestTeamGrantsWhitelistInGame(t *testing.T) {
	x := newIsland(t, time.Minute)
	x.roles.Store([]string{"111"})
	guest, officer := x.player(42), x.player(43)
	ctx, cancel := context.WithTimeout(t.Context(), 8*time.Second)
	defer cancel()
	calls, answer := 0, roleGranted
	x.gate.assign = func(_ context.Context, member, by string) string {
		calls++
		if member != "42" || by != "43" {
			t.Errorf("wrong accounts: %s by %s", member, by)
		}
		if answer == roleGranted {
			x.roles.Store([]string{"999"})
		}
		return answer
	}
	if got := x.gate.grant(ctx, officer.Name, guest.Name); got != roleRefused || calls != 0 {
		t.Fatal("both players must be connected", got)
	}
	err := guest.play(ctx, x.edge.URL, func(ctx context.Context, _ int) error {
		files, err := os.ReadDir(x.gate.admissions)
		if err != nil || len(files) != 1 {
			t.Fatal("expected a single active admission", err)
		}
		path := filepath.Join(x.gate.admissions, files[0].Name())
		return officer.play(ctx, x.edge.URL, func(ctx context.Context, _ int) error {
			// The whitelist, the reset grant and the direction of scenes let nobody in.
			for _, roles := range [][]string{{"111"}, {"999", "333"}, {"1234"}} {
				x.roles.Store(roles)
				if got := x.gate.grant(ctx, officer.Name, guest.Name); got != roleRefused || calls != 0 {
					t.Fatal("only the team may grant", roles, got)
				}
			}
			for i, role := range []string{"444", "555", "666", "777", "888"} {
				x.roles.Store([]string{role})
				if x.gate.grant(ctx, officer.Name, officer.Name) != roleRefused || x.gate.grant(ctx, officer.Name, "Nobody") != roleRefused {
					t.Fatal("expected another connected player")
				}
				answer = roleDenied
				if got := x.gate.grant(ctx, officer.Name, guest.Name); got != roleDenied || calls != i+1 {
					t.Fatal("bot answer must reach the game", got, calls)
				}
			}
			x.member.Store(500)
			if got := x.gate.grant(ctx, officer.Name, guest.Name); got != roleOffline || calls != 5 {
				t.Fatal("an unconfirmed team role must not grant", got)
			}
			x.member.Store(200)
			answer = roleGranted
			// The regular poll is a minute away. The guest must be admitted at once.
			if got := x.gate.grant(ctx, officer.Name, guest.Name); got != roleGranted {
				t.Fatal(got)
			}
			awaitAdmission(t, path, guest.Name+"\nwhitelist")
			return nil
		}, x.api)
	}, x.api)
	if err != nil {
		t.Fatal(err)
	}
	x.checkCleanup()
}

func TestGrantSockets(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("the services run on Linux")
	}
	dir, err := os.MkdirTemp("", "rpc-")
	if err != nil {
		t.Fatal(err)
	}
	defer os.RemoveAll(dir)
	path := filepath.Join(dir, "roles.sock")
	assign := assignOver(path)
	if assign(t.Context(), "42", "43") != roleOffline {
		t.Fatal("a missing bot must read as offline")
	}
	bot, err := net.Listen("unix", path)
	if err != nil {
		t.Fatal(err)
	}
	defer bot.Close()
	for _, test := range [][2]string{{"granted", roleGranted}, {"denied", roleDenied}, {"refused", roleRefused}, {"", roleOffline}, {"yes", roleOffline}} {
		go func() {
			conn, err := bot.Accept()
			if err != nil {
				return
			}
			defer conn.Close()
			if request, err := readFrame(conn, 64); err != nil || request != "42 43" {
				t.Errorf("unexpected request %q, %v", request, err)
			}
			io.WriteString(conn, test[0])
		}()
		if got := assign(t.Context(), "42", "43"); got != test[1] {
			t.Fatalf("%q became %q", test[0], got)
		}
	}

	x := newIsland(t, time.Minute)
	path = filepath.Join(dir, "grant.sock")
	for range 2 {
		listener, err := x.gate.ListenGrants(path)
		if err != nil {
			t.Fatal(err)
		}
		if info, err := os.Stat(path); err != nil || info.Mode().Perm() != 0660 {
			t.Fatal("the game service needs group access only", err)
		}
		for request, want := range map[string]string{"Anna Ben": roleRefused, "Anna": "", "": ""} {
			conn, err := net.Dial("unix", path)
			if err != nil {
				t.Fatal(err)
			}
			conn.Write(append(binary.BigEndian.AppendUint32(nil, uint32(len(request))), request...))
			if got, _ := io.ReadAll(conn); string(got) != want {
				t.Fatalf("%q: %q", request, got)
			}
			conn.Close()
		}
		listener.Close()
	}
}
