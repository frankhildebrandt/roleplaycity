package main

import (
	"context"
	"os/exec"
	"syscall"

	"golang.org/x/sys/windows"
)

func openBrowser(ctx context.Context, link string) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	address, err := windows.UTF16PtrFromString(link)
	if err != nil {
		return err
	}
	return windows.ShellExecute(0, nil, address, nil, nil, windows.SW_SHOWNORMAL)
}

func noConsole(cmd *exec.Cmd) {
	cmd.SysProcAttr = &syscall.SysProcAttr{CreationFlags: windows.CREATE_NO_WINDOW}
}

// The GUI executable has no console if the window helper itself fails to start.
func showWindowFailure(message string) {
	text, _ := windows.UTF16PtrFromString(message)
	title, _ := windows.UTF16PtrFromString("RoleplayCity")
	windows.MessageBox(0, text, title, windows.MB_ICONERROR|windows.MB_OK)
}
