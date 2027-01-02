package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"slices"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"

	d "github.com/bwmarrin/discordgo"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

const (
	guildID = "100"
	botID   = "900"
)

// A community in memory. It keeps what the bot creates and counts every change.
type community struct {
	t *testing.T
	sync.Mutex
	roles    []*d.Role
	channels []*d.Channel
	messages map[string][]*d.Message
	pictures int
	changes  int
	status   int
	next     int
}

func newCommunity(t *testing.T) (*community, *bot) {
	t.Helper()
	c := &community{t: t, next: 1000, messages: map[string][]*d.Message{}}
	for i, name := range []string{"@everyone", leadership, projectLead, dev, moderation, staff, support, "Whitelist"} {
		id := strconv.Itoa(200 + i)
		if i == 0 {
			id = guildID
		}
		c.roles = append(c.roles, &d.Role{ID: id, Name: name, Permissions: d.PermissionViewChannel | d.PermissionSendMessages})
	}
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	s.Client.Transport = roundTrip(c.answer)
	return c, &bot{Session: s, app: botID, guild: guildID, roles: map[string]string{}, channels: map[string]*d.Channel{}}
}

func (c *community) answer(r *http.Request) (*http.Response, error) {
	c.Lock()
	defer c.Unlock()
	reply := func(status int, value any) (*http.Response, error) {
		data, _ := json.Marshal(value)
		return &http.Response{StatusCode: status, Header: http.Header{}, Body: io.NopCloser(bytes.NewReader(data))}, nil
	}
	if c.status != 0 {
		return reply(c.status, map[string]any{"message": "no"})
	}
	_, path, _ := strings.Cut(r.URL.Path, "/api/v")
	_, path, _ = strings.Cut(path, "/")
	parts := strings.Split(path, "/")
	if r.Method != "GET" {
		c.changes++
	}
	switch {
	case path == "guilds/"+guildID+"/roles" && r.Method == "POST":
		var sent struct{ Name, Permissions string }
		if json.NewDecoder(r.Body).Decode(&sent) != nil || sent.Permissions != "0" {
			c.t.Error("a new role must not carry any rights", sent)
		}
		c.next++
		c.roles = append(c.roles, &d.Role{ID: strconv.Itoa(c.next), Name: sent.Name})
		return reply(200, c.roles[len(c.roles)-1])
	case path == "guilds/"+guildID+"/channels" && r.Method == "POST":
		ch := new(d.Channel)
		if err := json.NewDecoder(r.Body).Decode(ch); err != nil {
			c.t.Error(err)
		}
		c.next++
		ch.ID, ch.GuildID = strconv.Itoa(c.next), guildID
		c.channels = append(c.channels, ch)
		return reply(200, ch)
	case path == "guilds/"+guildID+"/channels":
		return reply(200, c.channels)
	case len(parts) == 2 && parts[0] == "channels" && r.Method == "GET":
		if i := slices.IndexFunc(c.channels, func(ch *d.Channel) bool { return ch.ID == parts[1] }); i >= 0 {
			return reply(200, c.channels[i])
		}
	case len(parts) == 3 && parts[2] == "messages" && r.Method == "GET":
		before, _ := strconv.ParseInt(r.URL.Query().Get("before"), 10, 64)
		page := []*d.Message{}
		for _, m := range slices.Backward(c.messages[parts[1]]) {
			if id, _ := strconv.ParseInt(m.ID, 10, 64); id < before && len(page) < 100 {
				page = append(page, m)
			}
		}
		return reply(200, page)
	case len(parts) == 3 && parts[2] == "messages" && r.Method == "POST":
		return reply(200, c.post(parts[1], r))
	case len(parts) == 4 && parts[2] == "messages" && r.Method == "DELETE":
		c.messages[parts[1]] = slices.DeleteFunc(c.messages[parts[1]], func(m *d.Message) bool { return m.ID == parts[3] })
		return reply(204, nil)
	}
	c.t.Errorf("unexpected request %s %s", r.Method, path)
	return reply(404, nil)
}

func (c *community) post(channel string, r *http.Request) *d.Message {
	var sent d.MessageSend
	body := io.Reader(r.Body)
	if strings.HasPrefix(r.Header.Get("Content-Type"), "multipart/") {
		if err := r.ParseMultipartForm(4 << 20); err != nil {
			c.t.Error(err)
		}
		body = strings.NewReader(r.FormValue("payload_json"))
		c.pictures += len(r.MultipartForm.File)
	}
	if err := json.NewDecoder(body).Decode(&sent); err != nil {
		c.t.Error(err)
	}
	if sent.AllowedMentions == nil || len(sent.AllowedMentions.Parse)+len(sent.AllowedMentions.Users)+len(sent.AllowedMentions.Roles) > 0 {
		c.t.Error("a log must not notify anybody")
	}
	if len([]rune(sent.Content)) > 2000 || sent.Content == "" {
		c.t.Error("Discord refuses this length", len(sent.Content))
	}
	c.next++
	m := &d.Message{ID: strconv.Itoa(c.next), ChannelID: channel, Content: sent.Content, Author: &d.User{ID: botID}}
	c.messages[channel] = append(c.messages[channel], m)
	return m
}

func (c *community) guild() *d.Guild { return &d.Guild{ID: guildID, Roles: slices.Clone(c.roles)} }

func (c *community) texts(b *bot, name string) string {
	c.Lock()
	defer c.Unlock()
	var all []string
	for _, m := range c.messages[b.channels[name].ID] {
		all = append(all, m.Content)
	}
	return strings.Join(all, "\n")
}

// Whether a member with this role sees a channel, by the rules Discord applies.
func (c *community) sees(ch *d.Channel, role string) bool {
	id := ""
	for _, r := range c.roles {
		if r.Name == role {
			id = r.ID
		}
	}
	view := true
	for _, target := range []string{guildID, id} {
		for _, p := range ch.PermissionOverwrites {
			if p.ID == target && p.Type == d.PermissionOverwriteTypeRole {
				view = (view && p.Deny&d.PermissionViewChannel == 0) || p.Allow&d.PermissionViewChannel != 0
			}
		}
	}
	return view
}

func TestOnlyTheChosenRolesSeeTheLogs(t *testing.T) {
	c, b := newCommunity(t)
	if err := b.setupLogs(c.guild()); err != nil {
		t.Fatal(err)
	}
	if len(c.channels) != len(logRooms()) {
		t.Fatal("missing rooms", len(c.channels))
	}
	for _, ch := range c.channels {
		for _, role := range []string{"@everyone", dev, moderation, staff, support, "Whitelist"} {
			if c.sees(ch, role) {
				t.Errorf("%s sees %s", role, ch.Name)
			}
		}
		for _, role := range []string{leadership, projectLead, logReader} {
			if !c.sees(ch, role) {
				t.Errorf("%s does not see %s", role, ch.Name)
			}
		}
		for _, p := range ch.PermissionOverwrites {
			if p.ID != botID && p.Allow&^readLogs != 0 {
				t.Error("readers only read", ch.Name, p)
			}
		}
	}
	// A second run finds everything and changes nothing.
	changes := c.changes
	if err := b.setupLogs(c.guild()); err != nil || c.changes != changes {
		t.Error("the second run changed something", err, c.changes-changes)
	}
}

func TestNothingChangesWithoutTheLeadingRoles(t *testing.T) {
	for name, prepare := range map[string]func(*community){
		"missing project": func(c *community) { c.roles = append(c.roles[:2], c.roles[3:]...) },
		"missing server":  func(c *community) { c.roles = append(c.roles[:1], c.roles[2:]...) },
		"twice":           func(c *community) { c.roles = append(c.roles, &d.Role{ID: "777", Name: projectLead}) },
		"managed":         func(c *community) { c.roles[2].Managed = true },
		"two rooms": func(c *community) {
			for _, id := range []string{"801", "802"} {
				c.channels = append(c.channels, &d.Channel{ID: id, Name: ticketLog, Type: d.ChannelTypeGuildText})
			}
		},
	} {
		c, b := newCommunity(t)
		prepare(c)
		if err := b.setupLogs(c.guild()); err == nil || c.changes != 0 {
			t.Error(name, err, c.changes)
		}
	}
}

func ready(t *testing.T) (*community, *bot, *logbook) {
	t.Helper()
	c, b := newCommunity(t)
	if err := b.setupLogs(c.guild()); err != nil {
		t.Fatal(err)
	}
	return c, b, newLogbook(b)
}

var (
	nora = &journal.Person{Discord: "501", Figure: "Nora West"}
	emil = &journal.Person{Discord: "502", Figure: "Emil Brandt"}
)

func scene(kind string) journal.Event {
	return journal.Event{Kind: kind, At: 1798900000, Person: emil, Place: "Lindenholm · Hafenstraße", X: 108.25, Y: 2, Z: -80.5}
}

func samples() map[string]journal.Event {
	login, logout := scene(journal.Login), scene(journal.Logout)
	login.Version, login.Session = "2027.01.9", "s-1"
	logout.Session, logout.Seconds, logout.Reason = "s-1", 4980, "silent"
	collapse, death := scene(journal.Collapse), scene(journal.Death)
	collapse.Reason, collapse.Means, collapse.Culprit = "wound", "Pistole", &journal.Person{Discord: "501", Figure: "Nora West", Distance: 7.3}
	death.Reason = "consent"
	rdm, vdm := scene(journal.Suspicion), scene(journal.Suspicion)
	rdm.Seconds, rdm.Blows = 14, []journal.Blow{{By: *nora, Of: *emil, Means: "Pistole", Hits: 4, Distance: 7.3, Down: true}, {By: *emil, Of: *nora, Means: "Messer", Hits: 1, Distance: 1.2}}
	vdm.Seconds, vdm.Blows = 3, []journal.Blow{{By: *nora, Of: *emil, Means: "Orkan", Hits: 2, Speed: 63, Distance: 1.9}}
	robbery, slip, failed := scene(journal.Transfer), scene(journal.Transfer), scene(journal.Transfer)
	robbery.Deed, robbery.Culprit = "robbery", nora
	robbery.Taken = []journal.Item{{Name: "Bargeld 240,50 €", Count: 1}, {Name: "Pistole", Count: 1, Serial: "LH-10422"},
		{Name: "Rucksack", Count: 1}, {Name: "Wasser", Count: 3, Depth: 1}, {Name: "Lebensmitteltüte", Count: 1, Depth: 1}, {Name: "Franzbrötchen", Count: 2, Depth: 2}}
	slip.Deed, slip.Culprit, slip.Given = "slip", nora, []journal.Item{{Name: "Schmerztabletten", Count: 4}}
	failed.Deed, failed.Culprit, failed.Reason = "robbery", nora, "far"
	ticket, alone := scene(journal.Ticket), scene(journal.Ticket)
	ticket.Text = "Ich stecke hinter dem Zaun fest."
	ticket.Near = []journal.Person{{Discord: "501", Figure: "Nora West", Distance: 3}, {Discord: "503", Figure: "Mika Vogt", Distance: 24.9}}
	free, denied := scene(journal.Release), scene(journal.Release)
	free.Person, free.Count = &journal.Person{Discord: "502", Figure: "Emil Brandt", Distance: 12.4}, 1
	denied.Reason, denied.Count = "fight", 3
	return map[string]journal.Event{
		"release": free, "release denied": denied,
		"login": login, "logout": logout, "collapse": collapse, "death": death, "rdm": rdm, "vdm": vdm,
		"robbery": robbery, "slip": slip, "failed robbery": failed, "ticket": ticket, "ticket alone": alone,
		"lost": {Kind: journal.Lost, Of: journal.Login, Count: 12},
	}
}

func TestMessages(t *testing.T) {
	for name, want := range map[string][]string{
		"login":          {loginLog, "<t:1798900000:f>", "**Emil Brandt** (<@502>)", "Version 2027.01.9"},
		"logout":         {logoutLog, "1 Std. 23 Min.", "Zeitüberschreitung"},
		"collapse":       {deathLog, "Bewusstlos", "kein Tod", "Verletzung durch Pistole", "Nora West", "7,3 m", "x 108,3 · z -80,5 · Höhe 2,0"},
		"death":          {deathLog, "Endgültiger Tod", "eigene Entscheidung"},
		"rdm":            {violenceLog, "Verdacht auf RDM", "4 × Pistole aus bis zu 7,3 m, **bewusstlos**", "14 Sek."},
		"vdm":            {violenceLog, "Verdacht auf VDM", "2 × Orkan mit bis zu 63 km/h"},
		"robbery":        {transferLog, "**Überfall**", "**Entwendet** von **Emil Brandt** (<@502>) an **Nora West**", "Nr. LH-10422", "\u2003• 3 × Wasser", "\u2003\u2003• 2 × Franzbrötchen"},
		"slip":           {transferLog, "**Heimlich zugesteckt**", "**Zugesteckt** von **Nora West** (<@501>) an **Emil Brandt**", "4 × Schmerztabletten"},
		"failed robbery": {transferLog, "Nicht zustande gekommen: zu weit entfernt", "nichts übertragen"},
		"ticket":         {ticketLog, "Ich stecke hinter dem Zaun fest.", "Umkreis von 25 m (2)", "Mika Vogt", "24,9 m"},
		"ticket alone":   {ticketLog, "war niemand"},
		"release":        {ticketLog, "**Freistellung**", "12,4 m zurückgesetzt", "1. Versuch"},
		"release denied": {ticketLog, "Nicht möglich: Kampf", "3. Versuch"},
		"lost":           {loginLog, "12 Meldungen fehlen"},
	} {
		event := samples()[name]
		room, pages := describe(&event)
		text := strings.Join(pages, "\n")
		t.Logf("#%s (%s)\n%s\n", room, name, text)
		if room != want[0] {
			t.Error(name, "belongs to", want[0])
		}
		for _, part := range want[1:] {
			if !strings.Contains(text, part) {
				t.Errorf("%s lacks %q", name, part)
			}
		}
	}
	for reason := range departures {
		event := scene(journal.Logout)
		event.Reason = reason
		if _, pages := describe(&event); !strings.Contains(pages[0], departures[reason]) {
			t.Error("missing reason", reason)
		}
	}
	if room, _ := describe(&journal.Event{Kind: "unknown"}); room != "" {
		t.Error("an unknown kind has no room")
	}
}

func TestTextFromTheGameStaysText(t *testing.T) {
	event := scene(journal.Ticket)
	event.Text = "@everyone <@1> <#2> **fett** `x` [a](https://example.org)\n# Titel"
	event.Person = &journal.Person{Discord: "502", Figure: "@here **Emil**"}
	_, pages := describe(&event)
	text := strings.ReplaceAll(pages[0], "(<@502>)", "")
	for _, bad := range []string{"@everyone", "@here", "<@1", "<#2", "**fett", " [a]", "https://", "\n#"} {
		if strings.Contains(text, bad) {
			t.Errorf("%q survived in %q", bad, text)
		}
	}
}

func TestLongListsContinueInFurtherMessages(t *testing.T) {
	event := samples()["robbery"]
	event.Taken = nil
	for i := range 400 {
		event.Taken = append(event.Taken, journal.Item{Name: fmt.Sprintf("Ding-%d.", i), Count: 2})
	}
	_, pages := describe(&event)
	text := strings.Join(pages, "\n")
	if len(pages) < 3 {
		t.Error("expected several messages", len(pages))
	}
	for i := range 400 {
		if strings.Count(text, fmt.Sprintf("Ding-%d.", i)) != 1 {
			t.Fatal("lost or repeated", i)
		}
	}
	for _, page := range pages {
		if len(page) > messageLimit {
			t.Error("too long", len(page))
		}
	}
}

func TestLogsSurviveAnOutage(t *testing.T) {
	c, b, l := ready(t)
	c.status = 503
	start := time.Now()
	for i := range queueLimit + 25 {
		event := scene(journal.Login)
		event.Version = fmt.Sprintf("v%d.", i)
		if got := l.record(&event); got != journal.OK {
			t.Fatal(got)
		}
	}
	if time.Since(start) > time.Second {
		t.Error("recording waits for Discord")
	}
	l.post(t.Context())
	if q := l.rooms[loginLog]; len(q.lines) != queueLimit || q.missing != 25 || q.pause.IsZero() {
		t.Error("wrong queue", len(q.lines), q.missing)
	}
	c.status = 0
	for range 200 {
		l.rooms[loginLog].pause = time.Time{}
		l.post(t.Context())
	}
	text := c.texts(b, loginLog)
	if !strings.Contains(text, "25 Meldungen fehlen") || strings.Contains(text, "v24.") || strings.Count(text, "Version") != queueLimit {
		t.Error("the team must read what is missing, and the rest once", strings.Count(text, "Version"))
	}
}

func TestLogoutCountsOnce(t *testing.T) {
	c, b, l := ready(t)
	event := samples()["logout"]
	for range 3 {
		l.record(&event)
	}
	l.post(t.Context())
	if strings.Count(c.texts(b, logoutLog), "Emil") != 1 {
		t.Error("repeated logout")
	}
}

func TestOpenedRoomGetsNothing(t *testing.T) {
	c, b, l := ready(t)
	event := samples()["login"]
	l.record(&event)
	for _, ch := range c.channels {
		ch.PermissionOverwrites = nil
	}
	l.post(t.Context())
	if c.texts(b, loginLog) != "" {
		t.Error("posted to a public room")
	}
	event = samples()["ticket"]
	if got := l.ticket(&event, fixtureJPEG(t, 1920, 1080)); got != journal.Offline || c.pictures != 0 {
		t.Error("ticket in a public room", got)
	}
}

func TestTicketGoesOutWithItsPicture(t *testing.T) {
	c, b, l := ready(t)
	send := func(event journal.Event, picture []byte) string {
		client, server := net.Pipe()
		defer client.Close()
		client.SetDeadline(time.Now().Add(5 * time.Second))
		l.serve(server)
		line, _ := json.Marshal(event)
		frame := append(append(line, '\n'), picture...)
		size := len(frame)
		go client.Write(append([]byte{byte(size >> 24), byte(size >> 16), byte(size >> 8), byte(size)}, frame...))
		answer, _ := io.ReadAll(client)
		return string(answer)
	}
	picture := fixtureJPEG(t, 1920, 1080)
	if got := send(samples()["ticket"], picture); got != journal.Sent || c.pictures != 1 {
		t.Fatal(got, c.pictures)
	}
	if text := c.texts(b, ticketLog); !strings.Contains(text, "Mika Vogt") {
		t.Error("incomplete ticket", text)
	}
	if got := send(samples()["ticket"], []byte("no picture")); got != journal.Invalid || c.pictures != 1 {
		t.Error("accepted a broken picture", got)
	}
	c.status = 503
	if got := send(samples()["ticket"], picture); got != journal.Offline {
		t.Error("without a place to wait the gateway keeps the ticket", got)
	}
}

// Discord is away, the bot restarts, and the ticket still arrives once with its picture.
func TestTicketWaitsForDiscord(t *testing.T) {
	t.Setenv("STATE_DIRECTORY", t.TempDir())
	c, b, l := ready(t)
	event, picture := samples()["ticket"], fixtureJPEG(t, 1920, 1080)
	c.status = 503
	if got := l.ticket(&event, picture); got != journal.Kept {
		t.Fatal(got)
	}
	l.deliver(t.Context(), 90)
	if len(l.outbox.list()) != 1 {
		t.Fatal("the ticket is gone")
	}
	c.status = 0
	l = newLogbook(b)
	for range 2 {
		l.deliver(t.Context(), 90)
		l.post(t.Context())
	}
	if text := c.texts(b, ticketLog); strings.Count(text, "Zaun") != 1 || c.pictures != 1 || len(l.outbox.list()) != 0 {
		t.Error("expected the ticket once", text, c.pictures)
	}

	// Rooms that do not exist yet are no reason to lose one either.
	b.channels = map[string]*d.Channel{}
	if got := l.ticket(&event, picture); got != journal.Kept {
		t.Error(got)
	}
	l.deliver(t.Context(), 0)
	if len(l.outbox.list()) != 0 {
		t.Error("an expired ticket has to go")
	}
}

func TestOldMessagesAreDeleted(t *testing.T) {
	c, b, l := ready(t)
	id := func(days int) string {
		return strconv.FormatInt((time.Now().AddDate(0, 0, -days).UnixMilli()-discordEpoch)<<22, 10)
	}
	for _, name := range []string{loginLog, ticketLog} {
		for _, days := range []int{100, 91, 89, 31, 29, 0} {
			c.messages[b.channels[name].ID] = append(c.messages[b.channels[name].ID],
				&d.Message{ID: id(days), Content: fmt.Sprintf("bot %d.", days), Author: &d.User{ID: botID}})
		}
		foreign := &d.Message{ID: id(95), Content: "team", Author: &d.User{ID: "501"}}
		c.messages[b.channels[name].ID] = slices.Insert(c.messages[b.channels[name].ID], 1, foreign)
	}
	keep, err := retention()
	if err != nil {
		t.Fatal(err)
	}
	l.prune(context.Background(), keep)
	if got := c.texts(b, loginLog); got != "team\nbot 29.\nbot 0." {
		t.Errorf("logs: %q", got)
	}
	if got := c.texts(b, ticketLog); got != "team\nbot 89.\nbot 31.\nbot 29.\nbot 0." {
		t.Errorf("tickets: %q", got)
	}
	for _, value := range []string{"0", "366", "x"} {
		t.Setenv("RPC_LOG_DAYS", value)
		if _, err := retention(); err == nil {
			t.Error("accepted", value)
		}
	}
	t.Setenv("RPC_LOG_DAYS", "7")
	if keep, err := retention(); err != nil || keep[loginLog] != 7 || keep[ticketLog] != 90 {
		t.Error(keep, err)
	}
}
