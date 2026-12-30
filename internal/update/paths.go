package update

import (
	"io/fs"
	"strings"
)

func platformOK(p string) bool {
	return p == "darwin-arm64" || p == "windows-amd64" || p == "linux-amd64"
}

func binary(platform string) string {
	if platform == "windows-amd64" {
		return "roleplaycity.exe"
	}
	return "roleplaycity"
}

func allowed(name, platform string) bool {
	base, _, nested := strings.Cut(name, "/")
	if !nested {
		return name == binary(platform) || name == "LICENSE" || name == "NOTICE.md" ||
			platform == "darwin-arm64" && strings.HasSuffix(name, ".dylib")
	}
	switch base {
	case "assets", "engine", "games", "shaders", "licenses":
		return true
	}
	return false
}

// Use one portable subset across case-insensitive macOS and Windows filesystems.
func pathsOK(name, platform string, paths map[string]string) bool {
	if len(name) > 200 || !fs.ValidPath(name) || !allowed(name, platform) {
		return false
	}
	prefix := ""
	for _, segment := range strings.Split(name, "/") {
		if !portable(segment) {
			return false
		}
		prefix += segment
		key := strings.ToLower(prefix)
		if prefix != name {
			prefix += "/"
		}
		if old, ok := paths[key]; ok && (old != prefix || prefix == name) {
			return false
		}
		paths[key] = prefix
	}
	return true
}

func portable(part string) bool {
	if part[0] == '.' || strings.HasSuffix(part, ".") {
		return false
	}
	for _, c := range part {
		if !(c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' || c >= '0' && c <= '9' || c == '-' || c == '_' || c == '.') {
			return false
		}
	}
	stem, _, _ := strings.Cut(strings.ToUpper(part), ".")
	switch stem {
	case "CON", "PRN", "AUX", "NUL":
		return false
	}
	return len(stem) != 4 || (stem[:3] != "COM" && stem[:3] != "LPT") || stem[3] < '0' || stem[3] > '9'
}
