package main

import (
	"encoding/binary"
	"errors"
	"io"
	"net"
	"os"
	"strconv"
	"strings"
	"time"
)

// systemd hands over the pictures socket of the game service and the roles and journal sockets of the gateway.
// Each has a single worker. It bounds decoding memory, and an approval lives for one connection only.
func (b *bot) listen(l *logbook) (func(), error) {
	workers := map[string]func(net.Conn){
		"pictures": func(conn net.Conn) { servePicture(conn, b.sendPhoto) },
		"roles":    func(conn net.Conn) { serveWhitelist(conn, b.grantWhitelist) },
		"journal":  l.serve,
	}
	var open []net.Listener
	closeAll := func() {
		for _, listener := range open {
			listener.Close()
		}
	}
	if os.Getenv("LISTEN_FDS") == "" {
		return closeAll, nil
	}
	names := strings.Split(os.Getenv("LISTEN_FDNAMES"), ":")
	if os.Getenv("LISTEN_PID") != strconv.Itoa(os.Getpid()) || os.Getenv("LISTEN_FDS") != strconv.Itoa(len(names)) {
		return nil, errors.New("unerwartete Anschlüsse")
	}
	for i, name := range names {
		worker := workers[name]
		delete(workers, name)
		if worker == nil {
			closeAll()
			return nil, errors.New("unerwarteter Anschluss")
		}
		socket := os.NewFile(uintptr(3+i), name)
		if socket == nil {
			closeAll()
			return nil, errors.New("Anschluss fehlt")
		}
		listener, err := net.FileListener(socket)
		socket.Close()
		if err != nil {
			closeAll()
			return nil, err
		}
		open = append(open, listener)
		if listener.Addr().Network() != "unix" {
			closeAll()
			return nil, errors.New("Anschluss ist kein lokaler Socket")
		}
		go func() {
			for {
				conn, err := listener.Accept()
				if err != nil {
					return
				}
				worker(conn)
			}
		}()
	}
	return closeAll, nil
}

// One length-prefixed JPEG in, one fixed status out. A zero length is a
// read-only readiness probe and can never submit a picture.
func servePicture(conn net.Conn, post func([]byte) string) {
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(4 * time.Second))
	var size uint32
	if err := binary.Read(conn, binary.BigEndian, &size); err != nil || size > maxPhoto {
		return
	}
	if size == 0 {
		io.WriteString(conn, "ready")
		return
	}
	data := make([]byte, size)
	if _, err := io.ReadFull(conn, data); err != nil {
		return
	}
	conn.SetWriteDeadline(time.Now().Add(20 * time.Second))
	io.WriteString(conn, post(data))
}
