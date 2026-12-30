package main

import (
	"context"
	"os/exec"
	"syscall"
	"time"
)

// On some desktops xdg-open becomes the browser and only returns once it is closed.
func openBrowser(ctx context.Context, link string) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	return detach(exec.Command("xdg-open", link), 3*time.Second)
}

// Report an early failure, but let a program that keeps running outlive the launcher.
func detach(cmd *exec.Cmd, grace time.Duration) error {
	cmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := cmd.Start(); err != nil {
		return err
	}
	finished := make(chan error, 1)
	go func() { finished <- cmd.Wait() }()
	select {
	case err := <-finished:
		return err
	case <-time.After(grace):
		return nil
	}
}

func noConsole(*exec.Cmd) {}

// File managers and application menus start the controller without a visible terminal.
func showWindowFailure(message string) {
	_ = exec.Command("notify-send", "--app-name=RoleplayCity", "--urgency=critical", "RoleplayCity", message).Run()
}
