package main

import (
	"context"
	"errors"
	"os/exec"
	"path/filepath"
	"runtime"
	"strconv"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
)

var errGame = errors.New("game process failed")

func binary(name string) string {
	if runtime.GOOS == "windows" {
		return name + ".exe"
	}
	return name
}

func window(ctx context.Context, exe string) *exec.Cmd {
	dir := filepath.Dir(exe)
	cmd := exec.CommandContext(ctx, filepath.Join(dir, binary("roleplaycity-ui")))
	cmd.Dir = dir
	if runtime.GOOS == "darwin" && filepath.Base(dir) == "MacOS" {
		cmd.Dir = filepath.Join(filepath.Dir(dir), "Resources")
	}
	return cmd
}

func play(ctx context.Context, session access.Session, dir string, started func()) error {
	return session.Play(ctx, baseURL, func(gameCtx context.Context, port int) error {
		if !filepath.IsAbs(dir) {
			return errGame
		}
		return runGame(game(gameCtx, dir, session.Name, port), started)
	})
}

// Hand off the window only after the OS has started the game. Keep the relay alive until Wait returns.
func runGame(cmd *exec.Cmd, started func()) error {
	var tail stderrTail
	cmd.Stderr = &tail
	cmd.WaitDelay = 2 * time.Second
	if err := cmd.Start(); err != nil {
		return startFailure(err)
	}
	started()
	if err := cmd.Wait(); err != nil {
		return exitFailure(err, tail)
	}
	return nil
}

// Only the pseudonym and local endpoint cross the process boundary.
func game(ctx context.Context, dir, name string, port int) *exec.Cmd {
	cmd := exec.CommandContext(ctx, filepath.Join(dir, binary("roleplaycity")), "client", "--name", name,
		"--host", "127.0.0.1", "--port", strconv.Itoa(port))
	cmd.Dir = dir
	noConsole(cmd)
	return cmd
}
