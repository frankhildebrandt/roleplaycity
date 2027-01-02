// Command lindenbote manages the configured Discord guild independently of the game.
package main

import (
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"time"

	d "github.com/bwmarrin/discordgo"
)

type bot struct {
	*d.Session
	app, guild string
	channels   map[string]*d.Channel
	roles      map[string]string
}

func main() {
	if len(os.Args) != 2 {
		log.Fatal("Aufruf: lindenbote setup | support | feedback | posts | changelog | serve | check-pictures | whitelist | check-whitelist | logs | check-logs")
	}
	if err := run(os.Args[1]); err != nil {
		var api *d.RESTError
		if errors.As(err, &api) && api.Response != nil {
			code := 0
			if api.Message != nil {
				code = api.Message.Code
			}
			log.Fatalf("Discord HTTP %d (Code %d)", api.Response.StatusCode, code)
		}
		log.Fatal(err)
	}
}

func run(action string) error {
	app, guild := os.Getenv("RPC_DISCORD_APP"), os.Getenv("RPC_DISCORD_GUILD")
	id := regexp.MustCompile("^[0-9]{17,20}$")
	if !id.MatchString(app) || !id.MatchString(guild) {
		return errors.New("Discord-IDs fehlen")
	}
	root := os.Getenv("CREDENTIALS_DIRECTORY")
	if !filepath.IsAbs(root) {
		return errors.New("Zugriff auf Dienstschlüssel fehlt")
	}
	secret, err := os.ReadFile(filepath.Join(root, "lindenbote"))
	if err != nil {
		return err
	}
	d.APIVersion = "10"
	s, err := d.New("Bot " + strings.TrimSpace(string(secret)))
	if err != nil {
		return errors.New("Bot konnte nicht initialisiert werden")
	}
	s.Client = &http.Client{Timeout: 15 * time.Second, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
	s.Identify.Intents = d.IntentsGuilds
	s.StateEnabled = false
	me, err := s.User("@me")
	if err != nil {
		return err
	}
	if me.ID != app || !me.Bot {
		return errors.New("Falsche Discord-Anwendung")
	}
	b := bot{s, app, guild, make(map[string]*d.Channel), make(map[string]string)}
	g, err := s.Guild(guild)
	if err != nil {
		return err
	}
	if g.ID != guild || g.RulesChannelID == "" || g.PublicUpdatesChannelID == "" {
		return errors.New("Ziel ist kein eingerichteter Community-Server")
	}
	if action == "setup" || action == "support" {
		return b.setup(g, action == "support")
	}
	if action == "logs" {
		return b.setupLogs(g)
	}
	channels, err := s.GuildChannels(guild)
	if err != nil {
		return err
	}
	for _, ch := range channels {
		if _, ok := b.channels[ch.Name]; ok {
			return fmt.Errorf("Kanalname mehrfach vorhanden: %s", ch.Name)
		}
		b.channels[ch.Name] = ch
	}
	switch action {
	case "feedback":
		return b.feedback(g, channels)
	case "posts":
		return b.postGuides()
	case "changelog":
		build, err := activeBuild(b.Client)
		if err != nil {
			return err
		}
		return b.changelog(build)
	case "check-pictures":
		return b.checkPictures()
	case "whitelist":
		id, err := b.createWhitelist()
		if err != nil {
			return err
		}
		fmt.Println("RPC_DISCORD_WHITELIST_ROLE=" + id)
		return nil
	case "check-whitelist":
		return b.checkWhitelist()
	case "check-logs":
		return b.checkLogs(g)
	case "serve":
		return b.serve()
	default:
		return errors.New("Unbekannter Befehl")
	}
}
