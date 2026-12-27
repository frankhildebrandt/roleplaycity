package main

import (
	"context"
	"errors"
	"os"
	"os/exec"
	"testing"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

const signIn = "login:login auth download ready:play"

func fakeController() controller {
	return controller{
		login: func(context.Context) (access.Session, error) {
			return access.Session{Token: "test-private", Name: "TestUser"}, nil
		},
		install: func(context.Context, update.Options) (string, error) { return "checked", nil },
	}
}

func TestClosingWindowCancelsWork(t *testing.T) {
	configured(t)
	t.Run("idle", func(t *testing.T) {
		new(windowPeers).run(t, fakeController(), "login:quit")
		new(windowPeers).run(t, fakeController(), "login:login auth download ready:quit")
	})
	t.Run("login", func(t *testing.T) {
		app := fakeController()
		app.login = func(ctx context.Context) (access.Session, error) {
			<-ctx.Done()
			return access.Session{}, ctx.Err()
		}
		new(windowPeers).run(t, app, "login:login auth:quit")
	})
	t.Run("update", func(t *testing.T) {
		app := fakeController()
		app.install = func(ctx context.Context, _ update.Options) (string, error) {
			<-ctx.Done()
			return "", ctx.Err()
		}
		new(windowPeers).run(t, app, "login:login auth download:quit")
	})
}

func TestCanceledLoginDoesNotReopen(t *testing.T) {
	configured(t)
	app := fakeController()
	app.login = func(context.Context) (access.Session, error) {
		return access.Session{}, errors.New("test-private")
	}
	new(windowPeers).run(t, app, "login:login auth login:quit")
}

// A game can finish only after the UI has shut down and the session is still alive.
func (w *windowPeers) play(t *testing.T, ctx context.Context, started func(), mode string) error {
	t.Helper()
	gameCtx, disconnect := context.WithCancel(ctx)
	defer disconnect()
	cmd := exec.CommandContext(gameCtx, os.Args[0], "-test.run=^TestGamePeer$")
	cmd.Env = append(os.Environ(), "RPC_TEST_GAME="+mode, "GORACE=atexit_sleep_ms=0")
	input, err := cmd.StdinPipe()
	if err != nil {
		t.Fatal(err)
	}
	defer input.Close()
	err = runGame(cmd, func() {
		started()
		w.checkStopped(t)
		if gameCtx.Err() != nil {
			t.Error("window closed the game session")
		}
		switch mode {
		case "disconnect":
			disconnect()
		case "shutdown":
			w.stop()
		default:
			input.Close()
		}
	})
	if mode == "disconnect" {
		if !errors.Is(err, errGame) || cmd.ProcessState == nil || cmd.ProcessState.Success() {
			t.Fatal("disconnect did not stop the client")
		}
		return errors.New("test-private")
	}
	return err
}

func TestWindowReturnsAfterEveryGame(t *testing.T) {
	configured(t)
	var peers windowPeers
	app := fakeController()
	app.play = func(ctx context.Context, _ access.Session, _ string, started func()) error {
		return peers.play(t, ctx, started, "normal")
	}
	peers.run(t, app, signIn+" download playing:play exit", "ready:play download playing exit", "ready:quit")
}

func TestLauncherShutdownDoesNotReopen(t *testing.T) {
	configured(t)
	var peers windowPeers
	app := fakeController()
	app.play = func(ctx context.Context, _ access.Session, _ string, started func()) error {
		return peers.play(t, ctx, started, "shutdown")
	}
	peers.run(t, app, signIn+" download playing exit")
}

func TestClosingWindowDuringStartup(t *testing.T) {
	configured(t)
	for _, script := range []string{signIn + ",quit", signIn, signIn + " download:quit", signIn + " download playing:quit"} {
		t.Run(script, func(t *testing.T) {
			var peers windowPeers
			app := fakeController()
			app.play = func(ctx context.Context, _ access.Session, _ string, started func()) error {
				<-peers.current.ctx.Done()
				return peers.play(t, ctx, started, "normal")
			}
			peers.run(t, app, script, "ready:quit")
		})
	}
}

func TestWindowReturnsAfterFailure(t *testing.T) {
	configured(t)
	for _, mode := range []string{"crash", "disconnect"} {
		t.Run(mode, func(t *testing.T) {
			var peers windowPeers
			app := fakeController()
			app.play = func(ctx context.Context, _ access.Session, _ string, started func()) error {
				return peers.play(t, ctx, started, mode)
			}
			peers.run(t, app, signIn+" download playing exit", "error:quit")
		})
	}
}

func TestFailureBeforeStart(t *testing.T) {
	configured(t)
	app := fakeController()
	app.play = func(context.Context, access.Session, string, func()) error { return access.ErrConnected }
	new(windowPeers).run(t, app, signIn+" download playing error:quit")

	var peers windowPeers
	app.play = func(context.Context, access.Session, string, func()) error {
		<-peers.current.ctx.Done()
		return access.ErrUnauthorized
	}
	peers.run(t, app, signIn+" download playing:quit", "login:login auth download ready:quit")
}

func TestRetryFromRestoredWindow(t *testing.T) {
	configured(t)
	var peers windowPeers
	app := fakeController()
	checks := 0
	app.install = func(context.Context, update.Options) (string, error) {
		checks++
		if checks == 2 {
			<-peers.current.ctx.Done()
			return "", update.ErrIntegrity
		}
		return "checked", nil
	}
	app.play = func(ctx context.Context, _ access.Session, _ string, started func()) error {
		if checks != 3 {
			t.Error("retry skipped verification")
		}
		return peers.play(t, ctx, started, "normal")
	}
	peers.run(t, app, signIn+" download:quit", "error:retry download playing exit", "ready:quit")
}
