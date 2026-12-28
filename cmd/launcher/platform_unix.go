//go:build !windows

package main

import (
	"context"
	"os/exec"
	"runtime"
)

func openBrowser(ctx context.Context, link string) error {
	return exec.CommandContext(ctx, "/usr/bin/open", link).Run()
}

func noConsole(*exec.Cmd) {}

// Finder launches the controller without a visible terminal.
func showWindowFailure(message string) {
	if runtime.GOOS != "darwin" {
		return
	}
	const alert = `on run argv
		display alert "RoleplayCity" message (item 1 of argv) as critical
	end run`
	_ = exec.Command("/usr/bin/osascript", "-e", alert, message).Run()
}
