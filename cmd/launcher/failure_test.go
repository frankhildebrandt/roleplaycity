package main

import (
	"errors"
	"fmt"
	"io/fs"
	"os"
	"os/exec"
	"strings"
	"testing"
)

func TestClientFailurePeer(t *testing.T) {
	if value := os.Getenv("RPC_TEST_DIAGNOSTIC"); value != "" {
		fmt.Fprintln(os.Stderr, strings.Repeat("ignored warning\n", 5000))
		fmt.Fprintln(os.Stderr, value)
		os.Exit(1)
	}
}

func TestClientDiagnostics(t *testing.T) {
	for _, test := range []struct{ log, want string }{
		{"SDL3 vulkan failed to create GPU device: unsupported", "Vulkan-Grafikgerät"},
		{"[sol2] An exception occurred: SDL3 metal failed to create window: startup failed\r\nstack traceback:\r\n", "Metal-Spielfenster"},
		{"SDL3 vulkan failed to create window: failed to load vulkan-1.dll", "vulkan-1.dll"},
		{"SDL3 vulkan failed to submit frame: VK_ERROR_DEVICE_LOST", "VK_ERROR_DEVICE_LOST"},
		{"SDL3 vulkan failed to create GPU device: vulkan-1.dll VK_ERROR_INCOMPATIBLE_DRIVER", "VK_ERROR_INCOMPATIBLE_DRIVER"},
		{"SDL3 vulkan failed to allocate texture: VK_ERROR_OUT_OF_DEVICE_MEMORY", "VK_ERROR_OUT_OF_DEVICE_MEMORY"},
		{"SDL3 vulkan failed to claim window: test", "Bildausgabe im Spielfenster"},
		{"SDL3 metal failed to initialize SDL video: missing", "Videoausgabe"},
		{"Run RoleplayCity from the project directory containing engine/main.lua", "Startdatei"},
		{"Cannot open UDP endpoint on 127.0.0.1:8000", "Netzwerkzugang"},
		{"engine/main.lua:23: invalid\nstack traceback:\n", "Spielskripte"},
		{"shaders/gpu/example.spv: stale or corrupt shader", "Grafikprogramm"},
		{"unexpected failure", "Exit-Code 1"},
	} {
		t.Run(test.want, func(t *testing.T) {
			cmd := exec.CommandContext(t.Context(), os.Args[0], "-test.run=^TestClientFailurePeer$")
			cmd.Env = append(os.Environ(), "RPC_TEST_DIAGNOSTIC="+test.log+" /Users/test-private/secret\nhttps://test-private/")
			started := false
			err := runGame(cmd, func() { started = true })
			got := notice(err, "")
			if !started || !errors.Is(err, errGame) || !strings.Contains(got, test.want) ||
				strings.ContainsAny(got, "\t\r\n/") || strings.Contains(got, "test-private") || strings.Contains(got, "OpenGL") {
				t.Fatalf("unexpected notice %q (%v)", got, err)
			}
		})
	}
}

func TestLauncherErrors(t *testing.T) {
	for _, test := range []struct {
		err  error
		want string
	}{
		{fs.ErrNotExist, "roleplaycity-ui"},
		{fs.ErrPermission, "verweigert"},
		{errConfig, "Konfiguration"},
		{errors.New("test-private"), "Launcher-Fenster"},
	} {
		got := windowFailure(fmt.Errorf("test-private: %w", test.err))
		if !strings.Contains(got, test.want) || strings.Contains(got, "test-private") {
			t.Fatal(got)
		}
	}
}

func TestNoDriverGuess(t *testing.T) {
	for _, test := range []struct {
		err  error
		want string
	}{
		{errGame, "unerwartet"},
		{startFailure(fs.ErrNotExist), "fehlt"},
		{startFailure(fs.ErrPermission), "Ausführungsrechte"},
		{startFailure(errors.New("test-private")), "nicht starten"},
	} {
		got := notice(fmt.Errorf("test-private: %w", test.err), "")
		if !strings.Contains(got, test.want) || strings.Contains(got, "test-private") || strings.Contains(got, "Grafik") {
			t.Fatal(got)
		}
	}
}

func TestBoundedDiagnostics(t *testing.T) {
	var tail stderrTail
	for _, data := range []string{strings.Repeat("a", 30000), strings.Repeat("b", 15000), "\nSDL3 vul", "kan failed to create GPU device: unsupported"} {
		if n, err := tail.Write([]byte(data)); err != nil || n != len(data) || len(tail) > 16<<10 {
			t.Fatal(n, err, len(tail))
		}
	}
	if !strings.Contains(diagnosis(string(tail)), "Vulkan-Grafikgerät") {
		t.Fatal("diagnostic was truncated")
	}
}

func TestWindowsFailures(t *testing.T) {
	if !strings.Contains(windowsFailure(0xc0000135), "DLL") || !strings.Contains(windowsFailure(0xc0000005), "Speicherzugriff") {
		t.Fatal("missing process failure reason")
	}
}
