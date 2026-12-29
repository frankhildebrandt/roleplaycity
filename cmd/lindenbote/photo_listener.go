package main

import (
	"encoding/binary"
	"errors"
	"io"
	"net"
	"os"
	"strconv"
	"time"
)

// Only the game service may open the systemd socket. A single worker bounds
// decoding memory, and an approval lives for this connection only.
func (b *bot) listenPictures() (func() error, error) {
	if os.Getenv("LISTEN_FDS") == "" {
		return func() error { return nil }, nil
	}
	if os.Getenv("LISTEN_PID") != strconv.Itoa(os.Getpid()) || os.Getenv("LISTEN_FDS") != "1" || os.Getenv("LISTEN_FDNAMES") != "pictures" {
		return nil, errors.New("unerwarteter Bilderanschluss")
	}
	socket := os.NewFile(3, "pictures")
	if socket == nil {
		return nil, errors.New("Bilderanschluss fehlt")
	}
	defer socket.Close()
	listener, err := net.FileListener(socket)
	if err != nil {
		return nil, err
	}
	if listener.Addr().Network() != "unix" {
		listener.Close()
		return nil, errors.New("Bilderanschluss ist kein lokaler Socket")
	}
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			servePicture(conn, b.sendPhoto)
		}
	}()
	return listener.Close, nil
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
