//go:build unix

package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"time"
)

const (
	noticePeriod = 5 * time.Minute
	noticeCheck  = time.Second
	// The game server renews its count every second.
	countAge = 10 * time.Second
)

// playing returns how many people are in the game. Without a fresh count from a server that can show the notice it
// reports false.
func (p *publisher) playing() (int, bool) {
	data, err := os.ReadFile(p.players)
	if err != nil {
		return 0, false
	}
	var count int
	var written int64
	if _, err := fmt.Sscanf(string(data), "%d %d\n", &count, &written); err != nil {
		return 0, false
	}
	age := time.Since(time.Unix(written, 0))
	return count, age > -countAge && age < countAge
}

// warn announces the restart to the players and waits. It returns early once everybody has left or the game server stops
// answering, and with an error if the upload was canceled.
func (p *publisher) warn(ctx context.Context) error {
	count, known := p.playing()
	if !known || count <= 0 {
		log.Printf("Restarting without notice (players %d, count known %t)", count, known)
		return ctx.Err()
	}
	end := time.Now().Add(noticePeriod)
	if err := p.announce(end); err != nil {
		log.Printf("Restarting without notice: %v", err)
		return ctx.Err()
	}
	log.Printf("Announced the restart to %d players", count)
	ticker := time.NewTicker(noticeCheck)
	defer ticker.Stop()
	for known && count > 0 && time.Now().Before(end) {
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-ticker.C:
			count, known = p.playing()
		}
	}
	return ctx.Err()
}

func (p *publisher) notice() string {
	return filepath.Join(p.root, "restart")
}

// announce gives the game server the time of the restart. Only this service may write to the directory.
func (p *publisher) announce(at time.Time) error {
	tmp := p.notice() + ".tmp"
	if err := os.WriteFile(tmp, fmt.Appendln(nil, at.Unix()), 0640); err != nil {
		return err
	}
	return os.Rename(tmp, p.notice())
}

// withdraw takes the notice off the screens. Without one it does nothing.
func (p *publisher) withdraw() {
	if err := os.Remove(p.notice()); err != nil && !os.IsNotExist(err) {
		log.Printf("Could not withdraw the restart notice: %v", err)
	}
}
