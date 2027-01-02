package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

// An outbox keeps tickets on disk until Discord has taken them, also across a restart of the bot. Each one is a file,
// and their names sort by time. Without a directory from systemd nothing can be kept.
type outbox string

const outboxLimit = 200

func (o outbox) list() []string {
	if o == "" {
		return nil
	}
	files, _ := filepath.Glob(filepath.Join(string(o), "*.ticket"))
	return files
}

func (o outbox) keep(e *journal.Event, picture []byte) error {
	if o == "" {
		return errors.New("kein Verzeichnis für Tickets")
	}
	if len(o.list()) >= outboxLimit {
		return errors.New("zu viele Tickets warten")
	}
	frame, err := journal.Encode(e, picture)
	if err != nil {
		return err
	}
	path := filepath.Join(string(o), fmt.Sprintf("%020d.ticket", time.Now().UnixNano()))
	if err := os.WriteFile(path+".part", frame, 0o600); err != nil {
		return err
	}
	return os.Rename(path+".part", path)
}

// Post what waits, the oldest first, and stop at the first failure. Only an unreadable or expired ticket is given up.
func (l *logbook) deliver(ctx context.Context, days int) {
	for _, path := range l.outbox.list() {
		info, err := os.Stat(path)
		if err != nil {
			return
		}
		if time.Since(info.ModTime()) < time.Duration(days)*24*time.Hour {
			if event, picture, err := open(path); err != nil {
				log.Print("Aufbewahrtes Ticket ist unlesbar")
			} else if err := l.postTicket(ctx, event, picture); err != nil {
				log.Print("Ticket wartet weiter: ", brief(err))
				return
			}
		}
		if err := os.Remove(path); err != nil {
			log.Print("Zugestelltes Ticket nicht entfernt")
			return
		}
	}
}

func open(path string) (*journal.Event, []byte, error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, nil, err
	}
	defer file.Close()
	return journal.Read(file)
}
