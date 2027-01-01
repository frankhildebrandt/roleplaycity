package update

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/fault"
)

func TestSlowButSteadyDownload(t *testing.T) {
	const stall = 300 * time.Millisecond
	text := strings.Repeat("x", 10)
	pause := make(chan struct{})
	srv := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		for _, c := range []byte(text) {
			w.Write([]byte{c})
			w.(http.Flusher).Flush()
			if strings.HasPrefix(r.URL.Path, "/update/stuck") {
				<-pause
			}
			time.Sleep(stall / 5)
		}
	}))
	defer srv.Close()
	defer close(pause)
	s := newSource(Options{BaseURL: srv.URL, Client: srv.Client()})
	s.stall = stall
	if err := s.download(t.Context(), io.Discard, file("assets/a.glb", text)); err != nil {
		t.Fatalf("slow download: %v", err)
	}
	resp, err := s.get(t.Context(), "stuck")
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	if _, err = io.ReadAll(resp.Body); !errors.Is(err, context.DeadlineExceeded) {
		t.Fatalf("stalled download: %v", err)
	}
}

func TestServerFaultKeepsStatus(t *testing.T) {
	h := host(t)
	h.publish(1, h.script("v1()"))
	h.code[h.opt.Platform+"/manifest.json"] = 503
	var status fault.Status
	if _, err := Install(t.Context(), h.opt); !errors.As(err, &status) || status != 503 {
		t.Fatalf("lost server status: %v", err)
	}
}
