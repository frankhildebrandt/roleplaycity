package main

import (
	"fmt"
	"strings"
)

// Coalesce chunk notifications so the pipe remains responsive, even on a fast local connection.
func progress(show display) func(done, total int64) {
	last := -1
	return func(done, total int64) {
		if total <= 0 {
			if last != 100 {
				show("download", 100, "Alle Dateien sind bereits vorhanden.")
			}
			last = 100
			return
		}
		done = max(int64(0), min(done, total))
		percent := int(100 * done / total)
		if percent == last {
			return
		}
		last = percent
		show("download", percent, fmt.Sprintf("Spieldaten werden geladen · %s von %s", dataSize(done), dataSize(total)))
	}
}

func dataSize(n int64) string {
	if n < 1000 {
		return fmt.Sprintf("%d B", n)
	}
	unit := int64(1000)
	suffix := "kB"
	if n >= 1_000_000 {
		unit, suffix = 1_000_000, "MB"
	}
	return strings.Replace(fmt.Sprintf("%.1f %s", float64(n)/float64(unit), suffix), ".", ",", 1)
}
