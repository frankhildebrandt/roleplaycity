package main

import (
	"encoding/json"
	"io"
	"net/http"
	"os"
	"strconv"
	"strings"
	"testing"

	d "github.com/bwmarrin/discordgo"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

type roundTrip func(*http.Request) (*http.Response, error)

func (f roundTrip) RoundTrip(r *http.Request) (*http.Response, error) { return f(r) }

func TestChangelog(t *testing.T) {
	for _, bad := range []string{"", "# fehlt", "# Titel\n@everyone", "# Text\n<@123>", "# Titel\n" + strings.Repeat("x", 3901)} {
		if _, err := releaseEmbed(firstBuild, bad); err == nil {
			t.Fatal("invalid note accepted")
		}
	}
	note, err := os.ReadFile("../gateway/web/neu.md")
	if err != nil {
		t.Fatal(err)
	}
	next := release.Build{Revision: strings.Repeat("b", 40), Sequence: 6000001}
	if _, err := releaseEmbed(next, string(note)); err != nil {
		t.Fatal(err)
	}
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	channel := &d.Channel{ID: "234", GuildID: "123", Type: d.ChannelTypeGuildNews}
	b := bot{Session: s, app: "99", guild: "123", channels: map[string]*d.Channel{"changelog": channel}}
	author := &d.User{ID: b.app}
	index := &d.Message{ID: "77", Author: author, Pinned: true, Embeds: []*d.MessageEmbed{{Footer: &d.MessageEmbedFooter{Text: "RoleplayCity · Lindenbote · changelog"}}}}
	messages := []*d.Message{index}
	// Place the original index behind a complete page of unrelated messages.
	for i := 1; i <= 100; i++ {
		messages = append([]*d.Message{{ID: strconv.Itoa(1000 + i)}}, messages...)
	}
	posts, edits := 0, 0
	revisionHeader := "old"
	s.Client.Transport = roundTrip(func(r *http.Request) (*http.Response, error) {
		resp := &http.Response{StatusCode: 200, Header: make(http.Header)}
		var value any
		switch {
		case r.URL.String() == gateway+"/changelog":
			resp.Header.Set("X-RoleplayCity-Revision", revisionHeader)
			resp.Body = io.NopCloser(strings.NewReader(string(note)))
			return resp, nil
		case r.URL.String() == gateway+"/healthz":
			value = next
		case r.Method == "GET" && strings.HasSuffix(r.URL.Path, "/channels/234/messages"):
			start := 0
			if id := r.URL.Query().Get("before"); id != "" {
				for i, m := range messages {
					if m.ID == id {
						start = i + 1
					}
				}
				if start == 0 {
					t.Fatal("wrong cursor")
				}
			}
			value = messages[start:min(start+100, len(messages))]
		case r.Method == "POST" && strings.HasSuffix(r.URL.Path, "/channels/234/messages"):
			var sent d.MessageSend
			if json.NewDecoder(r.Body).Decode(&sent) != nil || sent.AllowedMentions == nil || len(sent.AllowedMentions.Parse) > 0 || sent.Flags&d.MessageFlagsSuppressNotifications == 0 {
				t.Fatal("message must suppress notifications")
			}
			posts++
			msg := &d.Message{ID: strconv.Itoa(posts + 2000), Author: author, Embeds: sent.Embeds}
			messages = append([]*d.Message{msg}, messages...)
			value = msg
		case r.Method == "PATCH" && strings.HasSuffix(r.URL.Path, "/channels/234/messages/77"):
			var edit d.MessageEdit
			if json.NewDecoder(r.Body).Decode(&edit) != nil || edit.Embeds == nil {
				t.Fatal("invalid index")
			}
			index.Embeds = *edit.Embeds
			edits++
			value = index
		default:
			t.Fatalf("unexpected %s %s", r.Method, r.URL.Path)
		}
		data, _ := json.Marshal(value)
		resp.Body = io.NopCloser(strings.NewReader(string(data)))
		return resp, nil
	})
	if build, err := activeBuild(s.Client); err != nil || build != next {
		t.Fatal(build, err)
	}
	for _, build := range []release.Build{islandBuild, islandBuild} {
		if err := b.changelog(build); err != nil {
			t.Fatal(err)
		}
	}
	if posts != 2 || edits != 1 {
		t.Fatal("restart must not post again", posts, edits)
	}
	if err := b.changelog(next); err == nil || posts != 2 {
		t.Fatal("cross-release notes accepted")
	}
	revisionHeader = next.Revision
	for _, build := range []release.Build{next, islandBuild, next, next} {
		if err := b.changelog(build); err != nil {
			t.Fatal(err)
		}
	}
	body := index.Embeds[0].Description
	if posts != 3 || edits != 4 || !strings.Contains(body, "/123/234/2003") || !strings.Contains(body, "/123/234/2001") {
		t.Fatal(posts, edits, body)
	}
	if !strings.HasPrefix(messages[0].Embeds[0].Title, "6000001") || messages[2].Embeds[0].URL != source+firstBuild.Revision {
		t.Fatal("entry changed")
	}
}
