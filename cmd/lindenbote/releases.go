package main

import (
	_ "embed"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"regexp"
	"strings"
	"time"
	"unicode/utf8"

	d "github.com/bwmarrin/discordgo"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

const gateway = "http://127.0.0.1:27780"
const source = "https://github.com/frankhildebrandt/roleplaycity/commit/"
const buildMarker = "RoleplayCity · Lindenbote · Build "
const versionMarker = "RoleplayCity · Lindenbote · Version "

// These two published releases predate the gateway's release notes endpoint.
//
//go:embed history/2026.12.1.md
var firstNotes string

//go:embed history/2026.12.2.md
var islandNotes string

var firstBuild = release.Build{Sequence: 4000001, Revision: "47ae07d4f25b97122541ea485ebe5fa612b41dad"}
var islandBuild = release.Build{Sequence: 5000001, Revision: "e03980e6209bb4ab1048aeddb8e75f122341a80e"}
var revision = regexp.MustCompile("^[0-9a-f]{40}$")

func activeBuild(client *http.Client) (release.Build, error) {
	var build release.Build
	res, err := client.Get(gateway + "/healthz")
	if err != nil {
		return build, err
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK || json.NewDecoder(io.LimitReader(res.Body, 512)).Decode(&build) != nil ||
		build.Sequence == 0 || build.PublicVersion().Number == 0 || !revision.MatchString(build.Revision) {
		return build, errors.New("Lindenholm ist noch nicht bereit")
	}
	return build, nil
}

// Require the same revision as the health check, even during a switch or rollback.
func notesFor(client *http.Client, build release.Build) (string, error) {
	switch build {
	case firstBuild:
		return firstNotes, nil
	case islandBuild:
		return islandNotes, nil
	}
	res, err := client.Get(gateway + "/changelog")
	if err != nil {
		return "", err
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK || res.Header.Get("X-RoleplayCity-Revision") != build.Revision {
		return "", errors.New("Versionshinweise passen nicht zum aktiven Stand")
	}
	data, err := io.ReadAll(io.LimitReader(res.Body, 16<<10))
	return string(data), err
}

func releaseEmbed(build release.Build, notes string) (*d.MessageEmbed, error) {
	heading, body, ok := strings.Cut(strings.TrimSpace(notes), "\n")
	title := strings.TrimSpace(strings.TrimPrefix(heading, "# "))
	body = strings.TrimSpace(body)
	if build.PublicVersion().Number == 0 || !ok || !strings.HasPrefix(heading, "# ") || title == "" || body == "" ||
		strings.ContainsAny(title, "[]()") || strings.ContainsAny(notes, "@") || strings.Contains(notes, "<") ||
		!utf8.ValidString(notes) || utf8.RuneCountInString(title) > 90 || utf8.RuneCountInString(body) > 3900 {
		return nil, errors.New("Titel oder Text der Versionshinweise ungültig")
	}
	return &d.MessageEmbed{Title: fmt.Sprintf("%s · %s", build.PublicVersion(), title), Description: body,
		URL: source + build.Revision, Color: 0xf5ae63, Footer: &d.MessageEmbedFooter{
			Text: versionMarker + build.PublicVersion().String(),
		}}, nil
}

// Only announce a stable live build. A failed Discord request is retried using the channel as a record.
func (b *bot) followReleases(stop <-chan os.Signal) error {
	ticker := time.NewTicker(30 * time.Second)
	defer ticker.Stop()
	var previous, published release.Build
	for {
		build, err := activeBuild(b.Client)
		if err != nil {
			previous = release.Build{}
		} else {
			if build == previous && build != published {
				if err = b.changelog(build); err != nil {
					log.Print("Changelog konnte nicht abgeglichen werden")
				} else {
					published = build
				}
			}
			previous = build
		}
		select {
		case <-stop:
			return nil
		case <-ticker.C:
		}
	}
}
