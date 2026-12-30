package main

import (
	"errors"
	"fmt"
	"log"
	"slices"

	d "github.com/bwmarrin/discordgo"
)

const week = 7 * 24 * 60

// Questions carry their author at the end because an AI agent writes them for the team.
const signature = "\n\n-# Transparenzhinweis: Diese Frage hat Claude als KI-Agent im Auftrag der Serverleitung geschrieben."

type question struct {
	tag, title, body string
}

var openQuestions = []question{
	{"Grafik", "Leuchten Lampen auf deinem HDR-Bildschirm richtig?",
		"Lampen, Sonne und Glanzlichter können auf HDR-Bildschirmen heller leuchten als das Weiß der Menüs. Ob das auf euren Bildschirmen gut aussieht, können wir nicht selbst beurteilen. Unter Windows ist es noch ganz ungetestet.\n\n" +
			"**So probierst du es aus**\n" +
			"1. Unter Windows: Schalte in den Anzeigeeinstellungen HDR ein und starte das Spiel danach.\n" +
			"2. Stelle unter **O → Licht** den **Bildaufbau** auf **HDR** und **Lichter heller als Weiß** auf **Ein**.\n" +
			"3. Schau dir abends Laternen und Leuchtschilder an, tagsüber die Sonne auf dem Wasser. Schalte die Option dabei ein paarmal um.\n\n" +
			"**Das möchten wir wissen**\n" +
			"• Leuchten Lampen heller, ohne zu blenden oder auszufransen?\n" +
			"• Bleiben Menüs, Schrift und Hauswände so hell wie vorher?\n" +
			"• Steht dort „Kein HDR-Display“, obwohl HDR eingeschaltet ist?\n\n" +
			"Schreib bitte Betriebssystem, Bildschirm und Grafikkarte dazu. Bildschirmfotos zeigen den Unterschied nicht, eine kurze Beschreibung hilft mehr."},
	{"Leistung", "Wie flüssig läuft Lindenholm auf deinem Windows-PC?",
		"Wir messen die Grafik bisher auf einem Mac. Deshalb wissen wir nicht, ob die Grafikprofile auch zu euren Windows-PCs passen.\n\n" +
			"**So misst du**\n" +
			"1. Stell dich draußen an den Lindenkai und schau in Richtung Stadt.\n" +
			"2. Stelle unter **O → Grafik** die **Bildrate** auf **Unbegrenzt**. Oben im Menü stehen die FPS.\n" +
			"3. Lies den Wert mit den Profilen **Mittel** und **Hoch** ab. Warte nach dem Umschalten kurz, bis er ruhig steht.\n\n" +
			"**Das möchten wir wissen**\n" +
			"• Grafikkarte, Auflösung und die beiden FPS-Werte\n" +
			"• Ruckelt es an bestimmten Orten oder bei bestimmtem Wetter?\n" +
			"• Flackert etwas, oder fehlen Teile im Bild?\n\n" +
			"Stell die Bildrate danach wieder auf deinen gewohnten Wert."},
}

// Post each open question once. Known titles stay untouched, so answers and links survive a retry.
func (b *bot) askPlayers() error {
	forum := b.channels[feedback]
	asked, err := b.askedTitles(forum.ID)
	if err != nil {
		return err
	}
	for _, q := range openQuestions {
		if slices.Contains(asked, q.title) {
			continue
		}
		if err := b.ask(forum, q); err != nil {
			return fmt.Errorf("%s: %w", q.title, err)
		}
	}
	return nil
}

// Discord lists active threads per guild and archived ones per channel.
func (b *bot) askedTitles(forum string) ([]string, error) {
	active, err := b.GuildThreadsActive(b.guild)
	if err != nil {
		return nil, err
	}
	archived, err := b.ThreadsArchived(forum, nil, 100)
	if err != nil {
		return nil, err
	}
	if archived.HasMore {
		return nil, errors.New("Bitte ältere Fragen im Forum prüfen")
	}
	titles := []string{}
	for _, thread := range append(active.Threads, archived.Threads...) {
		if thread.ParentID == forum && thread.OwnerID == b.app {
			titles = append(titles, thread.Name)
		}
	}
	return titles, nil
}

func (b *bot) ask(forum *d.Channel, q question) error {
	i := slices.IndexFunc(forum.AvailableTags, func(t d.ForumTag) bool { return t.Name == q.tag })
	if i < 0 {
		return errors.New("Thema fehlt im Forum")
	}
	thread, err := b.ForumThreadStartComplex(forum.ID,
		&d.ThreadStart{Name: q.title, AutoArchiveDuration: week, AppliedTags: []string{forum.AvailableTags[i].ID}},
		&d.MessageSend{Content: q.body + signature, AllowedMentions: &d.MessageAllowedMentions{}})
	if err != nil {
		return err
	}
	log.Println("Frage gestellt", q.title)
	fmt.Printf("https://discord.com/channels/%s/%s\n", b.guild, thread.ID)
	return nil
}
