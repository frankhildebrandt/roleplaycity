package main

import (
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

func TestSlowLineFinishesDownload(t *testing.T) {
	const size = 48 << 20
	blob := filepath.Join(t.TempDir(), "blob")
	if err := os.WriteFile(blob, make([]byte, size), 0600); err != nil {
		t.Fatal(err)
	}
	server := httptest.NewUnstartedServer(updates(&release.Catalog{Blobs: map[string]string{"slow": blob}}))
	server.Config.WriteTimeout = 300 * time.Millisecond
	server.Start()
	defer server.Close()
	resp, err := http.Get(server.URL + "/update/blobs/slow")
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	var got int64
	for err == nil {
		var n int64
		n, err = io.CopyN(io.Discard, resp.Body, 2<<20)
		got += n
		time.Sleep(40 * time.Millisecond)
	}
	if err != io.EOF || got != size {
		t.Fatalf("download ended after %d of %d bytes: %v", got, size, err)
	}
}
