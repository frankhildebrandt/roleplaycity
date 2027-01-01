package access

import (
	"bytes"
	"context"
	"errors"
	"net"
	"os"
	"path/filepath"
	"strconv"
	"testing"
	"time"
)

func (x *island) checkCleanup() {
	x.t.Helper()
	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		files, err := os.ReadDir(x.gate.admissions)
		if err != nil {
			x.t.Fatal(err)
		}
		if len(files) == 0 {
			return
		}
		time.Sleep(time.Millisecond)
	}
	x.t.Fatal("stale admissions")
}

func TestTunnelAndMembershipRemoval(t *testing.T) {
	x := newIsland(t, 100*time.Millisecond)
	member := x.player(42)
	ctx, cancel := context.WithTimeout(t.Context(), 6*time.Second)
	defer cancel()
	err := member.play(ctx, x.edge.URL, func(live context.Context, port int) error {
		if x.checks.Load() < 2 {
			t.Fatal("missing fresh membership check")
		}
		denied := member.play(live, x.edge.URL, func(context.Context, int) error {
			t.Fatal("duplicate connection")
			return nil
		}, x.api)
		if !errors.Is(denied, ErrConnected) {
			t.Fatalf("concurrent session: %v", denied)
		}

		local := &net.UDPAddr{IP: loopback.AsSlice(), Port: port}
		game, err := net.DialUDP("udp4", nil, local)
		if err != nil {
			t.Fatal(err)
		}
		defer game.Close()
		game.SetDeadline(time.Now().Add(3 * time.Second))
		x.game.SetDeadline(time.Now().Add(3 * time.Second))
		payload := bytes.Repeat([]byte{0, 255, 1, 3}, 1024)
		buf := make([]byte, datagramSize+1)
		if _, err = game.Write(payload); err != nil {
			t.Fatal(err)
		}
		n, sender, err := x.game.ReadFromUDP(buf)
		if err != nil || !bytes.Equal(buf[:n], payload) {
			t.Fatalf("upstream datagram: %v", err)
		}
		record, err := os.ReadFile(filepath.Join(x.gate.admissions, strconv.Itoa(sender.Port)))
		if err != nil || string(record) != member.Name {
			t.Fatalf("missing admission at first packet: %v", err)
		}
		if _, err = x.game.WriteToUDP(payload, sender); err != nil {
			t.Fatal(err)
		}
		n, err = game.Read(buf)
		if err != nil || !bytes.Equal(buf[:n], payload) {
			t.Fatalf("downstream datagram: %v", err)
		}

		other, err := net.DialUDP("udp4", nil, local)
		if err != nil {
			t.Fatal(err)
		}
		defer other.Close()
		if _, err = other.Write([]byte("other")); err != nil {
			t.Fatal(err)
		}
		if _, err = game.Write([]byte("original")); err != nil {
			t.Fatal(err)
		}
		n, _, err = x.game.ReadFromUDP(buf)
		if err != nil || string(buf[:n]) != "original" {
			t.Fatalf("launcher peer changed: %v", err)
		}
		x.member.Store(404)
		<-live.Done()
		return live.Err()
	}, x.api)
	if !errors.Is(err, ErrInterrupted) {
		t.Fatalf("membership removal: %v", err)
	}
	x.checkCleanup()
	err = member.play(ctx, x.edge.URL, func(context.Context, int) error { t.Fatal("revoked session"); return nil }, x.api)
	if !errors.Is(err, ErrMembership) {
		t.Fatalf("revoked session: %v", err)
	}
}

func TestTunnelCancellation(t *testing.T) {
	x := newIsland(t, time.Minute)
	p := x.player(42)
	ctx, cancel := context.WithTimeout(t.Context(), 5*time.Second)
	defer cancel()
	done := errors.New("game exited")
	err := p.play(ctx, x.edge.URL, func(context.Context, int) error { return done }, x.api)
	if !errors.Is(err, done) {
		t.Fatalf("game exit: %v", err)
	}
	x.checkCleanup()
	err = p.play(ctx, x.edge.URL, func(live context.Context, _ int) error { cancel(); <-live.Done(); return live.Err() }, x.api)
	if !errors.Is(err, context.Canceled) {
		t.Fatalf("launcher cancellation: %v", err)
	}
	x.checkCleanup()
}

func TestTrafficBudget(t *testing.T) {
	var b traffic
	for range 300 {
		if !b.allow(500) {
			t.Fatal("normal frame rejected")
		}
	}
	if b.allow(500) {
		t.Fatal("unbounded frame rate")
	}
	b.reset = time.Now().Add(-time.Second)
	for range 64 {
		if !b.allow(4096) {
			t.Fatal("normal burst rejected")
		}
	}
	if b.allow(1) {
		t.Fatal("unbounded bytes")
	}
}
