package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
	"unicode"

	"github.com/frankhildebrandt/roleplaycity/internal/journal"
)

// Discord accepts 2000 characters. Byte length is the stricter measure.
const messageLimit = 1900

const space = "\u200b"

var marks = strings.NewReplacer("\\", "\\\\", "*", "\\*", "_", "\\_", "~", "\\~", "`", "\\`", "|", "\\|", "#", "\\#",
	">", "\\>", "<", "\\<"+space, "[", "\\[", "]", "\\]", "@", "@"+space, "://", ":"+space+"//")

// Text from the game never becomes a mention, a link or formatting.
func plain(text string) string {
	return marks.Replace(strings.Map(func(r rune) rune {
		if unicode.IsControl(r) {
			return ' '
		}
		return r
	}, text))
}

func person(p *journal.Person) string {
	if p == nil {
		return "unbekannt"
	}
	name := "ohne Figur"
	if p.Figure != "" {
		name = "**" + plain(p.Figure) + "**"
	}
	if p.Discord == "" {
		return name + " (Konto unbekannt)"
	}
	return name + " (<@" + p.Discord + ">)"
}

func decimal(value float64) string {
	return strings.Replace(strconv.FormatFloat(math.Round(value*10)/10, 'f', 1, 64), ".", ",", 1)
}

func duration(seconds int) string {
	switch {
	case seconds >= 3600:
		return fmt.Sprintf("%d Std. %d Min.", seconds/3600, seconds/60%60)
	case seconds >= 60:
		return fmt.Sprintf("%d Min. %d Sek.", seconds/60, seconds%60)
	}
	return fmt.Sprintf("%d Sek.", seconds)
}

func at(e *journal.Event) string { return fmt.Sprintf("<t:%d:f>", e.At) }

func spot(e *journal.Event) string {
	return fmt.Sprintf("%s (x %s · z %s · Höhe %s)", plain(e.Place), decimal(e.X), decimal(e.Z), decimal(e.Y))
}

var departures = map[string]string{
	"quit":       "Selbst beendet",
	"timeout":    "Zeitüberschreitung: Das Spiel hat nicht mehr geantwortet",
	"silent":     "Zeitüberschreitung: 20 Sekunden lang kamen keine Daten an",
	"unheard":    "Verbindung verloren: Das Spiel hat den Server nicht mehr gehört",
	"broken":     "Verbindung verloren: Das Spiel konnte Daten des Servers nicht lesen",
	"lost":       "Verbindung verloren: Spiel, Launcher oder Leitung ohne Abmeldung weg",
	"fault":      "Vom Server getrennt: Fehler beim Verarbeiten einer Nachricht",
	"flood":      "Vom Server getrennt: zu viele Daten",
	"membership": "Vom Server getrennt: nicht mehr Mitglied auf Discord",
	"revoked":    "Vom Server getrennt: Freigabe auf Discord entzogen",
	"unverified": "Vom Server getrennt: Mitgliedschaft zwei Minuten lang nicht prüfbar",
	"expired":    "Vom Server getrennt: Anmeldung nach höchstens vier Stunden abgelaufen",
	"restart":    "Neustart des Servers",
}

var causes = map[string]string{
	"wound": "Verletzung", "hunger": "Hunger oder Durst", "overdose": "Überdosis",
	"consent": "eigene Entscheidung des Spielers",
}

// Reasons the game mechanics use for an attempt that moved nothing.
var failures = map[string]string{
	"offline": "jemand ist gegangen", "far": "zu weit entfernt", "busy": "unterbrochen", "changed": "Gegenstand nicht mehr da",
	"full": "kein Platz", "error": "Speichern fehlgeschlagen", "timeout": "Zeit abgelaufen", "declined": "abgelehnt",
	"cancelled": "abgebrochen",
}

func known(words map[string]string, key string) string {
	if text, ok := words[key]; ok {
		return text
	}
	if key == "" {
		return "unbekannt"
	}
	return plain(key)
}

func collapse(e *journal.Event) string {
	head := "**Bewusstlos**, kein Tod"
	if e.Kind == journal.Death {
		head = "**Endgültiger Tod**"
	}
	text := fmt.Sprintf("%s · %s · %s\nUrsache: %s", head, at(e), person(e.Person), known(causes, e.Reason))
	if e.Means != "" {
		text += " durch " + plain(e.Means)
	}
	if e.Culprit != nil {
		text += "\nVerursacher: " + person(e.Culprit) + ", " + decimal(e.Culprit.Distance) + " m entfernt"
	}
	return text + "\nOrt: " + spot(e)
}

func suspicion(e *journal.Event) (string, []string) {
	kind, victims := map[bool]bool{}, map[string]bool{}
	var rows []string
	for i := range e.Blows {
		b := &e.Blows[i]
		kind[b.Speed > 0] = true
		victims[b.Of.Discord+b.Of.Figure] = true
		row := fmt.Sprintf("• %s → %s: %d × %s", person(&b.By), person(&b.Of), b.Hits, plain(b.Means))
		if b.Speed > 0 {
			row += fmt.Sprintf(" mit bis zu %d km/h", b.Speed)
		} else {
			row += " aus bis zu " + decimal(b.Distance) + " m"
		}
		if b.Down {
			row += ", **bewusstlos**"
		} else {
			row += ", nicht bewusstlos"
		}
		rows = append(rows, row)
	}
	name := "RDM"
	if kind[true] && kind[false] {
		name = "RDM/VDM"
	} else if kind[true] {
		name = "VDM"
	}
	count := "1 Opfer"
	if len(victims) != 1 {
		count = fmt.Sprintf("%d Opfer", len(victims))
	}
	return fmt.Sprintf("**Verdacht auf %s** · %s\nOrt: %s\n%s innerhalb von %s", name, at(e), spot(e), count, duration(max(1, e.Seconds))), rows
}

func items(from, to *journal.Person, verb string, list []journal.Item) []string {
	if len(list) == 0 {
		return nil
	}
	rows := []string{fmt.Sprintf("**%s** von %s an %s:", verb, person(from), person(to))}
	for _, item := range list {
		row := strings.Repeat("\u2003", item.Depth) + "• "
		if item.Count > 1 {
			row += strconv.Itoa(item.Count) + " × "
		}
		row += plain(item.Name)
		if item.Serial != "" {
			row += " · Nr. " + plain(item.Serial)
		}
		rows = append(rows, row)
	}
	return rows
}

func transfer(e *journal.Event) (string, []string) {
	name, by, of := "Überfall", "Täter", "Betroffen"
	if e.Deed == "slip" {
		name, by, of = "Heimlich zugesteckt", "Von", "An"
	}
	head := fmt.Sprintf("**%s** · %s\n%s: %s\n%s: %s\nOrt: %s", name, at(e), by, person(e.Culprit), of, person(e.Person), spot(e))
	rows := append(items(e.Person, e.Culprit, "Entwendet", e.Taken), items(e.Culprit, e.Person, "Zugesteckt", e.Given)...)
	if e.Reason != "" {
		rows = append(rows, "Nicht zustande gekommen: "+known(failures, e.Reason))
	}
	if len(e.Taken)+len(e.Given) == 0 {
		rows = append(rows, "Es wurde nichts übertragen.")
	}
	return head, rows
}

func ticket(e *journal.Event) (string, []string) {
	head := fmt.Sprintf("**Support-Ticket** · %s · %s\nOrt: %s", at(e), person(e.Person), spot(e))
	if e.Text != "" {
		head += "\n> " + plain(e.Text)
	}
	if len(e.Near) == 0 {
		return head, []string{"Im Umkreis von 25 m war niemand."}
	}
	rows := []string{fmt.Sprintf("Im Umkreis von 25 m (%d):", len(e.Near))}
	for i := range e.Near {
		rows = append(rows, "• "+person(&e.Near[i])+", "+decimal(e.Near[i].Distance)+" m")
	}
	return head, rows
}

var refusals = map[string]string{
	"none": "kein freier Weg zurück", "fight": "Kampf in den letzten fünf Minuten",
	"busy": "gefesselt, bewusstlos oder auf einer Trage",
}

// Somebody had themselves freed. The distance and the number of attempts show whether that is abuse.
func freed(e *journal.Event) string {
	text := fmt.Sprintf("**Freistellung** · %s · %s\nVon: %s\n", at(e), person(e.Person), spot(e))
	if e.Reason != "" {
		text += "Nicht möglich: " + known(refusals, e.Reason)
	} else if e.Person != nil {
		text += "Auf dem eigenen Weg " + decimal(e.Person.Distance) + " m zurückgesetzt"
	}
	return text + fmt.Sprintf(" · %d. Versuch seit dem Serverstart", e.Count)
}

// The name of the room and the messages of an event. A long list continues in further messages and is never cut off.
func describe(e *journal.Event) (string, []string) {
	switch e.Kind {
	case journal.Login:
		return loginLog, []string{fmt.Sprintf("%s · %s · Version %s", at(e), person(e.Person), plain(e.Version))}
	case journal.Logout:
		return logoutLog, []string{fmt.Sprintf("%s · %s · nach %s · %s", at(e), person(e.Person), duration(e.Seconds), known(departures, e.Reason))}
	case journal.Collapse, journal.Death:
		return deathLog, []string{collapse(e)}
	case journal.Suspicion:
		head, rows := suspicion(e)
		return violenceLog, pages(head, rows)
	case journal.Transfer:
		head, rows := transfer(e)
		return transferLog, pages(head, rows)
	case journal.Ticket:
		head, rows := ticket(e)
		return ticketLog, pages(head, rows)
	case journal.Release:
		return ticketLog, []string{freed(e)}
	case journal.Lost:
		name, _ := describe(&journal.Event{Kind: e.Of})
		return name, []string{missing(e.Count)}
	}
	return "", nil
}

func missing(count int) string {
	return fmt.Sprintf("⚠️ **%d Meldungen fehlen**, weil die Verbindung zu Discord gestört war.", count)
}

func pages(head string, rows []string) []string {
	var list []string
	text := head
	for _, row := range rows {
		if len(text)+1+len(row) > messageLimit {
			list = append(list, text)
			text = "**Fortsetzung**"
		}
		text += "\n" + row
	}
	return append(list, text)
}
