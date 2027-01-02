package journal

import (
	"bytes"
	"context"
	"encoding/binary"
	"net"
	"os"
	"path/filepath"
	"testing"
	"time"
)

// A Unix socket path has to be short, so the test directory is not used.
func socket(t *testing.T) string {
	t.Helper()
	dir, err := os.MkdirTemp("", "rpj")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { os.RemoveAll(dir) })
	return filepath.Join(dir, "j.sock")
}

func TestEventAndPictureArriveUnchanged(t *testing.T) {
	path := socket(t)
	listener, err := net.Listen("unix", path)
	if err != nil {
		t.Fatal(err)
	}
	defer listener.Close()
	sent := &Event{Kind: Ticket, At: 5, Text: "Zeile\nzwei", Person: &Person{Account: "u-1", Figure: "Mika"}, Near: []Person{{Distance: 24.9}}}
	picture := []byte("\xff\xd8\n{}\n\xff\xd9")
	for _, answer := range []string{OK, Sent, Kept, Invalid, Offline, "nonsense", ""} {
		go func() {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			defer conn.Close()
			event, got, err := Read(conn)
			if err != nil || event.Text != sent.Text || event.Near[0].Distance != 24.9 || !bytes.Equal(got, picture) {
				t.Error("changed on the way", err)
			}
			conn.Write([]byte(answer))
		}()
		want := answer
		if answer == "nonsense" || answer == "" {
			want = Unknown
		}
		ctx, cancel := context.WithTimeout(t.Context(), 2*time.Second)
		if got := Deliver(ctx, path, sent, picture); got != want {
			t.Errorf("%q: %q", answer, got)
		}
		cancel()
	}
	listener.Close()
	if got := Deliver(t.Context(), path, sent, nil); got != Offline {
		t.Error("a missing service is offline", got)
	}
}

func TestBrokenFramesAreRefused(t *testing.T) {
	frame := func(size int, data string) []byte {
		return append(binary.BigEndian.AppendUint32(nil, uint32(size)), data...)
	}
	for name, data := range map[string][]byte{
		"empty": nil, "zero": frame(0, ""), "huge": frame(maxEvent+MaxPicture+1, "{}"), "short": frame(9, "{}"), "text": frame(3, "abc"),
		"long line": frame(maxEvent+1, string(bytes.Repeat([]byte{' '}, maxEvent+1))),
	} {
		if _, _, err := Read(bytes.NewReader(data)); err == nil {
			t.Error(name)
		}
	}
}
