package access

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

// The bot of a test keeps what it gets.
type readers struct {
	sync.Mutex
	events []journal.Event
	answer string
}

func (r *readers) listen(c *chronicle) {
	r.answer = journal.OK
	c.grace = 50 * time.Millisecond
	c.deliver = func(_ context.Context, event *journal.Event, _ []byte) string {
		r.Lock()
		defer r.Unlock()
		if r.answer == journal.OK {
			r.events = append(r.events, *event)
		}
		return r.answer
	}
}

func (r *readers) await(t *testing.T, count int) []journal.Event {
	t.Helper()
	for range 300 {
		r.Lock()
		events := append([]journal.Event(nil), r.events...)
		r.Unlock()
		if len(events) >= count {
			return events
		}
		time.Sleep(10 * time.Millisecond)
	}
	t.Fatal("missing reports")
	return nil
}

func report(t *testing.T, c *chronicle, event journal.Event) string {
	t.Helper()
	client, server := net.Pipe()
	defer client.Close()
	client.SetDeadline(time.Now().Add(2 * time.Second))
	go c.serve(server)
	line, _ := json.Marshal(event)
	size := len(line)
	go client.Write(append([]byte{byte(size >> 24), byte(size >> 16), byte(size >> 8), byte(size)}, line...))
	answer := make([]byte, 16)
	n, _ := client.Read(answer)
	return string(answer[:n])
}

func TestEveryReasonForLeaving(t *testing.T) {
	for want, cause := range map[string]error{
		"silent": errSilent, "flood": errFlood, "restart": errBackend, "membership": fmt.Errorf("poll: %w", ErrMembership),
		"revoked": ErrUnauthorized, "unverified": errUnavailable, "expired": context.DeadlineExceeded, "lost": errors.New("closed"),
	} {
		if got := farewell(cause, false); got != want {
			t.Errorf("%v: %s instead of %s", cause, got, want)
		}
	}
	if farewell(nil, false) != "lost" || farewell(ErrUnauthorized, true) != "expired" {
		t.Error("a login that ran out is not revoked")
	}
}

func TestAccountsReplacePseudonyms(t *testing.T) {
	c, bot := newChronicle("", "2027.01.9"), &readers{}
	bot.listen(c)
	c.connected(&account{name: "u-one", id: "42"})
	c.connected(&account{name: "u-two", id: "43"})
	forged := journal.Person{Account: "u-nobody", Discord: "99", Figure: "Fremd"}
	if got := report(t, c, journal.Event{Kind: journal.Ticket, Person: &journal.Person{Account: "u-one"}, Near: []journal.Person{{Account: "u-two"}, forged},
		Blows: []journal.Blow{{By: journal.Person{Account: "u-two"}, Of: journal.Person{Account: "u-one"}}}}); got != journal.OK {
		t.Fatal(got)
	}
	event := bot.await(t, 1)[0]
	if event.Person.Discord != "42" || event.Near[0].Discord != "43" || event.Blows[0].By.Discord != "43" || event.Blows[0].Of.Discord != "42" {
		t.Error("wrong accounts", event)
	}
	if event.Near[1].Discord != "" || event.Near[1].Figure != "Fremd" {
		t.Error("an unknown account must stay unknown")
	}
	if data, _ := json.Marshal(event); strings.Contains(string(data), "u-") {
		t.Error("a pseudonym reached the bot")
	}
	bot.Lock()
	bot.answer = journal.Offline
	bot.Unlock()
	if got := report(t, c, journal.Event{Kind: journal.Death}); got != journal.Offline {
		t.Error("the game has to learn about an outage", got)
	}
}

// A ticket never depends on whether the bot is there.
func TestTicketWaitsForTheBot(t *testing.T) {
	c, bot := newChronicle("", ""), &readers{}
	bot.listen(c)
	c.retry = 30 * time.Millisecond
	c.connected(&account{name: "u-one", id: "42"})
	set := func(answer string) {
		bot.Lock()
		defer bot.Unlock()
		bot.answer = answer
	}
	for _, outage := range []string{journal.Offline, journal.Unknown} {
		set(outage)
		event := journal.Event{Kind: journal.Ticket, Text: outage, Person: &journal.Person{Account: "u-one"}}
		if got := report(t, c, event); got != journal.Kept {
			t.Fatal(got)
		}
		time.Sleep(100 * time.Millisecond)
		set(journal.OK)
	}
	events := bot.await(t, 2)
	time.Sleep(100 * time.Millisecond)
	if events = bot.await(t, 2); len(events) != 2 || events[0].Text != journal.Offline || events[1].Person.Discord != "42" {
		t.Error("wrong tickets", events)
	}
}

// The game reports a vanished admission as "gone". Without the game the gateway reports the logout itself.
func TestLogoutOfARealConnection(t *testing.T) {
	x, bot := newIsland(t, 50*time.Millisecond), &readers{}
	bot.listen(x.gate.journal)
	x.gate.journal.version = "2027.01.9"
	member := x.player(42)
	ctx, cancel := context.WithTimeout(t.Context(), 8*time.Second)
	defer cancel()
	visit := func(session string, end func()) {
		member.play(ctx, x.edge.URL, func(live context.Context, _ int) error {
			who := &journal.Person{Account: member.Name}
			if got := report(t, x.gate.journal, journal.Event{Kind: journal.Login, At: time.Now().Unix(), Session: session, Person: who}); got != journal.OK {
				t.Error(got)
			}
			end()
			<-live.Done()
			return live.Err()
		}, x.api)
	}
	visit("a", func() { x.member.Store(404) })
	events := bot.await(t, 2)
	if events[0].Version != "2027.01.9" || events[0].Person.Discord != "42" {
		t.Error("incomplete login", events[0])
	}
	if out := events[1]; out.Kind != journal.Logout || out.Session != "a" || out.Reason != "membership" || out.Person.Discord != "42" {
		t.Error("wrong logout", out)
	}
	if got := report(t, x.gate.journal, journal.Event{Kind: journal.Logout, Session: "a", Reason: "gone", Person: &journal.Person{Account: member.Name}}); got != journal.OK {
		t.Error(got)
	}
	if late := bot.await(t, 3)[2]; late.Reason != "membership" || late.Session != "a" {
		t.Error("the same reason for the same session", late)
	}

	// A gateway that ends names the restart, once for each session.
	x.member.Store(200)
	member = x.player(42)
	visit("b", func() {
		x.gate.Farewell(ctx)
		x.gate.Farewell(ctx)
		x.member.Store(404)
	})
	time.Sleep(200 * time.Millisecond)
	events = bot.await(t, 5)
	if len(events) != 5 || events[4].Session != "b" || events[4].Reason != "restart" {
		t.Error("wrong farewell", events[3:])
	}
}

func TestJournalSocketIsPrivate(t *testing.T) {
	dir, err := os.MkdirTemp("", "rpj")
	if err != nil {
		t.Fatal(err)
	}
	defer os.RemoveAll(dir)
	x, bot := newIsland(t, time.Minute), &readers{}
	bot.listen(x.gate.journal)
	path := filepath.Join(dir, "j.sock")
	listener, err := x.gate.ListenJournal(path)
	if err != nil {
		t.Fatal(err)
	}
	defer listener.Close()
	info, err := os.Stat(path)
	if err != nil || info.Mode().Perm()&0o007 != 0 {
		t.Error("other services can reach the socket", info.Mode(), err)
	}
	if got := journal.Deliver(t.Context(), path, &journal.Event{Kind: journal.Collapse}, nil); got != journal.OK {
		t.Error(got)
	}
	bot.await(t, 1)
}
