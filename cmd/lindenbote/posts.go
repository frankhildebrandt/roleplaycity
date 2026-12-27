package main

import (
	"fmt"
	"log"
	"os"
	"strings"

	d "github.com/bwmarrin/discordgo"
)

type guide struct {
	room, title, body string
	color             int
}

func (b *bot) guides() []guide {
	first := "Der Online-Start wird gerade vorbereitet. Sobald die Pakete geprüft sind, findest du den Download hier."
	if os.Getenv("RPC_RELEASE_ACTIVE") == "1" {
		first = "Lade den [Launcher für macOS oder Windows](https://roleplaycity.hildebrandt.io/) herunter. Entpacke die ZIP-Datei und öffne **RoleplayCity**."
	}
	return []guide{
		{"willkommen", "Willkommen auf Lindenholm!",
			"Am Lindenkai geht gerade die Sonne unter. Im Café brennt noch Licht. Wen triffst du heute, und wer kennt dich morgen schon beim Namen?\n\n" +
				"**Neu auf der Insel?** Lies zuerst {regeln}. In {einstieg} findest du den Weg ins Spiel.\n\n" +
				"**Du suchst jemanden für die erste Szene?** Schreib in {mitspielersuche}, wo du bist und was du vorhast. Auch eine Verabredung auf einen Kaffee reicht.\n\n" +
				"In {ideen} kannst du die Insel mitgestalten. Was sich im Spiel getan hat, steht in {changelog}.", 0x25b7aa},
		{"regeln", "Unsere Spielregeln",
			"**1 · Ein Platz für alle**\nBehandle andere respektvoll. Beleidigungen, Diskriminierung, Belästigung und Drohungen haben hier keinen Platz. Die [Discord-Richtlinien](https://discord.com/guidelines) gelten auch hier.\n\n" +
				"**2 · Spielt miteinander**\nLass deinem Gegenüber Zeit zum Reagieren und die Freiheit, selbst zu entscheiden. Ein Stopp beendet die Szene. Kläre vorab, ob sich alle mit einem heiklen Thema wohlfühlen.\n\n" +
				"**3 · Wissen gehört zur Rolle**\nDeine Figur weiß, was sie erlebt hat. Informationen aus Discord und Streams bleiben außerhalb der Rolle. Konflikte zwischen Figuren enden mit der Szene.\n\n" +
				"**4 · Schützt eure Privatsphäre**\nKeine persönlichen Daten, privaten Chats, Sprachaufnahmen oder Bilder anderer ohne ihre Erlaubnis teilen. Frag vor einer Aufnahme.\n\n" +
				"**5 · Haltet die Insel spielbar**\nKein Spam, keine ungefragte Werbung, keine Cheats und kein Ausnutzen von Fehlern. Melde technische Probleme in {fehlerberichte}. Wende dich bei Konflikten vertraulich an die Serverleitung.", 0xf5ae63},
		{"einstieg", "Deine ersten Minuten am Lindenkai",
			first + "\n\n**Anmelden**\nWähle im Launcher **Mit Discord anmelden** und bestätige im Browser den Zugang für dein Discord-Konto. Bleib Mitglied dieses Servers. Der Launcher prüft die Spieldateien und lädt Änderungen. Mit **Spielen** geht es auf die Insel. Lass den Launcher offen.\n\n" +
				"**Ankommen**\nBeim ersten Verbinden erstellst du deine Figur. Später öffnet **K** bei Küstenschnitt den Friseureditor und im Modeladen die Anprobe. **I** zeigt deine Garderobe. Mit **W A S D** gehst du los, **C** wechselt die Perspektive und **G** grüßt dein Gegenüber. **E** öffnet die Café-Tür oder setzt dich auf einen freien Stuhl.\n\n" +
				"**Reden und verabreden**\nHalte **V** zum Sprechen oder wähle unter **O → Sprache** die Sprachaktivierung. **B** schaltet das Mikrofon stumm. Mit **R** wechselst du zwischen Flüstern, Sprechen und Rufen. **P** öffnet das Handy, **T** dein Tablet und **Tab** die Karte. Das Handbuch findest du mit **H**.\n\nWenn du feststeckst, frag in {hilfe}.", 0x25b7aa},
		{"changelog", "Lindenholm · Neue Läden und persönliche Spielstände",
			"**Rund um den Lindenkai**\n15 Gebäudeziele liegen auf der Insel. Neu sind der Baumarkt Baudi, vier Modehäuser und der Friseur Küstenschnitt. Im Café Linde könnt ihr euch treffen. Die Stadtwache hat mehrere Etagen, Treppen und ein Leitungsbüro. Mit **Tab** findet ihr die Gebäude auf der Karte.\n\n" +
				"**Gespräche und Begegnungen**\nIhr könnt euch Figuren erstellen, winken, in Hörweite sprechen, Kontakte tauschen und über das Handy direkt anrufen. Regen, Nebel und Tageszeit erlebt ihr gemeinsam.\n\n" +
				"**Stand des Prototyps**\nDer Server speichert eure Figuren, Kleidung und Position. Er ist auf 128 Plätze eingestellt. Ein Lasttest im öffentlichen Betrieb steht aus. Es gibt noch keine fahrbaren Autos. Beschreibt neue Vorschläge in {ideen} und reproduzierbare Fehler in {fehlerberichte}.", 0xf5ae63},
		{"hilfe", "Hilfe zum Spiel und zur Anmeldung",
			"**Discord lässt dich nicht rein?** Prüfe, ob im Browser dasselbe Discord-Konto angemeldet ist wie hier. Starte die Anmeldung im Launcher neu.\n\n" +
				"**Du hörst niemanden?** Stelle dich direkt neben die andere Figur. Prüft beide die Wiedergabe mit **M**, die Mikrofonfreigabe des Betriebssystems und haltet zum Sprechen **V**.\n\n" +
				"**Du brauchst noch Hilfe?** Beschreibe kurz das Problem, dein Betriebssystem und was du bereits ausprobiert hast. Wenn du es wiederholen kannst, eröffne einen Beitrag in {fehlerberichte}.\n\n" +
				"Passwörter, Tokens, QR-Codes und Anmeldelinks gehören weder hierher noch in private Supportnachrichten.", 0x669de2},
	}
}

func (b *bot) postGuides() error {
	replace := []string{}
	for name, ch := range b.channels {
		replace = append(replace, "{"+name+"}", "<#"+ch.ID+">")
	}
	links := strings.NewReplacer(replace...)
	for _, guide := range b.guides() {
		guide.body = links.Replace(guide.body)
		ch := b.channels[guide.room]
		if ch == nil || ch.GuildID != b.guild || strings.Contains(guide.body, "{") {
			return fmt.Errorf("Kanalbezug in %s fehlt", guide.room)
		}
		if err := b.publish(ch.ID, guide); err != nil {
			return err
		}
	}
	return nil
}

// Update only this bot's matching guide. Never duplicate it on a retry.
func (b *bot) publish(channel string, g guide) error {
	marker := "RoleplayCity · Lindenbote · " + g.room
	embed := &d.MessageEmbed{Title: g.title, Description: g.body, Color: g.color, Footer: &d.MessageEmbedFooter{Text: marker}}
	messages, err := b.ChannelMessages(channel, 100, "", "", "")
	if err != nil {
		return err
	}
	mentions := &d.MessageAllowedMentions{}
	var msg *d.Message
	for _, m := range messages {
		if m.Author == nil || m.Author.ID != b.app || len(m.Embeds) != 1 {
			continue
		}
		e := m.Embeds[0]
		if e.Footer == nil || e.Footer.Text != marker {
			continue
		}
		msg = m
		if e.Title != g.title || e.Description != g.body || e.Color != g.color {
			log.Println("Aktualisiere", g.room)
			edit := d.NewMessageEdit(channel, m.ID).SetEmbed(embed)
			edit.AllowedMentions = mentions
			msg, err = b.ChannelMessageEditComplex(edit)
			if err != nil {
				return err
			}
		}
		break
	}
	if msg == nil {
		if len(messages) == 100 {
			return fmt.Errorf("Bitte ältere Beiträge in %s prüfen", g.room)
		}
		log.Println("Veröffentliche", g.room)
		msg, err = b.ChannelMessageSendComplex(channel, &d.MessageSend{Embeds: []*d.MessageEmbed{embed}, AllowedMentions: mentions})
		if err != nil {
			return err
		}
	}
	if !msg.Pinned {
		url := "https://discord.com/api/v10/channels/" + channel + "/messages/pins/" + msg.ID
		if _, err := b.RequestWithBucketID("PUT", url, nil, url); err != nil {
			return err
		}
	}
	fmt.Printf("https://discord.com/channels/%s/%s/%s\n", b.guild, channel, msg.ID)
	return nil
}
