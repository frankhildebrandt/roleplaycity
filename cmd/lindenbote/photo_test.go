package main

import (
	"bytes"
	"encoding/binary"
	"encoding/json"
	"errors"
	"image"
	"image/jpeg"
	"io"
	"net"
	"net/http"
	"strings"
	"testing"
	"time"

	d "github.com/bwmarrin/discordgo"
)

func fixtureJPEG(t *testing.T, w, h int) []byte {
	t.Helper()
	var result bytes.Buffer
	if err := jpeg.Encode(&result, image.NewGray(image.Rect(0, 0, w, h)), nil); err != nil {
		t.Fatal(err)
	}
	return result.Bytes()
}

func TestPhotoTargetAndPayload(t *testing.T) {
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	channel := d.Channel{ID: "234", GuildID: "123", Name: photoChannel, Type: d.ChannelTypeGuildText}
	b := bot{Session: s, app: "99", guild: "123", channels: map[string]*d.Channel{photoChannel: &channel}}
	current := channel
	calls, sent := 0, 0
	ambiguous := false
	s.Client.Transport = roundTrip(func(r *http.Request) (*http.Response, error) {
		calls++
		if r.Method == "GET" && strings.HasSuffix(r.URL.Path, "/channels/234") {
			data, _ := json.Marshal(current)
			return &http.Response{StatusCode: 200, Header: http.Header{}, Body: io.NopCloser(bytes.NewReader(data))}, nil
		}
		if r.Method != "POST" || !strings.HasSuffix(r.URL.Path, "/channels/234/messages") {
			t.Fatalf("unexpected request %s %s", r.Method, r.URL.Path)
		}
		sent++
		if ambiguous {
			return nil, errors.New("connection stopped after upload")
		}
		if err := r.ParseMultipartForm(2 << 20); err != nil {
			t.Fatal(err)
		}
		defer r.MultipartForm.RemoveAll()
		form := r.MultipartForm
		if len(form.File) != 1 || len(form.Value) != 1 {
			t.Fatal("only the JSON envelope and picture are allowed")
		}
		var payload d.MessageSend
		if err := json.Unmarshal([]byte(r.FormValue("payload_json")), &payload); err != nil || payload.Content != "" || payload.AllowedMentions == nil || len(payload.AllowedMentions.Parse) != 0 {
			t.Fatal("unexpected message content")
		}
		for _, files := range form.File {
			if len(files) != 1 || files[0].Filename != "Lindenholm.jpg" || files[0].Header.Get("Content-Type") != "image/jpeg" {
				t.Fatal("wrong photo attachment")
			}
			file, err := files[0].Open()
			if err != nil {
				t.Fatal(err)
			}
			defer file.Close()
			data, err := io.ReadAll(file)
			if err != nil || bytes.Contains(data, []byte("private trailer")) {
				t.Fatal("untrusted trailer")
			}
			c, err := jpeg.DecodeConfig(bytes.NewReader(data))
			if err != nil || c.Width != 1920 || c.Height != 1080 {
				t.Fatal("invalid outgoing image")
			}
		}
		body := `{"channel_id":"234","id":"777","attachments":[{"filename":"Lindenholm.jpg"}]}`
		return &http.Response{StatusCode: 200, Header: http.Header{}, Body: io.NopCloser(strings.NewReader(body))}, nil
	})
	data := append(fixtureJPEG(t, 1920, 1080), []byte("private trailer")...)
	for _, bad := range [][]byte{nil, fixtureJPEG(t, 12, 12), data[:len(data)/2], append(data, make([]byte, maxPhoto)...)} {
		if got := b.sendPhoto(bad); got != "invalid" || calls != 0 {
			t.Fatalf("invalid input reached Discord, status %q", got)
		}
	}
	for i := range 4 {
		current = channel
		switch i {
		case 0:
			current.Name = "anderer-kanal"
		case 1:
			current.GuildID = "9"
		case 2:
			current.Type = d.ChannelTypeGuildForum
		case 3:
			current.ID = "235"
		}
		if b.sendPhoto(data) != "offline" || sent != 0 {
			t.Fatal("misdirected photo")
		}
	}
	current = channel
	if got := b.sendPhoto(data); got != "sent" || sent != 1 {
		t.Fatalf("status %q, sent %d", got, sent)
	}
	ambiguous = true
	if got := b.sendPhoto(data); got != "unknown" || sent != 2 {
		t.Fatalf("ambiguous response %q, sent %d", got, sent)
	}
}

func TestPicturePipe(t *testing.T) {
	for _, test := range []struct {
		size uint32
		want string
	}{{0, "ready"}, {maxPhoto + 1, ""}, {4, "sent"}} {
		client, server := net.Pipe()
		client.SetDeadline(time.Now().Add(2 * time.Second))
		go servePicture(server, func(data []byte) string {
			if string(data) != "test" {
				return "invalid"
			}
			return "sent"
		})
		if err := binary.Write(client, binary.BigEndian, test.size); err != nil {
			t.Fatal(err)
		}
		if test.size == 4 {
			io.WriteString(client, "test")
		}
		answer, err := io.ReadAll(client)
		client.Close()
		if err != nil || string(answer) != test.want {
			t.Fatalf("%d: %q, %v", test.size, answer, err)
		}
	}
}
