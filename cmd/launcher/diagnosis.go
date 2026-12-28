package main

import "strings"

// Drain the client's stderr continuously, retaining only the end of a possible crash report.
type stderrTail []byte

func (tail *stderrTail) Write(data []byte) (int, error) {
	const limit = 16 << 10
	size := len(data)
	if size >= limit {
		*tail = (*tail)[:0]
		data = data[size-limit:]
	} else if excess := len(*tail) + size - limit; excess > 0 {
		*tail = (*tail)[excess:]
	}
	*tail = append(*tail, data...)
	return size, nil
}

// Match fatal diagnostics emitted by the native client, never arbitrary log text.
func diagnosis(log string) string {
	traceback := strings.LastIndex(log, "\nstack traceback:")
	if traceback >= 0 {
		log = log[:traceback]
	}
	lines := strings.Split(log, "\n")
	for i := len(lines) - 1; i >= 0; i-- {
		line := strings.TrimPrefix(strings.TrimSpace(lines[i]), "[sol2] An exception occurred: ")
		switch {
		case strings.HasPrefix(line, "SDL3 vulkan failed to "):
			return graphicsFailure("Vulkan", strings.TrimPrefix(line, "SDL3 vulkan failed to "))
		case strings.HasPrefix(line, "SDL3 metal failed to "):
			return graphicsFailure("Metal", strings.TrimPrefix(line, "SDL3 metal failed to "))
		case strings.HasPrefix(line, "Run RoleplayCity from the project directory containing engine/main.lua"):
			return "Die Startdatei der Spielwelt fehlt. Bitte lass die Spieldateien erneut prüfen."
		case strings.HasPrefix(line, "ENet initialization failed"), strings.HasPrefix(line, "Cannot open UDP endpoint"):
			return "Das Spiel konnte den lokalen Netzwerkzugang nicht öffnen."
		case strings.HasPrefix(line, "GPU pipeline "), strings.HasPrefix(line, "shaders/gpu/"):
			return "Ein Grafikprogramm der Spielwelt konnte nicht geladen oder erstellt werden."
		case strings.HasPrefix(line, "GPU upload:"):
			return "Die Übertragung der Spielwelt in den Grafikspeicher ist fehlgeschlagen."
		}
	}
	if traceback >= 0 {
		return "Beim Ausführen der Spielskripte ist ein Fehler aufgetreten (Exit-Code 1)."
	}
	return ""
}

func graphicsFailure(backend, detail string) string {
	stage, cause, _ := strings.Cut(detail, ":")
	switch {
	case stage == "initialize SDL video":
		return "Das Spiel konnte die Videoausgabe nicht initialisieren. Prüfe die Anzeigeeinstellungen."
	case strings.Contains(cause, "VK_ERROR_DEVICE_LOST"):
		return "Das Spiel hat die Verbindung zur Grafikkarte verloren (VK_ERROR_DEVICE_LOST)."
	case strings.Contains(cause, "VK_ERROR_OUT_OF_DEVICE_MEMORY"):
		return "Der Grafikspeicher reicht nicht aus (VK_ERROR_OUT_OF_DEVICE_MEMORY)."
	case strings.Contains(cause, "VK_ERROR_INCOMPATIBLE_DRIVER"):
		return "Vulkan meldet einen inkompatiblen Grafiktreiber (VK_ERROR_INCOMPATIBLE_DRIVER)."
	case backend == "Vulkan" && strings.Contains(strings.ToLower(cause), "vulkan-1.dll"):
		return "Die Vulkan-Bibliothek vulkan-1.dll konnte nicht geladen werden. Prüfe den Grafiktreiber."
	case stage == "create window":
		return "Das " + backend + "-Spielfenster konnte nicht geöffnet werden. Prüfe die Grafikunterstützung."
	case stage == "create GPU device":
		return "Das Spiel konnte kein " + backend + "-Grafikgerät starten. Prüfe Grafikkarte und Treiber."
	case stage == "claim window" || stage == "configure SDR presentation":
		return "Das " + backend + "-Grafikgerät konnte die Bildausgabe im Spielfenster nicht einrichten."
	default:
		return "Die Bildausgabe des Spiels ist mit einem " + backend + "-Fehler abgebrochen."
	}
}
