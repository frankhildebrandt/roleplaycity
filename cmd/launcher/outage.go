package main

import (
	"context"
	"crypto/tls"
	"errors"
	"fmt"
	"net"

	"github.com/frankhildebrandt/roleplaycity/internal/access"
	"github.com/frankhildebrandt/roleplaycity/internal/fault"
)

// outage names the kind of a failed connection with a short code for support. It never quotes the error itself.
func outage(err error) string {
	var status fault.Status
	var certificate *tls.CertificateVerificationError
	var lookup *net.DNSError
	var dial *net.OpError
	var slow net.Error
	switch {
	case errors.Is(err, access.ErrInterrupted):
		return "Die Verbindung zu Lindenholm ist während des Spiels abgerissen. Du kannst gleich wieder beitreten. (Fehler S1)"
	case errors.As(err, &status):
		return fmt.Sprintf("Der Server kann gerade nicht antworten. Bitte versuche es in ein paar Minuten erneut. (Fehler H%d)", int(status))
	case errors.As(err, &certificate):
		return "Die Verbindung ist nicht sicher. Prüfe Datum und Uhrzeit, Virenscanner und Proxy. (Fehler N4)"
	case errors.As(err, &lookup):
		return "Du bist offenbar nicht mit dem Internet verbunden. Bitte prüfe dein Netzwerk. (Fehler N1)"
	case errors.Is(err, context.DeadlineExceeded), errors.As(err, &slow) && slow.Timeout():
		return "Der Server hat zu lange nicht geantwortet. Bitte versuche es erneut. (Fehler N2)"
	case errors.As(err, &dial) && dial.Op == "dial":
		return "Der Server ist nicht erreichbar. Prüfe dein Netzwerk, die Firewall und den Proxy. (Fehler N1)"
	default:
		return "Die Verbindung wurde unterbrochen. Bitte versuche es erneut. (Fehler N3)"
	}
}
