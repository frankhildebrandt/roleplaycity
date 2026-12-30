package main

import (
	"encoding/json"
	"io"
	"net/http"
	"strings"
	"testing"
	"unicode/utf8"

	d "github.com/bwmarrin/discordgo"
)

func TestQuestionsFitDiscord(t *testing.T) {
	tags := forumTags(&d.Channel{Name: feedback})
	for _, q := range openQuestions {
		if utf8.RuneCountInString(q.title) > 100 || utf8.RuneCountInString(q.body+signature) > 2000 {
			t.Error(q.title, "is too long")
		}
		known := false
		for _, tag := range tags {
			known = known || tag.Name == q.tag && !tag.Moderated
		}
		if !known {
			t.Error(q.title, "has no matching topic")
		}
	}
}

func TestQuestionsAreAskedOnce(t *testing.T) {
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	active := []*d.Channel{
		{Name: openQuestions[0].title, ParentID: "7", OwnerID: "99"},
		{Name: openQuestions[1].title, ParentID: "8", OwnerID: "99"},
	}
	var sent []string
	s.Client = &http.Client{Transport: roundTrip(func(r *http.Request) (*http.Response, error) {
		var answer any
		switch {
		case r.Method == http.MethodPost && strings.HasSuffix(r.URL.Path, "/channels/7/threads"):
			var post struct {
				d.ThreadStart
				Message d.MessageSend
			}
			if err := json.NewDecoder(r.Body).Decode(&post); err != nil {
				return nil, err
			}
			if len(post.AppliedTags) != 1 || post.AppliedTags[0] != "Leistung-1" {
				t.Error("wrong topic", post.AppliedTags)
			}
			if post.Message.Content != openQuestions[1].body+signature || post.Message.AllowedMentions == nil || len(post.Message.AllowedMentions.Parse) != 0 {
				t.Fatal("wrong question or mentions enabled")
			}
			sent = append(sent, post.Name)
			thread := &d.Channel{ID: "70", Name: post.Name, ParentID: "7", OwnerID: "99"}
			active = append(active, thread)
			answer = thread
		case strings.HasSuffix(r.URL.Path, "/guilds/1/threads/active"):
			answer = d.ThreadsList{Threads: active}
		case strings.HasSuffix(r.URL.Path, "/channels/7/threads/archived/public"):
			answer = d.ThreadsList{}
		default:
			t.Fatal("unexpected request", r.Method, r.URL.Path)
		}
		body, err := json.Marshal(answer)
		return &http.Response{StatusCode: http.StatusOK, Header: http.Header{}, Body: io.NopCloser(strings.NewReader(string(body)))}, err
	})}
	tags := forumTags(&d.Channel{Name: feedback})
	for i := range tags {
		tags[i].ID = tags[i].Name + "-1"
	}
	b := bot{Session: s, app: "99", guild: "1"}
	forum := &d.Channel{ID: "7", AvailableTags: tags}
	for range 2 {
		if err := b.askPlayers(forum); err != nil {
			t.Fatal(err)
		}
	}
	if len(sent) != 1 || sent[0] != openQuestions[1].title {
		t.Error("expected only the missing question once", sent)
	}
}
