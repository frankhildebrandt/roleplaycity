package main

import (
	"os/exec"
	"testing"
	"time"
)

func TestBrowserMayKeepRunning(t *testing.T) {
	cmd := exec.Command("sleep", "30")
	if err := detach(cmd, 50*time.Millisecond); err != nil {
		t.Fatal(err)
	}
	if cmd.Process.Kill() != nil {
		t.Fatal("the browser did not stay open")
	}
	if detach(exec.Command("false"), 10*time.Second) == nil || detach(exec.Command("/missing/browser"), time.Second) == nil {
		t.Fatal("missed a failed browser start")
	}
	if err := detach(exec.Command("true"), 10*time.Second); err != nil {
		t.Fatal(err)
	}
}
