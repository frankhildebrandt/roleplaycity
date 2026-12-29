package main

import (
	"bytes"
	"context"
	"errors"
	"image/png"
	"io"
	"os"
	"path/filepath"

	"github.com/modelcontextprotocol/go-sdk/mcp"
)

// Keep pixels out of the text mailbox. Only this call can choose the destination.
func (w workshop) screenshot(ctx context.Context, _ *mcp.CallToolRequest, _ empty) (*mcp.CallToolResult, any, error) {
	id := randomID()
	dir := filepath.Join(w.dir, "shot-"+id)
	if err := os.MkdirAll(w.dir, 0700); err != nil {
		return nil, nil, err
	}
	if err := os.Mkdir(dir, 0700); err != nil {
		return nil, nil, err
	}
	defer os.Remove(dir)
	path := filepath.Join(dir, "frame.png")
	defer os.Remove(path)
	if _, err := w.request(ctx, id, "screenshot"); err != nil {
		return nil, nil, err
	}
	f, err := os.Open(path)
	if err != nil {
		return nil, nil, err
	}
	defer f.Close()
	const limit = 64 << 20
	data, err := io.ReadAll(io.LimitReader(f, limit+1))
	if err != nil {
		return nil, nil, err
	}
	if _, err := png.DecodeConfig(bytes.NewReader(data)); err != nil || len(data) > limit {
		return nil, nil, errors.New("Ungültiges Spielbild oder PNG größer als 64 MiB")
	}
	image := &mcp.ImageContent{MIMEType: "image/png", Data: data}
	return &mcp.CallToolResult{Content: []mcp.Content{image}}, nil, nil
}
