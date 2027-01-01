package main

import (
	"net/http"
	"time"
)

const stall = 2 * time.Minute

// patientWriter moves the write deadline with every chunk. A slow line finishes its download, a stalled one still ends.
type patientWriter struct {
	http.ResponseWriter
	control *http.ResponseController
}

func patient(w http.ResponseWriter) http.ResponseWriter {
	return patientWriter{w, http.NewResponseController(w)}
}

func (p patientWriter) Write(data []byte) (int, error) {
	p.control.SetWriteDeadline(time.Now().Add(stall))
	return p.ResponseWriter.Write(data)
}
