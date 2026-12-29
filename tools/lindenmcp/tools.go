package main

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/modelcontextprotocol/go-sdk/mcp"
)

type empty struct{}
type packageInput struct {
	ID string `json:"id" jsonschema:"Kennung eines lokalen Lua-Pakets wie tiedje"`
}
type previewInput struct {
	ID string `json:"id" jsonschema:"Kennung eines vertrauenswürdigen Pakets unter packages/"`
	At string `json:"at,omitempty" jsonschema:"file für den gespeicherten Standort oder ahead, feet, aim zur lokalen Probe"`
}
type saveInput struct {
	ID     string `json:"id"`
	Before string `json:"before" jsonschema:"Bisheriger Inhalt von place.lua aus linden_check"`
}

func add[Args any](s *mcp.Server, name, description string, readOnly bool, handler func(context.Context, Args) (string, error)) {
	tools := &mcp.ToolAnnotations{ReadOnlyHint: readOnly, OpenWorldHint: new(false)}
	if !readOnly {
		tools.DestructiveHint = new(name == "linden_save_location" || name == "linden_lua_save_location")
	}
	mcp.AddTool(s, &mcp.Tool{Name: name, Description: description, Annotations: tools},
		func(ctx context.Context, req *mcp.CallToolRequest, in Args) (*mcp.CallToolResult, any, error) {
			value, err := handler(ctx, in)
			if err != nil {
				return nil, nil, err
			}
			return &mcp.CallToolResult{Content: []mcp.Content{&mcp.TextContent{Text: value}}}, nil, nil
		})
}

func (w workshop) server() *mcp.Server {
	s := mcp.NewServer(&mcp.Implementation{Name: "lindenholm", Version: "1.1.0"}, nil)
	add(s, "linden_status", "Liest im lokalen Spiel Figur, Kameraziel, Spielzeit und aktive Pakete. F5 → Lua → MCP verbinden.", true,
		func(ctx context.Context, _ empty) (string, error) { return w.send(ctx, "status") })
	mcp.AddTool(s, &mcp.Tool{
		Name: "linden_screenshot", Description: "Gibt das aktuelle Spielbild einschließlich HUD als PNG zurück.",
		Annotations: &mcp.ToolAnnotations{ReadOnlyHint: true, OpenWorldHint: new(false)},
	}, w.screenshot)
	add(s, "linden_list", "Listet die eincheckbaren Pakete im lokalen Projekt auf.", true, w.list)
	add(s, "linden_check", "Prüft ein vertrautes lokales Lua-Paket in einem eigenen Prozess. Liefert den bisherigen Standort und die geprüften Inhalte.", true, w.check)
	add(s, "linden_preview", "Prüft das lokale Lua-Paket und zeigt es nur auf diesem Client an. Überschreibt die lokale Vorschau. Die Freigabe erfolgt ausschließlich im Spiel.", false, w.preview)
	add(s, "linden_save_location", "Schreibt nur den im Spiel getesteten Standort in die lokale place.lua für Git. Ändert keinen Server.", false, w.save)
	add(s, "linden_preview_stop", "Testet das Entfernen eines aktiven Serverpakets nur in der lokalen Vorschau.", false,
		func(ctx context.Context, p packageInput) (string, error) {
			if !validID.MatchString(p.ID) {
				return "", fmt.Errorf("Ungültige Kennung")
			}
			return w.send(ctx, "drop\n"+p.ID)
		})
	add(s, "linden_reset", "Verwirft die lokale Vorschau und zeigt wieder den aktuellen Serverstand.", false,
		func(ctx context.Context, _ empty) (string, error) { return w.send(ctx, "reset") })
	w.registerLab(s)
	return s
}

func (w workshop) list(_ context.Context, _ empty) (string, error) {
	entries, err := os.ReadDir(filepath.Join(w.root, "packages"))
	if err != nil {
		return "", err
	}
	var lines []string
	for _, e := range entries {
		if e.IsDir() && validID.MatchString(e.Name()) {
			var available []string
			for _, name := range []string{"main.lua", "place.lua", "labor.lua"} {
				info, err := os.Lstat(filepath.Join(w.root, "packages", e.Name(), name))
				if err == nil && info.Mode().IsRegular() {
					available = append(available, name)
				}
			}
			lines = append(lines, fmt.Sprintf("packages/%s/  %s", e.Name(), strings.Join(available, " · ")))
		}
	}
	return strings.Join(lines, "\n"), nil
}

func (w workshop) check(ctx context.Context, in packageInput) (string, error) {
	code, err := w.compile(ctx, in.ID)
	if err != nil {
		return "", err
	}
	loc, err := os.ReadFile(filepath.Join(w.root, "packages", in.ID, "place.lua"))
	if err != nil {
		return "", err
	}
	return "place.lua\n" + strings.TrimSpace(string(loc)) + "\n\n" + code, nil
}
