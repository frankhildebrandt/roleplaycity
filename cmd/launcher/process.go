package main

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"io"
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

// Keep protocol output on its own pipe. Closing this window also interrupts a login, update or game.
func serve(parent context.Context, ui *exec.Cmd, run func(context.Context, <-chan string, display)) error {
	input, err := ui.StdinPipe()
	if err != nil {
		return err
	}
	defer input.Close()
	output, err := ui.StdoutPipe()
	if err != nil {
		return err
	}
	defer output.Close()
	if err := ui.Start(); err != nil {
		return err
	}

	ctx, cancel := context.WithCancel(parent)
	defer cancel()
	commands := make(chan string, 1)
	finished := make(chan struct{})
	go func() {
		defer close(finished)
		defer cancel()
		readCommands(ctx, output, commands)
	}()
	run(ctx, commands, func(phase string, percent int, message string) {
		if ctx.Err() != nil {
			return
		}
		if _, err := fmt.Fprintf(input, "%s\t%d\t%s\n", phase, percent, message); err != nil {
			cancel()
		}
	})
	cancel()
	input.Close()
	timeout := time.AfterFunc(2*time.Second, func() { ui.Process.Kill() })
	defer timeout.Stop()
	<-finished
	err = ui.Wait()
	if parent.Err() != nil {
		return nil
	}
	return err
}

func readCommands(ctx context.Context, output io.Reader, commands chan<- string) {
	scanner := bufio.NewScanner(output)
	for scanner.Scan() {
		action := scanner.Text()
		switch action {
		case "login", "play", "retry":
			select {
			case commands <- action:
			case <-ctx.Done():
				return
			}
		default:
			return
		}
	}
}

func play(ctx context.Context, session access.Session, dir string) error {
	return session.Play(ctx, baseURL, func(gameCtx context.Context, port int) error {
		if !filepath.IsAbs(dir) {
			return errGame
		}
		cmd := game(gameCtx, dir, session.Name, port)
		if err := cmd.Run(); err != nil {
			return errGame
		}
		return nil
	})
}

// Only the pseudonym and local endpoint cross the process boundary.
func game(ctx context.Context, dir, name string, port int) *exec.Cmd {
	cmd := exec.CommandContext(ctx, filepath.Join(dir, binary("roleplaycity")), "client", "--name", name,
		"--host", "127.0.0.1", "--port", strconv.Itoa(port))
	cmd.Dir = dir
	noConsole(cmd)
	return cmd
}
