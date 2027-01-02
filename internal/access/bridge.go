package access

import (
	"context"
	"errors"
	"net"
	"net/http"
	"net/netip"
	"sync"
	"time"

	"github.com/coder/websocket"

	"github.com/frankhildebrandt/roleplaycity/internal/fault"
)

var loopback = netip.MustParseAddr("127.0.0.1")

// ENet fragments larger messages before they enter the UDP socket.
const datagramSize = 4096

// Both ends give up on a silent connection, a little later before its first datagram.
var (
	firstSilence = 45 * time.Second
	silence      = 20 * time.Second
)

// Play runs the local game while the session is alive. The caller must stop the
// game when the callback context is canceled. ErrInterrupted reports a connection lost during the game.
func (s Session) Play(ctx context.Context, baseURL string, run func(context.Context, int) error) error {
	return s.play(ctx, baseURL, run, httpClient())
}

func (s Session) play(parent context.Context, baseURL string, run func(context.Context, int) error, client *http.Client) error {
	if !s.valid() || !validOrigin(baseURL) {
		return ErrUnauthorized
	}
	udp, err := net.ListenUDP("udp4", &net.UDPAddr{IP: loopback.AsSlice()})
	if err != nil {
		return err
	}
	defer udp.Close()
	header := http.Header{"Authorization": {"Bearer " + s.Token}}
	ws, resp, err := websocket.Dial(parent, baseURL+playPath, &websocket.DialOptions{HTTPClient: client, HTTPHeader: header})
	if err != nil {
		if parent.Err() != nil {
			return parent.Err()
		}
		if resp != nil {
			return errors.Join(statusError(resp.StatusCode), fault.Status(resp.StatusCode))
		}
		return err
	}
	defer ws.CloseNow()
	ctx, cancel := context.WithCancel(parent)
	defer cancel()
	done := make(chan struct{})
	go func() {
		relay(ctx, ws, udp)
		cancel()
		close(done)
	}()
	err = run(ctx, udp.LocalAddr().(*net.UDPAddr).Port)
	interrupted := ctx.Err() != nil
	cancel()
	<-done
	if parent.Err() != nil {
		return parent.Err()
	}
	if interrupted {
		return ErrInterrupted
	}
	return err
}

// One binary message is one datagram. The launcher pins its first loopback peer;
// the gateway uses a connected UDP socket with a fixed game address. It returns a single
// byte to the client, which proves the way in both directions while the game is loading. It returns what ended the connection.
func relay(parent context.Context, ws *websocket.Conn, udp *net.UDPConn) error {
	ctx, cancel := context.WithCancelCause(parent)
	defer cancel(nil)
	defer context.AfterFunc(ctx, func() { udp.SetReadDeadline(time.Now()) })()
	ws.SetReadLimit(datagramSize)
	var peer netip.AddrPort
	var mu sync.Mutex
	gateway := udp.RemoteAddr() != nil
	var wg sync.WaitGroup
	wg.Go(func() {
		defer cancel(nil)
		buf := make([]byte, datagramSize+1)
		for {
			n, from, err := udp.ReadFromUDPAddrPort(buf)
			if err != nil {
				cancel(errBackend)
				return
			}
			if n == 0 || n > datagramSize || from.Addr() != loopback {
				continue
			}
			if !gateway {
				mu.Lock()
				if !peer.IsValid() {
					peer = from
				}
				mu.Unlock()
				if from != peer {
					continue
				}
			}
			if ws.Write(ctx, websocket.MessageBinary, buf[:n]) != nil {
				return
			}
		}
	})
	wg.Go(func() {
		defer cancel(nil)
		idle := time.AfterFunc(firstSilence, func() { cancel(errSilent) })
		defer idle.Stop()
		var budget traffic
		for {
			kind, data, err := ws.Read(ctx)
			if err != nil || kind != websocket.MessageBinary || len(data) == 0 {
				return
			}
			idle.Reset(silence)
			if gateway {
				if !budget.allow(len(data)) {
					cancel(errFlood)
					return
				}
				if len(data) == 1 {
					err = ws.Write(ctx, websocket.MessageBinary, data)
				} else {
					if _, err = udp.Write(data); err != nil {
						cancel(errBackend)
					}
				}
			} else {
				mu.Lock()
				target := peer
				mu.Unlock()
				if !target.IsValid() {
					return
				}
				_, err = udp.WriteToUDPAddrPort(data, target)
			}
			if err != nil {
				return
			}
		}
	})
	wg.Wait()
	return context.Cause(ctx)
}

type traffic struct {
	reset          time.Time
	packets, bytes int
}

// Allow bursts of movement, voice and ENet acknowledgements within a bounded window.
func (t *traffic) allow(size int) bool {
	now := time.Now()
	if !now.Before(t.reset) {
		*t = traffic{reset: now.Add(time.Second)}
	}
	t.packets++
	t.bytes += size
	return t.packets <= 300 && t.bytes <= 256*1024
}
