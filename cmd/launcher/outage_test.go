package main

import (
	"context"
	"crypto/tls"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"testing"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/fault"
	"github.com/frankhildebrandt/roleplaycity/internal/update"
)

func TestOutageNamesTheCause(t *testing.T) {
	private := func(err error) error { return &url.Error{Op: "Get", URL: "https://test-private/", Err: err} }
	for _, test := range []struct {
		err  error
		want string
	}{
		{access.ErrInterrupted, "S1"},
		{fault.Status(503), "H503"},
		{private(&net.DNSError{Name: "test-private", IsNotFound: true}), "N1"},
		{private(&net.OpError{Op: "dial", Err: errors.New("refused")}), "N1"},
		{private(context.DeadlineExceeded), "N2"},
		{private(io.ErrUnexpectedEOF), "N3"},
		{private(&tls.CertificateVerificationError{Err: errors.New("test-private")}), "N4"},
	} {
		got := outage(fmt.Errorf("test-private: %w", test.err))
		if !strings.Contains(got, "(Fehler "+test.want+")") || strings.Contains(got, "test-private") || strings.ContainsAny(got, "\t\r\n/") {
			t.Errorf("%v: %q", test.err, got)
		}
	}
}

func TestWindowShowsOutage(t *testing.T) {
	configured(t)
	var shown string
	commands := make(chan string, 1)
	commands <- "login"
	close(commands)
	app := controller{
		login:   func(context.Context) (access.Session, error) { return access.Session{Token: "test-private"}, nil },
		install: func(context.Context, update.Options) (string, error) { return "", fault.Status(502) },
	}
	err := app.run(t.Context(), func() (*panel, error) {
		show := func(phase string, _ int, text string) {
			if phase == "error" {
				shown = text
			}
		}
		return &panel{ctx: t.Context(), commands: commands, show: show, close: func() error { return nil }}, nil
	})
	if err != nil || !strings.Contains(shown, "(Fehler H502)") {
		t.Fatalf("%q %v", shown, err)
	}
}

func TestRealRequestFailures(t *testing.T) {
	refused := httptest.NewTLSServer(http.NotFoundHandler())
	refused.Close()
	strange := httptest.NewTLSServer(http.NotFoundHandler())
	defer strange.Close()
	stuck := make(chan struct{})
	slow := httptest.NewTLSServer(http.HandlerFunc(func(http.ResponseWriter, *http.Request) { <-stuck }))
	defer slow.Close()
	defer close(stuck)
	impatient := slow.Client()
	impatient.Timeout = 50 * time.Millisecond
	for want, get := range map[string]func() (*http.Response, error){
		"N1": func() (*http.Response, error) { return refused.Client().Get(refused.URL) },
		"N2": func() (*http.Response, error) { return impatient.Get(slow.URL) },
		"N4": func() (*http.Response, error) { return new(http.Client).Get(strange.URL) },
	} {
		if _, err := get(); err == nil || !strings.Contains(outage(err), "(Fehler "+want+")") {
			t.Errorf("%s: %v", want, err)
		}
	}
}
