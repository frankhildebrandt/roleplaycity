package main

import (
	"errors"
	"fmt"
	"io/fs"
	"os/exec"
)

func windowFailure(err error) string {
	var exit *exec.ExitError
	switch {
	case errors.Is(err, errConfig):
		return notice(err, "")
	case errors.Is(err, fs.ErrNotExist):
		return "Das Programm roleplaycity-ui fehlt. Entpacke das vollständige Launcher-Paket."
	case errors.Is(err, fs.ErrPermission):
		return "Das Betriebssystem verweigert den Start des Launcher-Fensters."
	case errors.As(err, &exit) && exit.ExitCode() == 2:
		return "Die Bilder des Launchers fehlen oder sind beschädigt. Entpacke das Paket erneut."
	default:
		return "Das Launcher-Fenster konnte nicht geöffnet werden."
	}
}

// Only translated messages and numeric exit codes reach the window.
type gameFailure string

func (e gameFailure) Error() string { return string(e) }
func (e gameFailure) Unwrap() error { return errGame }

func gameNotice(err error) string {
	var reason gameFailure
	if errors.As(err, &reason) {
		return string(reason)
	}
	return "Das Spiel wurde unerwartet beendet."
}

func startFailure(err error) error {
	switch {
	case errors.Is(err, fs.ErrNotExist):
		return gameFailure("Das Spielprogramm fehlt. Bitte lass den Launcher die Spieldateien erneut prüfen.")
	case errors.Is(err, fs.ErrPermission):
		return gameFailure("Das Betriebssystem verweigert den Start. Bitte prüfe die Ausführungsrechte.")
	default:
		return gameFailure("Das Betriebssystem konnte das Spielprogramm nicht starten.")
	}
}

func exitFailure(err error, log []byte) error {
	var exit *exec.ExitError
	if !errors.As(err, &exit) {
		return gameFailure("Der Spielprozess konnte nicht ordnungsgemäß beendet werden.")
	}
	code := exit.ExitCode()
	if code == -1 {
		return gameFailure("Der Spielprozess wurde vom Betriebssystem oder von außen beendet.")
	}
	if code == 1 {
		if message := diagnosis(string(log)); message != "" {
			return gameFailure(message)
		}
	}
	if uint32(code) >= 0x80000000 {
		return gameFailure(fmt.Sprintf("%s (0x%08X)", windowsFailure(uint32(code)), uint32(code)))
	}
	return gameFailure(fmt.Sprintf("Das Spiel wurde unerwartet beendet (Exit-Code %d).", code))
}

func windowsFailure(code uint32) string {
	switch code {
	case 0xc0000135:
		return "Windows konnte eine benötigte DLL nicht finden."
	case 0xc0000139:
		return "Windows konnte eine benötigte Funktion in einer DLL nicht finden."
	case 0xc000007b:
		return "Windows meldet ein ungültiges Programm- oder DLL-Format."
	case 0xc0000005:
		return "Das Spiel ist wegen eines ungültigen Speicherzugriffs abgestürzt."
	case 0xc000001d:
		return "Windows meldet einen ungültigen Prozessorbefehl."
	default:
		return "Windows hat das Spiel mit einem Fehler beendet."
	}
}
