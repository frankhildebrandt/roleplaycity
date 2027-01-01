package main

import (
	"embed"
	"fmt"
	"html/template"
	"net/http"
	"path/filepath"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

//go:embed web/*
var pages embed.FS

var page = template.Must(template.New("site").Funcs(template.FuncMap{
	"mb": func(size int64) string { return fmt.Sprintf("%.1f MB", float64(size)/1e6) },
}).ParseFS(pages, "web/*.html"))

func website(mux *http.ServeMux, c *release.Catalog) {
	for path, file := range map[string]string{"/{$}": "index.html", "/privacy": "privacy.html", "/terms": "terms.html"} {
		mux.HandleFunc("GET "+path, func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			w.Header().Set("Cache-Control", "no-cache")
			page.ExecuteTemplate(w, file, c.Info)
		})
	}
	mux.HandleFunc("GET /changelog", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		w.Header().Set("Cache-Control", "no-cache")
		w.Header().Set("X-RoleplayCity-Revision", c.Revision)
		http.ServeFileFS(w, r, pages, "web/neu.md")
	})
	mux.HandleFunc("GET /style.css", func(w http.ResponseWriter, r *http.Request) { http.ServeFileFS(w, r, pages, "web/style.css") })
	for path, file := range map[string]string{"icon.png": "assets/roleplaycity.png", "lindenkai.jpg": "assets/launcher/lindenkai.jpg", "license.txt": "LICENSE"} {
		mux.HandleFunc("GET /"+path, func(w http.ResponseWriter, r *http.Request) {
			http.ServeFile(w, r, filepath.Join(c.Root, "world", file))
		})
	}
	for _, target := range release.Targets {
		filename := "RoleplayCity-" + target + ".zip"
		mux.HandleFunc("GET /downloads/"+filename, func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "application/zip")
			w.Header().Set("Content-Disposition", "attachment; filename="+filename)
			w.Header().Set("Cache-Control", "no-cache")
			http.ServeFile(patient(w), r, filepath.Join(c.Root, "downloads", target+".zip"))
		})
		mux.HandleFunc("GET /downloads/"+filename+".sha256", func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "text/plain; charset=utf-8")
			w.Header().Set("Cache-Control", "no-cache")
			fmt.Fprintf(w, "%s  %s\n", c.Downloads[target].SHA256, filename)
		})
	}
}
