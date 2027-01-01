package access

import (
	"context"
	"errors"
	"fmt"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"testing"
	"time"
)

// Shorten both limits for one test. The gateway reads them until the account is free again.
func (x *island) impatient(first, next time.Duration) {
	oldFirst, oldNext := firstSilence, silence
	firstSilence, silence = first, next
	x.t.Cleanup(func() {
		x.vacated()
		firstSilence, silence = oldFirst, oldNext
	})
}

func (x *island) vacated() {
	x.t.Helper()
	for deadline := time.Now().Add(5 * time.Second); time.Now().Before(deadline); time.Sleep(time.Millisecond) {
		busy := false
		x.gate.active.Range(func(any, any) bool { busy = true; return false })
		if !busy {
			return
		}
	}
	x.t.Fatal("gateway kept a dead connection")
}

func TestLoadingKeepsTunnelOpen(t *testing.T) {
	x := newIsland(t, time.Minute)
	member := x.player(42)
	x.impatient(400*time.Millisecond, 400*time.Millisecond)
	var stopped time.Time
	err := member.play(t.Context(), x.edge.URL, func(live context.Context, port int) error {
		game, err := net.DialUDP("udp4", nil, &net.UDPAddr{IP: loopback.AsSlice(), Port: port})
		if err != nil {
			t.Fatal(err)
		}
		defer game.Close()
		game.SetDeadline(time.Now().Add(5 * time.Second))
		x.game.SetDeadline(time.Now().Add(5 * time.Second))
		buf := make([]byte, datagramSize)
		for range 20 {
			if _, err = game.Write([]byte{0}); err != nil {
				t.Fatal(err)
			}
			if n, err := game.Read(buf); err != nil || n != 1 {
				t.Fatalf("no answer while loading: %d %v", n, err)
			}
			time.Sleep(100 * time.Millisecond)
		}
		if live.Err() != nil {
			t.Fatal("tunnel closed while loading")
		}
		if _, err = game.Write([]byte("join")); err != nil {
			t.Fatal(err)
		}
		if n, err := x.game.Read(buf); err != nil || string(buf[:n]) != "join" {
			t.Fatalf("first game datagram: %q %v", buf[:n], err)
		}
		stopped = time.Now()
		<-live.Done()
		return live.Err()
	}, x.api)
	if !errors.Is(err, ErrInterrupted) || time.Since(stopped) > 3*time.Second {
		t.Fatalf("silent connection: %v after %v", err, time.Since(stopped))
	}
}

// This optional test needs the same binary as TestNative. The client loads for longer than both ends wait.
func TestNativeLoading(t *testing.T) {
	binary := os.Getenv("RPC_TEST_SERVER")
	if binary == "" {
		t.Skip("set RPC_TEST_SERVER for a native client")
	}
	root, err := filepath.Abs("../..")
	if err != nil {
		t.Fatal(err)
	}
	x := newIsland(t, time.Minute)
	member := x.player(42)
	x.impatient(7*time.Second, 7*time.Second)
	ctx, cancel := context.WithTimeout(t.Context(), 2*time.Minute)
	defer cancel()
	client := x.native(ctx, binary, root)
	if err = os.CopyFS(filepath.Dir(client), os.DirFS("testdata/loading")); err != nil {
		t.Fatal(err)
	}
	err = member.play(ctx, x.edge.URL, func(live context.Context, port int) error {
		out, err := exec.CommandContext(live, client, root, strconv.Itoa(port), member.Name, "16").CombinedOutput()
		if err != nil {
			return fmt.Errorf("loading client: %w %s", err, out)
		}
		return nil
	}, x.api)
	if err != nil {
		t.Fatal(err)
	}
}
