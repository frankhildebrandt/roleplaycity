package main

import d "github.com/bwmarrin/discordgo"

const (
	leadership = "Serverleitung"
	dev        = "Entwicklung"
	moderation = "Moderation"
	info       = "Erste Schritte"
	plaza      = "Inselgemeinschaft"
	lounge     = "Am Lindenkai"
	team       = "Team · intern"
)

type room struct {
	name, parent, original string
	kind                   d.ChannelType
	topic                  string
}

func layout(g *d.Guild) []room {
	const (
		category = d.ChannelTypeGuildCategory
		chat     = d.ChannelTypeGuildText
		voice    = d.ChannelTypeGuildVoice
		forum    = d.ChannelTypeGuildForum
	)
	return []room{
		{info, "", "", category, ""},
		{plaza, "", "Textkanäle", category, ""},
		{lounge, "", "Sprachkanäle", category, ""},
		{team, "", "", category, ""},

		{"willkommen", info, "", chat, "Neu auf Lindenholm? Hier beginnt dein Weg auf die Insel."},
		{"regeln", info, g.RulesChannelID, chat, "Wie wir auf Discord und im Spiel miteinander umgehen."},
		{"einstieg", info, "", chat, "Launcher, Discord-Anmeldung, Tasten und deine erste Begegnung am Lindenkai."},
		{"changelog", info, "", d.ChannelTypeGuildNews, "Was sich auf Lindenholm ändert. Spielbare Neuerungen, Korrekturen und Hinweise zu neuen Builds."},

		{"allgemein", plaza, g.SystemChannelID, chat, "Hier ist Platz für Gespräche außerhalb deiner Rolle. Was beschäftigt euch auf Lindenholm?"},
		{"mitspielersuche", plaza, "", chat, "Wer sucht wen? Schreib kurz deine Idee für eine Szene, den Treffpunkt und eine passende Uhrzeit."},
		{"ideen", plaza, "", forum, "Eine Idee pro Beitrag. Wähle ein Thema und gib deiner Idee einen konkreten Titel.\n\n**Welche Szene würdest du gerne spielen?**\n**Was fehlt dir dafür auf Lindenholm?**\n**Wer könnte mitmachen?**\n\nSchau zuerst nach ähnlichen Ideen. Ergänze sie dort und gib deinen Favoriten ein 👍. Das Team setzt die Status-Tags. Eine Diskussion ist noch keine Zusage."},
		{"hilfe", plaza, "", chat, "Hilfe bei Installation, Anmeldung und ersten Schritten. Bitte keine persönlichen Daten oder Zugangscodes posten."},
		{"fehlerberichte", plaza, "", forum, "Ein Fehler pro Beitrag. Nenne Betriebssystem, Version, Ort auf der Insel und Schritte zum Nachstellen. Was hast du erwartet, was ist passiert? Persönliche Daten und Anmeldedaten bitte aus Bildern und Protokollen entfernen."},

		{"Hafenrunde", lounge, "Allgemein", voice, ""},
		{"Café Linde", lounge, "", voice, ""},
		{"Technikhilfe", lounge, "", voice, ""},

		{"serverleitung", team, "", chat, "Vertrauliche Themen und Entscheidungen der Serverleitung."},
		{"entwicklung", team, "", chat, "Builds, Lua-Systeme, Blender-Assets und gemeinsame Tests."},
		{"ideen-intern", team, "", chat, "Vorschläge aus dem öffentlichen Forum abwägen. Originalbeitrag verlinken, Aufwand und Entscheidung festhalten und den Status dort nachtragen."},
		{"moderation", team, "", chat, "Absprachen der Moderation und Serverleitung. So wenig personenbezogene Daten wie nötig."},
		{"sicherheitsmeldungen", team, g.PublicUpdatesChannelID, chat, "Interne Hinweise von Discord und Sicherheitsmeldungen für die Moderation."},
		{"Teambesprechung", team, "", voice, ""},
	}
}

func (b *bot) permissions(r room) []*d.PermissionOverwrite {
	const (
		view  = d.PermissionViewChannel
		write = d.PermissionSendMessages | d.PermissionSendMessagesInThreads | d.PermissionCreatePublicThreads | d.PermissionCreatePrivateThreads
		read  = view | d.PermissionReadMessageHistory
		forum = read | d.PermissionSendMessages | d.PermissionSendMessagesInThreads | d.PermissionAddReactions
	)
	all := &d.PermissionOverwrite{ID: b.guild}
	rules := []*d.PermissionOverwrite{all}
	allow := func(role string, bits int64) {
		rules = append(rules, &d.PermissionOverwrite{ID: b.roles[role], Allow: bits})
	}
	switch {
	case r.name == team || r.parent == team:
		all.Deny = view
		allow(leadership, read|write)
		switch r.name {
		case "serverleitung":
		case "entwicklung", "ideen-intern":
			allow(dev, read|write)
		case "moderation", "sicherheitsmeldungen":
			allow(moderation, read|write)
		default:
			allow(dev, read|write)
			allow(moderation, read|write)
		}
	case r.parent == info || r.name == info:
		all.Allow, all.Deny = read, write
		allow(leadership, write)
	case r.kind == d.ChannelTypeGuildForum:
		all.Allow = forum
		allow(leadership, d.PermissionManageThreads)
		allow(moderation, d.PermissionManageThreads)
		allow(dev, d.PermissionManageThreads)
	default:
		return nil
	}
	return rules
}

func forumTags(c *d.Channel) []d.ForumTag {
	labels := []string{"Spielwelt", "Rollenspiel", "Gebäude", "Figuren", "Handy & Tablet", "Sprache", "Technik", "Sonstiges"}
	statuses := []string{"In Prüfung", "Geplant", "In Arbeit", "Umgesetzt", "Zurückgestellt"}
	if c.Name == "fehlerberichte" {
		labels = []string{"Installation", "Discord-Login", "Spielwelt", "Grafik", "Audio", "Absturz", "Sonstiges"}
		statuses = []string{"Rückfrage", "Bestätigt", "In Arbeit", "Behoben"}
	}
	tags := append([]d.ForumTag{}, c.AvailableTags...)
	for i, name := range append(labels, statuses...) {
		found := false
		for j, tag := range tags {
			if tag.Name == name {
				tags[j].Moderated = i >= len(labels)
				found = true
				break
			}
		}
		if !found {
			tags = append(tags, d.ForumTag{Name: name, Moderated: i >= len(labels)})
		}
	}
	return tags
}
