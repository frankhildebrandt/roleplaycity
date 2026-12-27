package main

import (
	"context"
	"errors"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

type display func(phase string, percent int, message string)

type controller struct {
	login   func(context.Context) (access.Session, error)
	install func(context.Context, update.Options) (string, error)
	play    func(context.Context, access.Session, string) error
}

// Accept only the action currently offered by the window. A retry preserves the user's request to play.
func (app controller) run(ctx context.Context, commands <-chan string, show display) {
	var session access.Session
	var joining bool
	next := "login"
	show("login", 0, "Für den Zugang brauchst du die Mitgliedschaft auf dem Discord-Server von RoleplayCity.")
	for {
		select {
		case <-ctx.Done():
			return
		case command, ok := <-commands:
			if !ok || ctx.Err() != nil {
				return
			}
			if command != next {
				continue
			}
			joining = joining || command == "play"
		}
		options, err := settings(baseURL, publicKey)
		if err == nil && session.Token == "" {
			show("auth", 0, "Bestätige die Anmeldung im Browser und kehre dann hierher zurück.")
			session, err = app.login(ctx)
			if err != nil {
				next = "login"
				session = access.Session{}
				show("login", 0, notice(err, "Die Discord-Anmeldung wurde nicht abgeschlossen. Bitte versuche es erneut."))
				continue
			}
		}
		if err == nil {
			err = app.prepare(ctx, session, options, joining, show)
		}
		if ctx.Err() != nil {
			return
		}
		switch {
		case errors.Is(err, access.ErrMembership), errors.Is(err, access.ErrUnauthorized), errors.Is(err, update.ErrUnauthorized):
			session = access.Session{}
			joining = false
			next = "login"
			show("login", 0, notice(err, ""))
		case err != nil:
			next = "retry"
			show("error", 0, notice(err, "Lindenholm ist gerade nicht erreichbar. Bitte prüfe deine Verbindung."))
		default:
			joining = false
			next = "play"
			show("ready", 100, "Die Spieldaten sind aktuell. Viel Spaß auf der Insel!")
		}
	}
}

// Revalidate the server release both after sign-in and immediately before every launch.
func (app controller) prepare(ctx context.Context, session access.Session, opt update.Options, joining bool, show display) error {
	show("download", 0, "Spieldateien werden geprüft …")
	opt.Token = session.Token
	opt.Progress = progress(show)
	dir, err := app.install(ctx, opt)
	if err != nil || !joining {
		return err
	}
	if err := ctx.Err(); err != nil {
		return err
	}
	show("playing", 100, "Du kannst den Launcher während des Spiels minimieren.")
	return app.play(ctx, session, dir)
}

// Only curated text crosses the UI pipe, never a URL, a local path or a raw service error.
func notice(err error, fallback string) string {
	switch {
	case errors.Is(err, errConfig):
		return "Diesem Launcher fehlt die richtige Konfiguration. Lade das aktuelle Paket erneut herunter."
	case errors.Is(err, access.ErrMembership):
		return access.ErrMembership.Error()
	case errors.Is(err, access.ErrUnauthorized), errors.Is(err, update.ErrUnauthorized):
		return access.ErrUnauthorized.Error()
	case errors.Is(err, access.ErrConnected):
		return "Du bist schon verbunden. Beende zuerst die andere Spielsitzung."
	case errors.Is(err, update.ErrDowngrade):
		return "Der Server bietet eine ältere oder widersprüchliche Spielversion an. Bitte warte auf ein Update."
	case errors.Is(err, update.ErrIntegrity):
		return "Die Spieldateien konnten nicht verifiziert werden. Der Start wurde abgebrochen."
	case errors.Is(err, update.ErrCache):
		return "Prüfe, ob genug Speicherplatz frei ist und du in deinen Spielordner schreiben darfst."
	case errors.Is(err, errGame):
		return "Das Spiel wurde unerwartet beendet. Prüfe, ob dein System OpenGL 3.3 unterstützt."
	default:
		return fallback
	}
}
