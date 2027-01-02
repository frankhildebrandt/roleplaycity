package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"os"
	"os/signal"
	"sync"
	"syscall"

	d "github.com/bwmarrin/discordgo"
)

// Only private, fixed replies are available over Discord. Configuration stays on the host.
func (b *bot) serve() error {
	for _, name := range []string{"einstieg", "hilfe", "ideen", "changelog"} {
		if b.channels[name] == nil {
			return fmt.Errorf("Kanal %s fehlt", name)
		}
	}
	ref := func(name string) string { return "<#" + b.channels[name].ID + ">" }
	answers := map[string]string{
		"insel": "Zum Spiel geht es über " + ref("einstieg") + ". Hilfe findest du in " + ref("hilfe") + " und alle Neuerungen in " + ref("changelog") + ".",
		"idee":  "Eröffne in " + ref("ideen") + " einen Beitrag pro Idee. Beschreibe eine Szene, was dafür fehlt und wer dabei mitspielen könnte. Den Status setzt das Team direkt am Vorschlag.",
	}
	commands := []d.ApplicationCommand{{Name: "insel", Description: "Einstieg, Hilfe und Changelog für Lindenholm finden"}, {Name: "idee", Description: "Eine eigene Idee für Lindenholm vorschlagen"}}
	for _, command := range commands {
		if _, err := b.ApplicationCommandCreate(b.app, b.guild, &command); err != nil {
			return err
		}
	}
	b.AddHandler(func(s *d.Session, r *d.Ready) {
		if err := s.UpdateGameStatus(0, "Lindenholm · /insel"); err != nil {
			log.Print("Status zurzeit nicht verfügbar")
		}
		log.Print("Lindenbote ist bereit")
	})
	b.AddHandler(func(s *d.Session, i *d.InteractionCreate) {
		if i.GuildID != b.guild || i.Type != d.InteractionApplicationCommand {
			return
		}
		text, ok := answers[i.ApplicationCommandData().Name]
		if !ok {
			return
		}
		err := s.InteractionRespond(i.Interaction, &d.InteractionResponse{
			Type: d.InteractionResponseChannelMessageWithSource,
			Data: &d.InteractionResponseData{Content: text, Flags: d.MessageFlagsEphemeral, AllowedMentions: &d.MessageAllowedMentions{}},
		})
		if err != nil {
			log.Print("Antwort konnte nicht übermittelt werden")
		}
	})
	keep, err := retention()
	if err != nil {
		return err
	}
	if err := b.Open(); err != nil {
		return errors.New("Gateway-Verbindung fehlgeschlagen")
	}
	defer b.Close()
	book := newLogbook(b)
	ctx, cancel := context.WithCancel(context.Background())
	var logging sync.WaitGroup
	logging.Go(func() { book.run(ctx, keep) })
	defer logging.Wait()
	defer cancel()
	closeSockets, err := b.listen(book)
	if err != nil {
		return err
	}
	defer closeSockets()
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGTERM, os.Interrupt)
	if os.Getenv("RPC_RELEASE_ACTIVE") == "1" {
		return b.followReleases(stop)
	}
	<-stop
	return nil
}
