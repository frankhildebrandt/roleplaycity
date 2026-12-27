package main

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"slices"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

func TestExecutablePaths(t *testing.T) {
	root := t.TempDir()
	dir := filepath.Join(root, "Game Folder")
	cmd := game(t.Context(), dir, "ABCDE", 31000)
	if cmd.Dir != dir || cmd.Path != filepath.Join(dir, binary("roleplaycity")) || cmd.Env != nil ||
		!slices.Equal(cmd.Args[1:], []string{"client", "--name", "ABCDE", "--host", "127.0.0.1", "--port", "31000"}) {
		t.Error("unexpected game command")
	}
	resources := dir
	if runtime.GOOS == "darwin" {
		dir = filepath.Join(root, "Contents", "MacOS")
		resources = filepath.Join(root, "Contents", "Resources")
	}
	ui := window(t.Context(), filepath.Join(dir, binary("RoleplayCity")))
	if ui.Dir != resources || ui.Path != filepath.Join(dir, binary("roleplaycity-ui")) || len(ui.Args) != 1 || ui.Env != nil {
		t.Error("unexpected launcher command")
	}
}

// This peer runs in a child test process, exercising real stdin/stdout pipes without a browser or graphics.
func TestWindowPeer(t *testing.T) {
	stop := os.Getenv("RPC_TEST_WINDOW")
	if stop == "" {
		return
	}
	input := bufio.NewScanner(os.Stdin)
	for input.Scan() {
		fields := strings.Split(input.Text(), "\t")
		if len(fields) != 3 || strings.Contains(input.Text(), "test-private") {
			t.Fatal("bad status line")
		}
		pct, err := strconv.Atoi(fields[1])
		if err != nil || pct < 0 || pct > 100 {
			t.Fatal("bad progress")
		}
		switch fields[0] {
		case stop:
			fmt.Println("quit")
			return
		case "login":
			fmt.Println("login")
		case "ready":
			fmt.Println("play")
		case "error":
			t.Fatal("unexpected failure")
		}
	}
	t.Fatal("no final status")
}

func TestClosingWindowCancelsWork(t *testing.T) {
	configured(t)
	for _, stop := range []string{"auth", "download", "playing"} {
		t.Run(stop, func(t *testing.T) {
			ctx, cancel := context.WithTimeout(t.Context(), 10*time.Second)
			defer cancel()
			peer := exec.CommandContext(ctx, os.Args[0], "-test.run=^TestWindowPeer$")
			peer.Env = append(os.Environ(), "RPC_TEST_WINDOW="+stop)
			interrupted := ""
			block := func(ctx context.Context, phase string) error {
				if phase != stop {
					return nil
				}
				<-ctx.Done()
				interrupted = phase
				return ctx.Err()
			}
			app := controller{
				login: func(ctx context.Context) (access.Session, error) {
					return access.Session{Token: "test-private"}, block(ctx, "auth")
				},
				install: func(ctx context.Context, _ update.Options) (string, error) { return "game", block(ctx, "download") },
				play:    func(ctx context.Context, _ access.Session, _ string) error { return block(ctx, "playing") },
			}
			if err := serve(ctx, peer, app.run); err != nil || ctx.Err() != nil || interrupted != stop || !peer.ProcessState.Success() {
				t.Fatalf("shutdown while %s: %v, %v, last step %s", stop, err, ctx.Err(), interrupted)
			}
		})
	}
}

func TestExitTerminatesGame(t *testing.T) {
	ctx, cancel := context.WithCancel(t.Context())
	defer cancel()
	cmd := game(ctx, t.TempDir(), "Test", 10000)
	exe, err := os.Executable()
	if err != nil {
		t.Fatal(err)
	}
	cmd.Path = exe
	cmd.Args = []string{exe, "-test.run=^TestWindowPeer$"}
	cmd.Env = append(os.Environ(), "RPC_TEST_WINDOW=playing")
	stdin, err := cmd.StdinPipe()
	if err != nil {
		t.Fatal(err)
	}
	defer stdin.Close()
	if err := cmd.Start(); err != nil {
		t.Fatal(err)
	}
	cancel()
	var exit *exec.ExitError
	if err := cmd.Wait(); !errors.As(err, &exit) || cmd.ProcessState == nil {
		t.Fatalf("game should have stopped on cancellation, got %v", err)
	}
}
