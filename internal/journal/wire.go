package journal

import (
	"bytes"
	"context"
	"encoding/binary"
	"encoding/json"
	"errors"
	"io"
	"net"
	"slices"
)

// Fixed answers. OK means that the bot keeps the event, Sent that Discord has confirmed the
// ticket, and Kept that it waits for Discord in a safe place.
const (
	OK      = "ok"
	Sent    = "sent"
	Kept    = "kept"
	Invalid = "invalid"
	Offline = "offline"
	Unknown = "unknown"
)

// MaxPicture is the largest JPEG that may follow an event.
const MaxPicture = 1536 * 1024
const maxEvent = 64 * 1024

// Read takes one length-prefixed message: a line of JSON and the picture behind it, if there is one.
func Read(r io.Reader) (*Event, []byte, error) {
	var size uint32
	if err := binary.Read(r, binary.BigEndian, &size); err != nil {
		return nil, nil, err
	}
	if size == 0 || size > maxEvent+MaxPicture {
		return nil, nil, errors.New("invalid frame")
	}
	data := make([]byte, size)
	if _, err := io.ReadFull(r, data); err != nil {
		return nil, nil, err
	}
	line, picture, _ := bytes.Cut(data, []byte{'\n'})
	event := new(Event)
	if len(line) > maxEvent || len(picture) > MaxPicture {
		return nil, nil, errors.New("invalid frame")
	}
	if err := json.Unmarshal(line, event); err != nil {
		return nil, nil, err
	}
	return event, picture, nil
}

// Encode is the counterpart of Read.
func Encode(event *Event, picture []byte) ([]byte, error) {
	line, err := json.Marshal(event)
	if err != nil {
		return nil, err
	}
	if len(line) > maxEvent || len(picture) > MaxPicture {
		return nil, errors.New("event too large")
	}
	frame := binary.BigEndian.AppendUint32(nil, uint32(len(line)+1+len(picture)))
	return append(append(append(frame, line...), '\n'), picture...), nil
}

// Deliver hands an event to the service behind a local socket and waits for its answer. Without one the outcome of a
// ticket is uncertain.
func Deliver(ctx context.Context, socket string, event *Event, picture []byte) string {
	frame, err := Encode(event, picture)
	if err != nil {
		return Invalid
	}
	var dialer net.Dialer
	conn, err := dialer.DialContext(ctx, "unix", socket)
	if err != nil {
		return Offline
	}
	defer conn.Close()
	if deadline, ok := ctx.Deadline(); ok {
		conn.SetDeadline(deadline)
	}
	if _, err = conn.Write(frame); err != nil {
		return Offline
	}
	answer, err := io.ReadAll(io.LimitReader(conn, 16))
	if err != nil || !slices.Contains([]string{OK, Sent, Kept, Invalid, Offline}, string(answer)) {
		return Unknown
	}
	return string(answer)
}
