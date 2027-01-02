package access

import (
	"bufio"
	"context"
	"fmt"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

// Start the dedicated server behind the gateway and prepare a directory in which the same binary runs test clients.
// The result is the path of that client.
func (x *island) native(ctx context.Context, binary, root string, env ...string) string {
	x.t.Helper()
	ctx, cancel := context.WithCancel(ctx)
	gamePort := x.game.LocalAddr().(*net.UDPAddr).Port
	x.game.Close()
	server := exec.CommandContext(ctx, binary, "--port", strconv.Itoa(gamePort))
	server.Dir = root
	server.Env = append(append(os.Environ(), "RPC_ADMISSIONS="+x.gate.admissions, "RPC_PROFILES="+x.t.TempDir()), env...)
	server.Stderr = os.Stderr
	output, err := server.StdoutPipe()
	if err != nil {
		x.t.Fatal(err)
	}
	if err = server.Start(); err != nil {
		x.t.Fatal(err)
	}
	x.t.Cleanup(func() { cancel(); server.Wait() })
	log := bufio.NewScanner(output)
	if !log.Scan() || !strings.Contains(log.Text(), fmt.Sprintf("127.0.0.1:%d", gamePort)) {
		x.t.Fatalf("dedicated server startup: %s", log.Text())
	}
	dir := x.t.TempDir()
	if err = os.Symlink(filepath.Join(root, "assets"), filepath.Join(dir, "assets")); err != nil {
		x.t.Fatal(err)
	}
	clients := filepath.Join(dir, "headless-clients")
	if err = os.Symlink(binary, clients); err != nil {
		x.t.Fatal(err)
	}
	return clients
}

// This optional test uses the same native ENet and Opus bindings as a real client.
// Set RPC_TEST_SERVER to an absolute path to the dedicated macOS or Linux binary.
func TestNative(t *testing.T) {
	binary := os.Getenv("RPC_TEST_SERVER")
	if binary == "" {
		t.Skip("set RPC_TEST_SERVER for native round-trip")
	}
	root, err := filepath.Abs("../..")
	if err != nil {
		t.Fatal(err)
	}
	x := newIsland(t, 5*time.Minute)
	a, b := x.player(42), x.player(43)
	// The escort admits the guest at the counter. Unix socket paths must stay short.
	local, err := os.MkdirTemp("", "rpc-")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { os.RemoveAll(local) })
	socket := filepath.Join(local, "grant.sock")
	grants, err := x.gate.ListenGrants(socket)
	if err != nil {
		t.Fatal(err)
	}
	defer grants.Close()
	team := &readers{}
	team.listen(x.gate.journal)
	reports, err := x.gate.ListenJournal(filepath.Join(local, "journal.sock"))
	if err != nil {
		t.Fatal(err)
	}
	defer reports.Close()
	assigned := 0
	x.gate.assign = func(_ context.Context, member, officer string) string {
		if member != "42" || officer != "43" {
			t.Errorf("unexpected grant for %s by %s", member, officer)
			return roleRefused
		}
		assigned++
		x.roles.Store([]string{"888", "999"})
		return roleGranted
	}

	// Two clients walk through both checkpoints at the server’s fixed movement speed. That alone takes 43 seconds,
	// and a shared runner needs up to ten more. Every step has its own limit in testdata, so this only ends a hang.
	ctx, cancel := context.WithTimeout(t.Context(), 2*time.Minute)
	defer cancel()
	clients := x.native(ctx, binary, root, "RPC_GRANT_SOCKET="+socket, "RPC_JOURNAL_SOCKET="+filepath.Join(local, "journal.sock"))
	if err = os.CopyFS(filepath.Dir(clients), os.DirFS("testdata")); err != nil {
		t.Fatal(err)
	}
	// Only the first session has the explicitly configured leadership role.
	x.roles.Store([]string{"888"})
	err = a.play(ctx, x.edge.URL, func(ctx context.Context, first int) error {
		x.roles.Store([]string{"333", "444", "555", "666", "777"})
		return b.play(ctx, x.edge.URL, func(ctx context.Context, second int) error {
			cmd := exec.CommandContext(ctx, clients, root, strconv.Itoa(first), a.Name, strconv.Itoa(second), b.Name)
			out, err := cmd.CombinedOutput()
			if err != nil {
				return fmt.Errorf("native clients: %w %s", err, out)
			}
			t.Log(strings.TrimSpace(string(out)))
			return nil
		}, x.api)
	}, x.api)
	if err != nil {
		t.Fatal(err)
	}
	if assigned != 1 {
		t.Errorf("expected one whitelist grant, got %d", assigned)
	}
	stays := map[string]string{}
	for _, event := range team.await(t, 4) {
		switch {
		case event.Kind == journal.Login:
			stays[event.Session] = event.Person.Discord
		case event.Kind == journal.Logout && (event.Reason != "quit" || stays[event.Session] != event.Person.Discord):
			t.Errorf("wrong logout %+v", event)
		}
		t.Log(event.Kind, event.Reason, event.Person.Discord, event.Person.Figure)
	}
	if len(stays) != 2 {
		t.Error("expected both logins", stays)
	}
	x.checkCleanup()
}
