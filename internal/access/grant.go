package access

import (
	"context"
	"encoding/binary"
	"errors"
	"io"
	"net"
	"os"
	"slices"
	"strings"
	"time"
)

// Fixed answers to the game. Assigning a role twice changes nothing, so a failed attempt may be repeated.
const (
	roleGranted = "granted"
	roleRefused = "refused"
	roleDenied  = "denied"
	roleOffline = "offline"
)

// ListenGrants accepts whitelist requests from the local game service.
func (s *Server) ListenGrants(path string) (net.Listener, error) {
	return listenLocal(path, s.serveGrant)
}

// The sockets for the game live in the admissions directory, which only the shared service group can enter.
func listenLocal(path string, serve func(net.Conn)) (net.Listener, error) {
	if err := os.Remove(path); err != nil && !errors.Is(err, os.ErrNotExist) {
		return nil, err
	}
	listener, err := net.Listen("unix", path)
	if err != nil {
		return nil, err
	}
	if err = os.Chmod(path, 0660); err != nil {
		listener.Close()
		return nil, err
	}
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			serve(conn)
		}
	}()
	return listener, nil
}

// The game only names two connected players. It neither knows a Discord ID nor chooses the role.
func (s *Server) serveGrant(conn net.Conn) {
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(13 * time.Second))
	request, err := readFrame(conn, 64)
	if err != nil {
		return
	}
	officer, guest, ok := strings.Cut(request, " ")
	if !ok {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), 12*time.Second)
	defer cancel()
	io.WriteString(conn, s.grant(ctx, officer, guest))
}

func (s *Server) live(name string) *account {
	user, _ := s.active.Load(name)
	found, _ := user.(*account)
	return found
}

// Ask Discord for the officer's current roles instead of trusting the game or an older check.
func (s *Server) grant(ctx context.Context, officer, guest string) string {
	from, to := s.live(officer), s.live(guest)
	if from == nil || to == nil || from == to {
		return roleRefused
	}
	if err := s.verify(ctx, from, true); err != nil {
		if err == errUnavailable {
			return roleOffline
		}
		return roleRefused
	}
	if !from.staff() {
		return roleRefused
	}
	status := s.assign(ctx, to.id, from.id)
	if status == roleGranted {
		select {
		case to.wake <- struct{}{}:
		default:
		}
	}
	return status
}

// Every team role counts. The whitelist itself does not.
func (a *account) staff() bool {
	a.mu.Lock()
	defer a.mu.Unlock()
	return a.revoked == nil && slices.ContainsFunc(a.teamRoles, func(role string) bool { return role != "whitelist" })
}

// Only the bot holds a key that can change members. It adds one configured role and nothing else.
func assignOver(socket string) func(context.Context, string, string) string {
	return func(ctx context.Context, member, officer string) string {
		var dialer net.Dialer
		conn, err := dialer.DialContext(ctx, "unix", socket)
		if err != nil {
			return roleOffline
		}
		defer conn.Close()
		if deadline, ok := ctx.Deadline(); ok {
			conn.SetDeadline(deadline)
		}
		request := member + " " + officer
		frame := binary.BigEndian.AppendUint32(nil, uint32(len(request)))
		if _, err = conn.Write(append(frame, request...)); err != nil {
			return roleOffline
		}
		answer, err := io.ReadAll(io.LimitReader(conn, 16))
		if err != nil || !slices.Contains([]string{roleGranted, roleRefused, roleDenied}, string(answer)) {
			return roleOffline
		}
		return string(answer)
	}
}

func readFrame(conn net.Conn, limit uint32) (string, error) {
	var size uint32
	if err := binary.Read(conn, binary.BigEndian, &size); err != nil {
		return "", err
	}
	if size == 0 || size > limit {
		return "", errors.New("invalid frame")
	}
	data := make([]byte, size)
	_, err := io.ReadFull(conn, data)
	return string(data), err
}
