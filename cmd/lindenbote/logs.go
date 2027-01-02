package main

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"os"
	"strconv"
	"sync"
	"time"

	d "github.com/bwmarrin/discordgo"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

// A queue holds the messages of one room while Discord is slow or away. What does not fit is counted.
type queue struct {
	lines   []string
	missing int
	pause   time.Time
}

const queueLimit = 1000

// The logbook collects reports for a few seconds and posts them together, far below Discord's limits.
type logbook struct {
	bot   *bot
	mu    sync.Mutex
	rooms map[string]*queue
	gone  map[string]time.Time
	// systemd names a directory that survives restarts.
	outbox outbox
}

func newLogbook(b *bot) *logbook {
	l := &logbook{bot: b, rooms: map[string]*queue{}, gone: map[string]time.Time{}, outbox: outbox(os.Getenv("STATE_DIRECTORY"))}
	for _, r := range logRooms()[1:] {
		l.rooms[r.name] = &queue{}
	}
	return l
}

func (l *logbook) ready() bool {
	for name := range l.rooms {
		if l.bot.channels[name] == nil {
			return false
		}
	}
	return true
}

// Game and gateway may both report the end of one session. Only the first report counts.
func (l *logbook) repeated(e *journal.Event) bool {
	if e.Kind != journal.Logout || e.Session == "" {
		return false
	}
	for session, when := range l.gone {
		if time.Since(when) > time.Hour {
			delete(l.gone, session)
		}
	}
	_, known := l.gone[e.Session]
	l.gone[e.Session] = time.Now()
	return known
}

func (l *logbook) add(name string, lines ...string) {
	q := l.rooms[name]
	q.lines = append(q.lines, lines...)
	if extra := len(q.lines) - queueLimit; extra > 0 {
		q.lines = append([]string(nil), q.lines[extra:]...)
		q.missing += extra
	}
}

func (l *logbook) record(e *journal.Event) string {
	if !l.ready() {
		return journal.Offline
	}
	name, lines := describe(e)
	if name == "" {
		return journal.Invalid
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	if !l.repeated(e) {
		l.add(name, lines...)
	}
	return journal.OK
}

// The next message of a room and how many lines it takes from the queue.
func (q *queue) next() (string, int) {
	text, count := "", 0
	if q.missing > 0 {
		text = missing(q.missing)
	}
	for _, line := range q.lines {
		if text != "" && len(text)+1+len(line) > messageLimit {
			break
		}
		if text != "" {
			text += "\n"
		}
		text += line
		count++
	}
	return text, count
}

// Post what waits for one room. A failed message stays in the queue and the room rests for a while. Only a message that
// Discord refuses for its content is given up, and counted.
func (l *logbook) flush(ctx context.Context, name string) {
	q := l.rooms[name]
	for range 4 {
		l.mu.Lock()
		text, count := q.next()
		lost, resting := q.missing, time.Now().Before(q.pause)
		total := len(q.lines)
		l.mu.Unlock()
		if text == "" || resting {
			return
		}
		err := l.bot.postLog(ctx, name, text, nil)
		rejected := refused(err)
		l.mu.Lock()
		if err == nil || rejected {
			// Meanwhile a full queue may have dropped its oldest lines, these included.
			dropped := q.missing - lost
			gone := min(max(0, count-dropped), len(q.lines))
			q.lines = append([]string(nil), q.lines[gone:]...)
			q.missing = max(0, dropped-count)
			if rejected {
				q.missing += lost + count
			}
		} else {
			q.pause = time.Now().Add(30 * time.Second)
		}
		l.mu.Unlock()
		if err != nil {
			log.Printf("%s: %d Meldungen warten, %v", name, total, brief(err))
			return
		}
	}
}

// Whether Discord will never accept this message.
func refused(err error) bool {
	var api *d.RESTError
	return errors.As(err, &api) && api.Response != nil && api.Response.StatusCode == http.StatusBadRequest
}

// Discord's answers may quote the message, which does not belong in the system journal.
func brief(err error) string {
	var api *d.RESTError
	if errors.As(err, &api) && api.Response != nil {
		return fmt.Sprintf("Discord HTTP %d", api.Response.StatusCode)
	}
	return "Discord nicht erreichbar oder Kanal geändert"
}

func (b *bot) postLog(ctx context.Context, name, text string, picture io.Reader) error {
	ctx, cancel := context.WithTimeout(ctx, 16*time.Second)
	defer cancel()
	target, err := b.logTarget(ctx, name)
	if err != nil {
		return err
	}
	message := &d.MessageSend{Content: text, AllowedMentions: &d.MessageAllowedMentions{Parse: []d.AllowedMentionType{}}}
	if picture != nil {
		message.Files = []*d.File{{Name: "Lindenholm.jpg", ContentType: "image/jpeg", Reader: picture}}
	}
	_, err = b.ChannelMessageSendComplex(target.ID, message, d.WithContext(ctx), d.WithRestRetries(0), d.WithRetryOnRatelimit(false))
	return err
}

// The rest of a long list follows with the logs. Should Discord refuse the picture for good, the text still arrives.
func (l *logbook) postTicket(ctx context.Context, e *journal.Event, picture []byte) error {
	_, lines := describe(e)
	err := l.bot.postLog(ctx, ticketLog, lines[0], bytes.NewReader(picture))
	if refused(err) {
		err = l.bot.postLog(ctx, ticketLog, lines[0], nil)
	}
	if err != nil {
		return err
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	l.add(ticketLog, lines[1:]...)
	return nil
}

// A ticket goes out at once, because somebody waits for the answer. Whatever keeps Discord from taking it, the ticket stays
// here and follows later. After a lost confirmation it may appear twice, which is better than never.
func (l *logbook) ticket(e *journal.Event, picture []byte) string {
	file, err := cleanPhoto(picture)
	if err != nil {
		return journal.Invalid
	}
	if err = l.postTicket(context.Background(), e, file.Bytes()); err == nil {
		return journal.Sent
	}
	log.Print("Ticket folgt später: ", brief(err))
	if err = l.outbox.keep(e, file.Bytes()); err != nil {
		log.Print("Ticket nicht aufbewahrt: ", err)
		return journal.Offline
	}
	return journal.Kept
}

// Only the gateway reaches this socket. It limits the connections, so each one may have its own goroutine.
func (l *logbook) serve(conn net.Conn) {
	go func() {
		defer conn.Close()
		conn.SetDeadline(time.Now().Add(20 * time.Second))
		event, picture, err := journal.Read(conn)
		if err != nil {
			io.WriteString(conn, journal.Invalid)
			return
		}
		if event.Kind == journal.Ticket {
			io.WriteString(conn, l.ticket(event, picture))
			return
		}
		io.WriteString(conn, l.record(event))
	}()
}

// Post every few seconds and delete expired messages every hour until the bot ends. What waits then goes out last.
func (l *logbook) run(ctx context.Context, keep map[string]int) {
	if !l.ready() {
		log.Print("Serverlogs sind noch nicht eingerichtet")
		return
	}
	go func() {
		for {
			l.prune(ctx, keep)
			select {
			case <-ctx.Done():
				return
			case <-time.After(time.Hour):
			}
		}
	}()
	go func() {
		for {
			l.deliver(ctx, keep[ticketLog])
			select {
			case <-ctx.Done():
				return
			case <-time.After(30 * time.Second):
			}
		}
	}()
	tick := time.NewTicker(5 * time.Second)
	defer tick.Stop()
	for {
		select {
		case <-ctx.Done():
			ending, cancel := context.WithTimeout(context.Background(), 8*time.Second)
			defer cancel()
			l.post(ending)
			return
		case <-tick.C:
			l.post(ctx)
		}
	}
}

func (l *logbook) post(ctx context.Context) {
	for name := range l.rooms {
		l.flush(ctx, name)
	}
}

const discordEpoch = 1420070400000

// Delete the own messages of every room that are older than its period.
func (l *logbook) prune(ctx context.Context, keep map[string]int) {
	for name, days := range keep {
		if err := l.expire(ctx, name, time.Now().AddDate(0, 0, -days)); err != nil && ctx.Err() == nil {
			log.Printf("%s: Alte Meldungen nicht gelöscht, %v", name, brief(err))
		}
	}
}

func (l *logbook) expire(ctx context.Context, name string, limit time.Time) error {
	target, err := l.bot.logTarget(ctx, name)
	if err != nil {
		return err
	}
	before := strconv.FormatInt((limit.UnixMilli()-discordEpoch)<<22, 10)
	for {
		messages, err := l.bot.ChannelMessages(target.ID, 100, before, "", "", d.WithContext(ctx))
		if err != nil || len(messages) == 0 {
			return err
		}
		for _, message := range messages {
			if before = message.ID; message.Author == nil || message.Author.ID != l.bot.app {
				continue
			}
			if err := l.bot.ChannelMessageDelete(target.ID, message.ID, d.WithContext(ctx)); err != nil {
				return err
			}
		}
	}
}

// How many days each room keeps its messages.
func retention() (map[string]int, error) {
	keep := map[string]int{}
	for _, r := range logRooms()[1:] {
		variable, days := "RPC_LOG_DAYS", 30
		if r.name == ticketLog {
			variable, days = "RPC_TICKET_DAYS", 90
		}
		if value := os.Getenv(variable); value != "" {
			number, err := strconv.Atoi(value)
			if err != nil || number < 1 || number > 365 {
				return nil, errors.New(variable + " muss zwischen 1 und 365 Tagen liegen")
			}
			days = number
		}
		keep[r.name] = days
	}
	return keep, nil
}
