package main

import (
	"bufio"
	"context"
	"fmt"
	"io"
	"os/exec"
	"sync"
	"time"
)

type panel struct {
	ctx      context.Context
	commands <-chan string
	show     display
	close    func() error
}

// Each window owns its pipes and cancellation. An old window cannot send commands to its successor.
func openPanel(parent context.Context, cmd *exec.Cmd) (*panel, error) {
	input, err := cmd.StdinPipe()
	if err != nil {
		return nil, err
	}
	output, err := cmd.StdoutPipe()
	if err != nil {
		input.Close()
		return nil, err
	}
	if err := cmd.Start(); err != nil {
		return nil, err
	}

	ctx, cancel := context.WithCancel(parent)
	commands := make(chan string)
	finished := make(chan struct{})
	go func() {
		defer close(finished)
		defer cancel()
		readCommands(ctx, output, commands)
	}()
	show := func(phase string, percent int, message string) {
		if ctx.Err() != nil {
			return
		}
		if _, err := fmt.Fprintf(input, "%s\t%d\t%s\n", phase, percent, message); err != nil {
			cancel()
		}
	}
	stop := sync.OnceValue(func() error {
		timeout := time.AfterFunc(2*time.Second, func() { cmd.Process.Kill() })
		defer timeout.Stop()
		show("exit", 0, "")
		cancel()
		input.Close()
		<-finished
		err := cmd.Wait()
		if parent.Err() != nil {
			return nil
		}
		return err
	})
	return &panel{ctx: ctx, commands: commands, show: show, close: stop}, nil
}

// Only accept the action currently offered by the window.
func (ui *panel) accept(next string) bool {
	for {
		select {
		case <-ui.ctx.Done():
			return false
		case command, ok := <-ui.commands:
			if !ok {
				return false
			}
			if command == next {
				return true
			}
		}
	}
}

// Deliver each click before reading a possible quit or EOF in the same pipe buffer.
func readCommands(ctx context.Context, output io.Reader, commands chan<- string) {
	scanner := bufio.NewScanner(output)
	for scanner.Scan() {
		action := scanner.Text()
		switch action {
		case "login", "play", "retry":
			select {
			case commands <- action:
			case <-ctx.Done():
				return
			}
		default:
			return
		}
	}
}
