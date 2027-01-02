package main

import d "github.com/bwmarrin/discordgo"

const (
	leadership = "Serverleitung"
	dev        = "Entwicklung"
	moderation = "Moderation"
	staff      = "Team"
	support    = "Support"
	waiting    = "Warteraum"
	questions  = "supportforum"
	feedback   = "testfragen"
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

var feedbackForum = room{
	name: feedback, parent: plaza, kind: d.ChannelTypeGuildForum,
	topic: "Hier fragen wir euch nach euren Erfahrungen mit der Technik und der Spielwelt. Antworte direkt unter der passenden Frage. Ein kurzer Eindruck hilft schon.\n\n" +
		"Serverleitung und Entwicklung stellen die Fragen. Eigene Vorschläge gehören zu den Ideen, Fehler in die Fehlerberichte. Dieses Forum ist öffentlich. Entferne persönliche Daten auch aus Bildern.",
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
		{support, "", "", category, ""},
		{team, "", "", category, ""},

		{"willkommen", info, "", chat, "Neu auf Lindenholm? Hier beginnt dein Weg auf die Insel."},
		{"regeln", info, g.RulesChannelID, chat, "Wie wir auf Discord und im Spiel miteinander umgehen."},
		{"einstieg", info, "", chat, "Launcher, Discord-Anmeldung, Tasten und deine erste Begegnung am Lindenkai."},
		{"changelog", info, "", d.ChannelTypeGuildNews, "Was sich auf Lindenholm ändert. Spielbare Neuerungen, Korrekturen und Hinweise zu neuen Builds."},

		{"allgemein", plaza, g.SystemChannelID, chat, "Hier ist Platz für Gespräche außerhalb deiner Rolle. Was beschäftigt euch auf Lindenholm?"},
		{"mitspielersuche", plaza, "", chat, "Wer sucht wen? Schreib kurz deine Idee für eine Szene, den Treffpunkt und eine passende Uhrzeit."},
		{"ideen", plaza, "", forum, "Eine Idee pro Beitrag. Wähle ein Thema und gib deiner Idee einen konkreten Titel.\n\n**Welche Szene würdest du gerne spielen?**\n**Was fehlt dir dafür auf Lindenholm?**\n**Wer könnte mitmachen?**\n\nSchau zuerst nach ähnlichen Ideen. Ergänze sie dort und gib deinen Favoriten ein 👍. Das Team setzt die Status-Tags. Eine Diskussion ist noch keine Zusage."},
		feedbackForum,
		{"hilfe", support, "", chat, "Kurze Frage? Frag hier. Für ausführliche Hilfe nutze das Supportforum. Für ein Gespräch tritt dem Warteraum bei. Das Team holt dich in einen freien Raum. Bitte keine Kontodaten oder Codes posten."},
		{questions, support, "", forum, "Wobei brauchst du Hilfe? Wähle ein Thema, beschreibe dein Ziel und was du bereits versucht hast. Ein Anliegen pro Beitrag. Bei technischen Fragen helfen Betriebssystem, Spielversion und der genaue Wortlaut der Meldung.\n\nDieses Forum ist öffentlich. Entferne persönliche Daten und Zugangscodes auch aus Bildern. Für vertrauliche Anliegen nutze den Sprachwarteraum. Reproduzierbare Spielfehler gehören in die Fehlerberichte."},
		{"fehlerberichte", support, "", forum, "Ein Fehler pro Beitrag. Nenne Betriebssystem, Version, Ort auf der Insel und Schritte zum Nachstellen. Was hast du erwartet, was ist passiert? Persönliche Daten und Anmeldedaten bitte aus Bildern und Protokollen entfernen."},

		{"Hafenrunde", lounge, "Allgemein", voice, ""},
		{"Café Linde", lounge, "", voice, ""},
		{"Technikhilfe", lounge, "", voice, ""},
		{waiting, support, "", voice, ""},
		{"Support 1", support, "", voice, ""},
		{"Support 2", support, "", voice, ""},
		{"Support 3", support, "", voice, ""},

		{"team", team, "", chat, "Übergaben und Termine für das ganze Team. Vertrauliche Anliegen gehören ins zuständige Fachteam."},
		{"support-intern", team, "", chat, "Wer übernimmt den Warteraum? Offene Anfragen mit dem Forum verlinken, keine Zugangsdaten oder privaten Mitschriften ablegen."},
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
	case r.name == logs || r.parent == logs:
		return b.logRules()
	case r.name == team || r.parent == team:
		all.Deny = view
		allow(leadership, read|write)
		switch r.name {
		case "support-intern":
			allow(support, read|write)
			allow(moderation, read|write)
		case "serverleitung":
		case "entwicklung", "ideen-intern":
			allow(dev, read|write)
		case "moderation", "sicherheitsmeldungen":
			allow(moderation, read|write)
		default:
			allow(staff, read|write)
			allow(support, read|write)
			allow(dev, read|write)
			allow(moderation, read|write)
		}
	case r.parent == support && r.kind == d.ChannelTypeGuildVoice:
		const talk = d.PermissionVoiceSpeak | d.PermissionVoiceUseVAD
		const quiet = write | d.PermissionUseEmbeddedActivities | d.PermissionReadMessageHistory | d.PermissionVoiceStreamVideo | d.PermissionUseSoundboard | d.PermissionUseExternalSounds
		all.Allow, all.Deny = view|talk, quiet|d.PermissionVoiceConnect
		if r.name == waiting {
			all.Allow, all.Deny = view|d.PermissionVoiceConnect, quiet|talk
		}
		for _, name := range []string{leadership, moderation, support} {
			allow(name, view|d.PermissionVoiceConnect|d.PermissionVoiceMoveMembers|talk)
		}
	case r.parent == info || r.name == info:
		all.Allow, all.Deny = read, write
		allow(leadership, write)
	case r.name == feedback:
		all.Allow, all.Deny = read|d.PermissionSendMessagesInThreads|d.PermissionAddReactions, d.PermissionSendMessages
		allow(leadership, d.PermissionSendMessages|d.PermissionManageThreads)
		allow(dev, d.PermissionSendMessages|d.PermissionManageThreads)
		allow(moderation, d.PermissionManageThreads)
	case r.kind == d.ChannelTypeGuildForum:
		all.Allow = forum
		allow(leadership, d.PermissionManageThreads)
		allow(moderation, d.PermissionManageThreads)
		if r.name != questions {
			allow(dev, d.PermissionManageThreads)
		}
		if r.parent == support {
			allow(support, d.PermissionManageThreads)
		}
	default:
		return nil
	}
	return rules
}

func forumTags(c *d.Channel) []d.ForumTag {
	labels := []string{"Spielwelt", "Rollenspiel", "Gebäude", "Figuren", "Handy & Tablet", "Sprache", "Technik", "Sonstiges"}
	statuses := []string{"In Prüfung", "Geplant", "In Arbeit", "Umgesetzt", "Zurückgestellt"}
	if c.Name == questions {
		labels = []string{"Erste Schritte", "Launcher & Updates", "Discord-Login", "Charakter", "Sprachchat", "Spielhilfe", "Sonstiges"}
		statuses = []string{"In Betreuung", "Rückfrage", "Gelöst"}
	}
	if c.Name == "fehlerberichte" {
		labels = []string{"Installation", "Discord-Login", "Spielwelt", "Grafik", "Audio", "Absturz", "Sonstiges"}
		statuses = []string{"Rückfrage", "Bestätigt", "In Arbeit", "Behoben"}
	}
	if c.Name == feedback {
		labels = []string{"Grafik", "Leistung", "Sonstiges"}
		statuses = []string{"Beantwortet"}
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
