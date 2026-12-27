package main

import (
	"context"
	"errors"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"slices"
	"testing"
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

// A test game waits for its owner to release the pipe or cancel the game's context.
func TestGamePeer(t *testing.T) {
	mode := os.Getenv("RPC_TEST_GAME")
	if mode == "" {
		return
	}
	if _, err := io.Copy(io.Discard, os.Stdin); err != nil {
		t.Fatal(err)
	}
	if mode == "crash" {
		os.Exit(3)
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
	cmd.Args = []string{exe, "-test.run=^TestGamePeer$"}
	cmd.Env = append(os.Environ(), "RPC_TEST_GAME=wait")
	stdin, err := cmd.StdinPipe()
	if err != nil {
		t.Fatal(err)
	}
	defer stdin.Close()
	if err := runGame(cmd, cancel); !errors.Is(err, errGame) || cmd.ProcessState == nil || cmd.ProcessState.Success() {
		t.Fatalf("game should have stopped on cancellation, got %v", err)
	}
}

func TestFailedStartKeepsWindow(t *testing.T) {
	cmd := exec.CommandContext(t.Context(), filepath.Join(t.TempDir(), binary("missing")))
	err := runGame(cmd, func() { t.Error("closed the window before a successful start") })
	if !errors.Is(err, errGame) {
		t.Fatal(err)
	}
}
