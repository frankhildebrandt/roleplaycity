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

// Fixed answers. OK means that the bot keeps the event, Sent that Discord has confirmed the ticket.
const (
	OK      = "ok"
	Sent    = "sent"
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

// Deliver hands an event to the service behind a local socket and waits for its answer. Without one the outcome of a
// ticket is uncertain.
func Deliver(ctx context.Context, socket string, event *Event, picture []byte) string {
	line, err := json.Marshal(event)
	if err != nil || len(line) > maxEvent {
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
	frame := binary.BigEndian.AppendUint32(nil, uint32(len(line)+1+len(picture)))
	frame = append(append(append(frame, line...), '\n'), picture...)
	if _, err = conn.Write(frame); err != nil {
		return Offline
	}
	answer, err := io.ReadAll(io.LimitReader(conn, 16))
	if err != nil || !slices.Contains([]string{OK, Sent, Invalid, Offline}, string(answer)) {
		return Unknown
	}
	return string(answer)
}
