//go:build !windows

package main

import (
	"context"
	"os/exec"
)

func openBrowser(ctx context.Context, link string) error {
	return exec.CommandContext(ctx, "/usr/bin/open", link).Run()
}

func noConsole(*exec.Cmd) {}
