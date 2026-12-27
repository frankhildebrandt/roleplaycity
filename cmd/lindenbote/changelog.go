package main

import (
	"errors"
	"fmt"
	"slices"
	"strconv"
	"strings"

	d "github.com/bwmarrin/discordgo"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

type archive map[release.Version]*d.Message

// Follow Discord's pagination so an old entry or the pinned index cannot fall off the first page.
func (b *bot) history(channel string) (archive, []*d.Message, error) {
	entries := archive{}
	var index []*d.Message
	var before string
	for {
		messages, err := b.ChannelMessages(channel, 100, before, "", "")
		if err != nil {
			return nil, nil, err
		}
		for _, m := range messages {
			if m.Author == nil || m.Author.ID != b.app || len(m.Embeds) != 1 || m.Embeds[0].Footer == nil {
				continue
			}
			marker := m.Embeds[0].Footer.Text
			if marker == "RoleplayCity · Lindenbote · changelog" {
				index = append(index, m)
			}
			var label release.Version
			if raw, ok := strings.CutPrefix(marker, versionMarker); ok {
				if err := label.UnmarshalText([]byte(raw)); err != nil {
					return nil, nil, err
				}
			} else if id, ok := strings.CutPrefix(marker, buildMarker); ok {
				n, err := strconv.ParseUint(id, 10, 64)
				label = release.Build{Sequence: n}.PublicVersion()
				if err != nil || label.Number == 0 {
					return nil, nil, errors.New("Unbekannter Altbestand im Changelog")
				}
			} else {
				continue
			}
			if entries[label] != nil {
				return nil, nil, errors.New("Doppelte Version im Changelog")
			}
			entries[label] = m
		}
		if len(messages) < 100 {
			break
		}
		before = messages[len(messages)-1].ID
	}
	return entries, index, nil
}

// Upgrade only the old titles and footers in place. Preserve their links and original notes.
func (b *bot) renameLegacy(channel string, m *d.Message, build release.Build) error {
	previous := m.Embeds[0]
	id := strconv.FormatUint(build.Sequence, 10)
	if previous.Footer.Text != buildMarker+id {
		return nil
	}
	title, ok := strings.CutPrefix(previous.Title, id+" · ")
	if !ok {
		return errors.New("Unbekannte Überschrift im Changelog")
	}
	updated := &d.MessageEmbed{Title: build.PublicVersion().String() + " · " + title, Description: previous.Description,
		URL: previous.URL, Color: previous.Color, Footer: &d.MessageEmbedFooter{Text: versionMarker + build.PublicVersion().String()}}
	edit := d.NewMessageEdit(channel, m.ID).SetEmbed(updated)
	edit.AllowedMentions = &d.MessageAllowedMentions{}
	if _, err := b.ChannelMessageEditComplex(edit); err != nil {
		return err
	}
	m.Embeds[0] = updated
	return nil
}

// A published version is permanently tied to one commit.
func (b *bot) appendBuild(channel string, entries archive, build release.Build) error {
	if m := entries[build.PublicVersion()]; m != nil {
		if m.Embeds[0].URL != source+build.Revision {
			return errors.New("Build bereits mit anderem Commit veröffentlicht")
		}
		return b.renameLegacy(channel, m, build)
	}
	notes, err := notesFor(b.Client, build)
	if err != nil {
		return err
	}
	embed, err := releaseEmbed(build, notes)
	if err != nil {
		return err
	}
	for _, m := range entries {
		if m.Embeds[0].Description == embed.Description {
			embed, err = releaseEmbed(build, "# Technische Aktualisierung\nDie Spielversion wurde aktualisiert. Der Titel führt zum Quellstand. Beim nächsten Start prüft der Launcher automatisch die geänderten Dateien. Die zuletzt veröffentlichten Spielhinweise gelten weiter.")
			if err != nil {
				return err
			}
			break
		}
	}
	msg, err := b.ChannelMessageSendComplex(channel, &d.MessageSend{
		Embeds: []*d.MessageEmbed{embed}, AllowedMentions: &d.MessageAllowedMentions{}, Flags: d.MessageFlagsSuppressNotifications,
	})
	if err != nil {
		return err
	}
	entries[build.PublicVersion()] = msg
	return nil
}

func (entries archive) guide(guild, channel string, current release.Version) guide {
	ids := make([]release.Version, 0, len(entries))
	for id := range entries {
		if id != current {
			ids = append(ids, id)
		}
	}
	slices.SortFunc(ids, release.Version.Compare)
	slices.Reverse(ids)
	link := func(id release.Version) string {
		msg := entries[id]
		return fmt.Sprintf("[%s](https://discord.com/channels/%s/%s/%s)", msg.Embeds[0].Title, guild, channel, msg.ID)
	}
	var body strings.Builder
	fmt.Fprintf(&body, "**Jetzt auf Lindenholm**\n%s\n\n", link(current))
	if len(ids) > 0 {
		body.WriteString("**Frühere Veröffentlichungen**\n")
	}
	for i, id := range ids {
		if i == 12 {
			fmt.Fprintf(&body, "\nAlle älteren Beiträge bleiben im Kanal. Zum ersten Eintrag geht es [hier](https://discord.com/channels/%s/%s/%s).\n", guild, channel, entries[ids[len(ids)-1]].ID)
			break
		}
		body.WriteString(link(id) + "\n")
	}
	body.WriteString("\nJeder Eintrag führt die Neuerungen, die Bedienung und bekannte Einschränkungen seiner Version auf. Ein Klick auf den Titel des Einzelbeitrags öffnet den zugehörigen Quellstand.\n\n[Launcher herunterladen](https://roleplaycity.hildebrandt.io/)")
	return guide{"changelog", "Lindenholm · Versionsarchiv", body.String(), 0x25b7aa}
}

func (b *bot) changelog(build release.Build) error {
	ch := b.channels["changelog"]
	if ch == nil || ch.GuildID != b.guild || ch.Type != d.ChannelTypeGuildNews {
		return errors.New("Ankündigungskanal fehlt")
	}
	entries, index, err := b.history(ch.ID)
	if err != nil {
		return err
	}
	if len(index) > 1 {
		return errors.New("Mehrere Changelog-Verzeichnisse gefunden")
	}
	if build.Sequence >= islandBuild.Sequence {
		for _, archived := range []release.Build{firstBuild, islandBuild} {
			if err = b.appendBuild(ch.ID, entries, archived); err != nil {
				return err
			}
		}
	}
	if err = b.appendBuild(ch.ID, entries, build); err != nil {
		return err
	}
	return b.pinGuide(ch.ID, entries.guide(b.guild, ch.ID, build.PublicVersion()), index, false)
}
