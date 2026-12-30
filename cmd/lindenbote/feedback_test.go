package main

import (
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"testing"

	d "github.com/bwmarrin/discordgo"
)

// Only the forum may be created. A retry must find both active and archived questions.
func TestFeedbackScope(t *testing.T) {
	g := &d.Guild{ID: "1", Roles: []*d.Role{
		{ID: "2", Name: leadership}, {ID: "3", Name: dev}, {ID: "4", Name: moderation},
	}}
	category := &d.Channel{ID: "5", GuildID: g.ID, Name: plaza, Type: d.ChannelTypeGuildCategory}
	channels := []*d.Channel{category, {ID: "6", GuildID: g.ID, Name: "allgemein", ParentID: "5"}}
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	b := bot{s, "99", g.ID, map[string]*d.Channel{plaza: category}, map[string]string{}}
	s.Client = &http.Client{Transport: roundTrip(func(r *http.Request) (*http.Response, error) {
		return nil, fmt.Errorf("unexpected request %s %s", r.Method, r.URL.Path)
	})}
	for _, roles := range [][]*d.Role{
		g.Roles[:2],
		append(g.Roles, &d.Role{ID: "10", Name: dev}),
		{g.Roles[0], g.Roles[1], {ID: "4", Name: moderation, Managed: true}},
	} {
		if err := b.feedback(&d.Guild{ID: g.ID, Roles: roles}, channels); err == nil || !strings.Contains(err.Error(), "Rolle") {
			t.Fatalf("invalid role should stop before a request, got %v", err)
		}
	}
	delete(b.channels, plaza)
	if err := b.feedback(g, channels); err == nil || !strings.Contains(err.Error(), "Kategorie") {
		t.Fatalf("missing category, got %v", err)
	}
	b.channels[plaza] = category
	conflict := &d.Channel{ID: "10", GuildID: g.ID, Name: feedback, Type: d.ChannelTypeGuildForum, ParentID: "123"}
	if err := b.feedback(g, append(channels, conflict)); err == nil || !strings.Contains(err.Error(), "vergeben") {
		t.Fatalf("foreign forum, got %v", err)
	}

	created := 0
	s.Client.Transport = roundTrip(func(r *http.Request) (*http.Response, error) {
		var reply any
		switch {
		case r.Method == "POST" && strings.HasSuffix(r.URL.Path, "/guilds/1/channels"):
			created++
			var ch d.Channel
			if err := json.NewDecoder(r.Body).Decode(&ch); err != nil {
				t.Fatal(err)
			}
			if ch.Name != feedback || ch.Type != d.ChannelTypeGuildForum || ch.ParentID != "5" || !samePermissions(ch.PermissionOverwrites, b.permissions(feedbackForum)) {
				t.Fatalf("wrong forum or rules %+v", ch)
			}
			ch.ID, ch.GuildID = "7", g.ID
			ch.AvailableTags = forumTags(&ch)
			ch.DefaultForumLayout = d.ForumLayoutListView
			ch.Flags = d.ChannelFlagRequireTag
			reply = &ch
			channels = append(channels, &ch)
		case r.Method == "GET" && strings.HasSuffix(r.URL.Path, "/guilds/1/threads/active"):
			reply = d.ThreadsList{Threads: []*d.Channel{{Name: openQuestions[0].title, ParentID: "7", OwnerID: b.app}}}
		case r.Method == "GET" && strings.HasSuffix(r.URL.Path, "/channels/7/threads/archived/public"):
			reply = d.ThreadsList{Threads: []*d.Channel{{Name: openQuestions[1].title, ParentID: "7", OwnerID: b.app}}}
		default:
			t.Fatal("unexpected request", r.Method, r.URL.Path)
		}
		body, err := json.Marshal(reply)
		if err != nil {
			t.Fatal(err)
		}
		return &http.Response{StatusCode: 200, Header: http.Header{}, Body: io.NopCloser(strings.NewReader(string(body)))}, nil
	})
	for range 2 {
		if err := b.feedback(g, channels); err != nil {
			t.Fatal(err)
		}
	}
	if created != 1 {
		t.Fatalf("created %d forums", created)
	}
}
