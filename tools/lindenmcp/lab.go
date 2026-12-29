package main

import (
	"context"
	"errors"
	"fmt"
	"path/filepath"
	"regexp"
	"strings"

	"github.com/modelcontextprotocol/go-sdk/mcp"
)

type scriptInput struct {
	ID      string `json:"id" jsonschema:"Vertrauenswürdige lokale Quelle packages/<id>/labor.lua"`
	At      string `json:"at,omitempty" jsonschema:"keep behält den letzten Standort desselben Skripts. Sonst ahead, feet, aim oder file für place.lua."`
	Restart bool   `json:"restart,omitempty" jsonschema:"Spielzeit der Probe und lokalen Zustand neu beginnen"`
}
type eventInput struct {
	Name  string `json:"name" jsonschema:"Ereignis aus dem aktiven Skript, etwa use"`
	Value string `json:"value,omitempty" jsonschema:"Optionaler Text für das Ereignis"`
}
type nearbyInput struct {
	Radius int `json:"radius,omitempty" jsonschema:"Suchradius von 1 bis 128 Metern im lokalen Spiel"`
}
type modelInput struct {
	ID string `json:"id" jsonschema:"Importierte Kennung unter assets/objects mit model.glb und manifest.lua"`
}

var validModel = regexp.MustCompile("^[a-z][a-z0-9_]{0,95}$")
var validEvent = regexp.MustCompile("^[a-z][a-z0-9_]{0,31}$")

func (w workshop) registerLab(s *mcp.Server) {
	add(s, "linden_map_reload", "Lädt die Lua-Karte und statische 3D-Modelle im laufenden Solo-Labor neu. Behält Standort und Blickrichtung. Setzt die lokale Simulation zurück.", false,
		func(ctx context.Context, _ empty) (string, error) { return w.send(ctx, "lab map") })
	add(s, "linden_lua_reload", "Lokales Lua-Labor. Lädt das Verhalten einer Projektdatei ohne Spielneustart. Im Solo-Labor M, sonst M und L. Keine Serveränderung.", false, w.reload)
	add(s, "linden_lua_event", "Testet ein Ereignis im aktiven lokalen Lua-Verhalten. Keine Serveränderung.", false, w.event)
	add(s, "linden_model_reload", "Lädt ein importiertes statisches GLB mit allen Detailstufen im lokalen Lua-Labor neu. Ohne Skript als einzelne Modellprobe.", false, w.model)
	add(s, "linden_nearby", "Listet unverwechselbare Objektverweise für die lokale Probe, sortiert nach Entfernung. Bis zu 32 Treffer.", true, w.nearby)
	add(s, "linden_lua_save_location", "Übernimmt den im Labor gesehenen Standort in die lokale place.lua für Git, wenn Skript und Zieldatei unverändert sind.", false, w.saveLab)
}

func (w workshop) reload(ctx context.Context, p scriptInput) (string, error) {
	if !validID.MatchString(p.ID) {
		return "", errors.New("Ungültige Kennung")
	}
	if p.At == "" {
		p.At = "keep"
	}
	switch p.At {
	case "keep", "ahead", "aim", "feet", "file":
	default:
		return "", errors.New("Unbekannter Standort")
	}
	reset := "0"
	if p.Restart {
		reset = "1"
	}
	source := filepath.Join("packages", p.ID)
	names := []string{"labor.lua"}
	if p.At == "file" {
		names = append(names, "place.lua")
	}
	answer, err := w.exchange(ctx, "lab load "+p.ID+" "+p.At+" "+reset, w.snapshot(source, names...))
	if err != nil {
		return "", err
	}
	if before, err := w.readSource(filepath.Join(source, "place.lua"), 32768); err == nil {
		answer += "\nplace.lua · bisher\n" + string(before)
	}
	return answer, nil
}

func (w workshop) model(ctx context.Context, p modelInput) (string, error) {
	if !validModel.MatchString(p.ID) {
		return "", errors.New("Ungültige Modellkennung")
	}
	return w.exchange(ctx, "lab model "+p.ID, w.snapshot(filepath.Join("assets", "objects", p.ID), "manifest.lua", "model.glb"))
}

func (w workshop) event(ctx context.Context, p eventInput) (string, error) {
	if !validEvent.MatchString(p.Name) || len(p.Value) > 256 || strings.IndexFunc(p.Value, func(r rune) bool { return r < 32 || r == 127 }) >= 0 {
		return "", errors.New("Ereignis prüfen")
	}
	return w.send(ctx, "lab event "+p.Name+" "+p.Value)
}

func (w workshop) nearby(ctx context.Context, p nearbyInput) (string, error) {
	if p.Radius == 0 {
		p.Radius = 24
	}
	if p.Radius < 1 || p.Radius > 128 {
		return "", errors.New("Umkreis von 1 bis 128 Metern wählen")
	}
	return w.send(ctx, fmt.Sprintf("lab near %d", p.Radius))
}

func (w workshop) saveLab(ctx context.Context, p saveInput) (string, error) {
	if !validID.MatchString(p.ID) {
		return "", errors.New("Ungültige Kennung")
	}
	dir := filepath.Join("packages", p.ID)
	where, err := w.exchange(ctx, "lab save "+p.ID, w.snapshot(dir, "labor.lua"))
	if err != nil {
		return "", err
	}
	if _, err = w.readSource(filepath.Join(dir, "place.lua"), 32768); err != nil {
		return "", err
	}
	return savePoint(filepath.Join(w.root, dir), p, where)
}
