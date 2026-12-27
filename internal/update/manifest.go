// Package update verifies signed releases and stages incremental game downloads.
package update

import (
	"bytes"
	"crypto/ed25519"
	"encoding/hex"
	"encoding/json"
	"errors"
	"slices"
	"strings"
)

type File struct {
	Path   string `json:"path"`
	Size   int64  `json:"size"`
	SHA256 string `json:"sha256"`
}

type Manifest struct {
	Platform string `json:"platform"`
	Revision string `json:"revision"`
	Sequence uint64 `json:"sequence"`
	Files    []File `json:"files"`
}

type envelope struct {
	Payload   []byte `json:"payload"`
	Signature []byte `json:"signature"`
}

var (
	ErrIntegrity    = errors.New("ungültige Signatur oder beschädigte Spieldaten")
	ErrDowngrade    = errors.New("veraltete oder widersprüchliche Spielversion")
	ErrUnauthorized = errors.New("erneute Anmeldung erforderlich")
	ErrCache        = errors.New("Spielverzeichnis nicht sicher lesbar oder beschreibbar")
)

const manifestLimit = 8 << 20

// Sign sorts a copy, keeping the caller's file order intact.
func Sign(m Manifest, key ed25519.PrivateKey) ([]byte, error) {
	if len(key) != ed25519.PrivateKeySize {
		return nil, ErrIntegrity
	}
	m.Files = slices.Clone(m.Files)
	slices.SortFunc(m.Files, func(a, b File) int { return strings.Compare(a.Path, b.Path) })
	if !m.valid() {
		return nil, ErrIntegrity
	}
	payload, err := json.Marshal(m)
	if err != nil {
		return nil, err
	}
	return json.Marshal(envelope{payload, ed25519.Sign(key, payload)})
}

// Verify authenticates the exact bytes before interpreting any file name or size.
func Verify(body []byte, key ed25519.PublicKey, platform string) (Manifest, error) {
	var signed envelope
	if len(body) > manifestLimit || len(key) != ed25519.PublicKeySize || json.Unmarshal(body, &signed) != nil ||
		!ed25519.Verify(key, signed.Payload, signed.Signature) {
		return Manifest{}, ErrIntegrity
	}
	var m Manifest
	if json.Unmarshal(signed.Payload, &m) != nil || m.Platform != platform || !m.valid() {
		return Manifest{}, ErrIntegrity
	}
	canonical, _ := json.Marshal(m)
	if !bytes.Equal(canonical, signed.Payload) {
		return Manifest{}, ErrIntegrity
	}
	return m, nil
}

func (m Manifest) valid() bool {
	if !platformOK(m.Platform) || !hexString(m.Revision, 40) || m.Sequence == 0 || len(m.Files) > 16384 {
		return false
	}
	paths := make(map[string]string)
	sizes := make(map[string]int64)
	var total int64
	var prev string
	var main, exe bool
	for _, f := range m.Files {
		if f.Path <= prev || !pathsOK(f.Path, m.Platform, paths) || !hexString(f.SHA256, 64) || f.Size < 0 || f.Size > 512<<20 {
			return false
		}
		if size, ok := sizes[f.SHA256]; ok && size != f.Size {
			return false
		}
		sizes[f.SHA256] = f.Size
		total += f.Size
		prev = f.Path
		if f.Path == "engine/main.lua" {
			main = f.Size > 0
		}
		if f.Path == binary(m.Platform) {
			exe = f.Size > 0
		}
	}
	return main && exe && total <= 4<<30
}

func hexString(s string, n int) bool {
	if len(s) != n || strings.ToLower(s) != s {
		return false
	}
	_, err := hex.DecodeString(s)
	return err == nil
}
