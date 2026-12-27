package main

import (
	"bufio"
	"context"
	"fmt"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"testing"
	"time"
)

// The script lists expected phases and optional replies, e.g. "ready:play,quit".
func TestWindowPeer(t *testing.T) {
	script := os.Getenv("RPC_TEST_WINDOW")
	if script == "" {
		return
	}
	output := os.Stdout
	os.Stdout = os.Stderr
	input := bufio.NewScanner(os.Stdin)
	for _, step := range strings.Fields(script) {
		want, reply, _ := strings.Cut(step, ":")
		if !input.Scan() {
			t.Fatalf("window closed before %s", want)
		}
		fields := strings.Split(input.Text(), "\t")
		if len(fields) != 3 || fields[0] != want || strings.Contains(input.Text(), "test-private") {
			t.Fatalf("invalid or unexpected status, wanted %s", want)
		}
		pct, err := strconv.Atoi(fields[1])
		if err != nil || pct < 0 || pct > 100 || (fields[2] == "") != (want == "exit") {
			t.Fatal("bad progress or message")
		}
		if reply != "" {
			fmt.Fprintln(output, strings.ReplaceAll(reply, ",", "\n"))
		}
	}
}

type windowPeers struct {
	current *panel
	cmd     *exec.Cmd
	stop    context.CancelFunc
}

func (w *windowPeers) checkStopped(t *testing.T) {
	t.Helper()
	if w.cmd.ProcessState == nil || !w.cmd.ProcessState.Success() {
		t.Fatalf("window did not exit cleanly: %v", w.cmd.ProcessState)
	}
}

// Run the real UI protocol with one isolated child per expected window.
func (w *windowPeers) run(t *testing.T, app controller, scripts ...string) {
	t.Helper()
	ctx, cancel := context.WithTimeout(t.Context(), 10*time.Second)
	defer cancel()
	w.stop = cancel
	open := func() (*panel, error) {
		if w.cmd != nil {
			w.checkStopped(t)
		}
		if len(scripts) == 0 {
			t.Fatal("unexpected extra window")
		}
		w.cmd = exec.CommandContext(ctx, os.Args[0], "-test.run=^TestWindowPeer$")
		w.cmd.Env = append(os.Environ(), "RPC_TEST_WINDOW="+scripts[0], "GORACE=atexit_sleep_ms=0")
		scripts = scripts[1:]
		p, err := openPanel(ctx, w.cmd)
		w.current = p
		return p, err
	}
	if err := app.run(ctx, open); err != nil || ctx.Err() == context.DeadlineExceeded || len(scripts) != 0 {
		t.Fatalf("launcher: %v, context: %v, missing windows: %d", err, ctx.Err(), len(scripts))
	}
	w.checkStopped(t)
}
