package access

import (
	"context"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/coder/websocket"
)

func (s *Server) play(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	user := s.authenticated(r)
	if user == nil {
		deny(w, ErrUnauthorized)
		return
	}
	if r.Method != "GET" || r.URL.RawQuery != "" || r.Header.Get("Origin") != "" || !strings.EqualFold(r.Header.Get("Upgrade"), "websocket") {
		http.Error(w, "Launcher erforderlich.", http.StatusBadRequest)
		return
	}
	if _, busy := s.active.LoadOrStore(user.name, user); busy {
		deny(w, ErrConnected)
		return
	}
	defer s.active.Delete(user.name)
	if err := s.verify(r.Context(), user, true); err != nil {
		deny(w, err)
		return
	}
	udp, err := net.DialUDP("udp4", nil, s.backend)
	if err != nil {
		deny(w, errUnavailable)
		return
	}
	defer udp.Close()
	file := filepath.Join(s.admissions, strconv.Itoa(udp.LocalAddr().(*net.UDPAddr).Port))
	record := user.admission()
	if admit(file, record) != nil {
		deny(w, errUnavailable)
		return
	}
	defer os.Remove(file)
	ws, err := websocket.Accept(w, r, nil)
	if err != nil {
		return
	}
	defer ws.CloseNow()
	limited, release := context.WithDeadline(context.Background(), user.expires)
	defer release()
	ctx, cancel := context.WithCancelCause(limited)
	defer cancel(nil)
	s.journal.connected(user)
	done := make(chan struct{})
	go func() {
		defer close(done)
		tick := time.NewTicker(s.poll)
		defer tick.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-user.wake:
			case <-tick.C:
			}
			if s.discord.throttled() && user.fresh(s.recheck) {
				continue
			}
			if err := s.verify(ctx, user, true); err != nil {
				if err == errUnavailable && user.fresh(s.recheck) {
					continue
				}
				cancel(err)
				return
			}
			if current := user.admission(); current != record {
				if admit(file, current) != nil {
					cancel(errUnavailable)
					return
				}
				record = current
			}
		}
	}()
	cause := relay(ctx, ws, udp)
	cancel(cause)
	<-done
	s.journal.disconnected(user, farewell(cause, !time.Now().Before(user.expires)))
}

// A short Discord outage keeps the last confirmed roles. An outage beyond the limit ends the session.
func (a *account) fresh(limit time.Duration) bool {
	a.mu.Lock()
	defer a.mu.Unlock()
	return time.Since(a.checked) < limit
}

// Only the game service sees these flags. The reset grant keeps its original position.
func (a *account) admission() string {
	a.mu.Lock()
	defer a.mu.Unlock()
	if a.revoked != nil {
		return a.name
	}
	record := a.name
	if a.canReset {
		record += "\nreset"
	}
	if len(a.teamRoles) != 0 {
		record += "\n" + strings.Join(a.teamRoles, "\n")
	}
	return record
}

// Publish a single port-to-profile mapping before forwarding the first packet.
func admit(path, record string) error {
	file, err := os.CreateTemp(filepath.Dir(path), ".join-*")
	if err != nil {
		return err
	}
	defer os.Remove(file.Name())
	if _, err = file.WriteString(record); err == nil {
		err = file.Chmod(0640)
	}
	if closed := file.Close(); err == nil {
		err = closed
	}
	if err != nil {
		return err
	}
	return os.Rename(file.Name(), path)
}
