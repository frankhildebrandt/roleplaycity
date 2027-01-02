package access

import (
	"context"
	"errors"
	"io"
	"net"
	"sync"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

// Why the gateway closed a connection. Anything else is a launcher or a line that went away without a word.
var (
	errSilent  = errors.New("no datagram for too long")
	errFlood   = errors.New("too much traffic")
	errBackend = errors.New("game server closed its socket")
)

// The game only sees that an admission is gone. This is the reason it gets for the log.
func farewell(cause error, expired bool) string {
	switch {
	case expired || errors.Is(cause, context.DeadlineExceeded):
		return "expired"
	case errors.Is(cause, errSilent):
		return "silent"
	case errors.Is(cause, errFlood):
		return "flood"
	case errors.Is(cause, errBackend):
		return "restart"
	case errors.Is(cause, ErrMembership):
		return "membership"
	case errors.Is(cause, ErrUnauthorized):
		return "revoked"
	case errors.Is(cause, errUnavailable):
		return "unverified"
	default:
		return "lost"
	}
}

// Everything the gateway adds to the reports of the game: accounts, the version and why a connection ended.
type chronicle struct {
	version string
	deliver func(context.Context, *journal.Event, []byte) string
	grace   time.Duration
	mu      sync.Mutex
	members map[string]string
	ends    map[string]string
	open    map[string]journal.Event
	letters []letter
	// Only one delivery of the letters runs at a time.
	carrying sync.Mutex
	retry    time.Duration
}

func newChronicle(socket, version string) *chronicle {
	return &chronicle{
		version: version, grace: 5 * time.Second, retry: 20 * time.Second,
		deliver: func(ctx context.Context, event *journal.Event, picture []byte) string {
			return journal.Deliver(ctx, socket, event, picture)
		},
		members: map[string]string{}, ends: map[string]string{}, open: map[string]journal.Event{},
	}
}

func (c *chronicle) connected(user *account) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.members[user.name] = user.id
	delete(c.ends, user.name)
}

// Report the logout in place of a game server that cannot do it any more. Reports about somebody may arrive a little
// later than they left, so the account stays known for a while.
func (c *chronicle) disconnected(user *account, reason string) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.ends[user.name] = reason
	stay := c.open[user.name].Session
	time.AfterFunc(c.grace, func() {
		c.mu.Lock()
		left, waiting := c.open[user.name]
		c.mu.Unlock()
		if waiting && left.Session == stay {
			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			defer cancel()
			c.leave(ctx, user.name, left, reason)
		}
	})
	time.AfterFunc(c.grace+10*time.Minute, func() {
		c.mu.Lock()
		defer c.mu.Unlock()
		if _, gone := c.ends[user.name]; gone {
			delete(c.ends, user.name)
			delete(c.members, user.name)
		}
	})
}

func (c *chronicle) leave(ctx context.Context, name string, login journal.Event, reason string) {
	now := time.Now().Unix()
	event := journal.Event{Kind: journal.Logout, At: now, Session: login.Session, Person: login.Person,
		Seconds: int(max(0, now-login.At)), Reason: reason}
	if c.deliver(ctx, &event, nil) == journal.OK {
		c.close(name, login.Session)
	}
}

func (c *chronicle) close(name, session string) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.open[name].Session == session {
		delete(c.open, name)
	}
}

// Replace every pseudonym by the Discord account. Somebody unknown stays without one.
func (c *chronicle) complete(event *journal.Event) (name string) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if event.Person != nil {
		name = event.Person.Account
	}
	for _, person := range event.People() {
		person.Discord, person.Account = c.members[person.Account], ""
	}
	switch event.Kind {
	case journal.Login:
		event.Version = c.version
	case journal.Logout:
		if event.Reason == "gone" {
			if event.Reason = c.ends[name]; event.Reason == "" {
				event.Reason = "lost"
			}
		}
	}
	return name
}

// One report of the game in, one status out.
func (c *chronicle) serve(conn net.Conn) {
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(25 * time.Second))
	event, picture, err := journal.Read(conn)
	if err != nil {
		io.WriteString(conn, journal.Invalid)
		return
	}
	name := c.complete(event)
	if event.Kind == journal.Login && event.Person != nil {
		c.mu.Lock()
		c.open[name] = *event
		c.mu.Unlock()
	}
	ctx, cancel := context.WithTimeout(context.Background(), 22*time.Second)
	defer cancel()
	status := c.deliver(ctx, event, picture)
	if event.Kind == journal.Logout && status == journal.OK {
		c.close(name, event.Session)
	}
	if event.Kind == journal.Ticket && (status == journal.Offline || status == journal.Unknown) && c.hold(event, picture) {
		status = journal.Kept
	}
	io.WriteString(conn, status)
}

// A ticket the bot has not taken yet.
type letter struct {
	event   *journal.Event
	picture []byte
}

// Keep a ticket while the bot is away and try again until it takes it. The bot itself waits for Discord.
func (c *chronicle) hold(event *journal.Event, picture []byte) bool {
	c.mu.Lock()
	defer c.mu.Unlock()
	if len(c.letters) >= 50 {
		return false
	}
	c.letters = append(c.letters, letter{event, picture})
	if len(c.letters) == 1 {
		time.AfterFunc(c.retry, c.remind)
	}
	return true
}

func (c *chronicle) remind() {
	ctx, cancel := context.WithTimeout(context.Background(), 22*time.Second)
	defer cancel()
	if c.handover(ctx) > 0 {
		time.AfterFunc(c.retry, c.remind)
	}
}

// Hand over what waits, the oldest first, and return how many tickets are left.
func (c *chronicle) handover(ctx context.Context) int {
	c.carrying.Lock()
	defer c.carrying.Unlock()
	for {
		c.mu.Lock()
		left := len(c.letters)
		if left == 0 {
			c.mu.Unlock()
			return 0
		}
		first := c.letters[0]
		c.mu.Unlock()
		if status := c.deliver(ctx, first.event, first.picture); status == journal.Offline || status == journal.Unknown {
			return left
		}
		c.mu.Lock()
		c.letters = c.letters[1:]
		c.mu.Unlock()
	}
}

// ListenJournal accepts reports from the local game service. A ticket may take a while and must not hold up the logs.
func (s *Server) ListenJournal(path string) (net.Listener, error) {
	slots := make(chan struct{}, 8)
	return listenLocal(path, func(conn net.Conn) {
		slots <- struct{}{}
		go func() {
			defer func() { <-slots }()
			s.journal.serve(conn)
		}()
	})
}

// Farewell hands over the last tickets and reports everybody who is still in the game when the gateway ends, because that
// closes their connections.
func (s *Server) Farewell(ctx context.Context) {
	s.journal.handover(ctx)
	s.journal.mu.Lock()
	left := make(map[string]journal.Event, len(s.journal.open))
	for name, login := range s.journal.open {
		left[name] = login
	}
	s.journal.mu.Unlock()
	for name, login := range left {
		if ctx.Err() != nil {
			return
		}
		s.journal.leave(ctx, name, login, "restart")
	}
}
