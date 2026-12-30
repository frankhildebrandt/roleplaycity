package update

import (
	"bytes"
	"crypto/ed25519"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"slices"
	"strings"
	"testing"
)

func digest(data []byte) string {
	sum := sha256.Sum256(data)
	return hex.EncodeToString(sum[:])
}

func file(path, contents string) File {
	return File{Path: path, Size: int64(len(contents)), SHA256: digest([]byte(contents))}
}

func keys(t *testing.T) (ed25519.PublicKey, ed25519.PrivateKey) {
	t.Helper()
	pub, key, err := ed25519.GenerateKey(nil)
	if err != nil {
		t.Fatal(err)
	}
	return pub, key
}

func example(platform string) Manifest {
	return Manifest{Platform: platform, Revision: strings.Repeat("a", 40), Sequence: 42,
		Files: []File{file(binary(platform), "native"), file("engine/main.lua", "boot()")}}
}

func TestSignatureAndPlatform(t *testing.T) {
	pub, key := keys(t)
	for _, platform := range []string{"darwin-arm64", "windows-amd64", "linux-amd64"} {
		m := example(platform)
		m.Files = append(m.Files, file("LICENSE", "gpl"), file("NOTICE.md", "credits"), file("licenses/sample.txt", "notice"))
		if platform == "darwin-arm64" {
			m.Files = append(m.Files, file("libluajit-5.1.2.dylib", "dylib"))
		}
		body, err := Sign(m, key)
		if err != nil {
			t.Fatal(err)
		}
		if m.Files[0].Path != binary(platform) {
			t.Fatal("Sign modified caller")
		}
		verified, err := Verify(body, pub, platform)
		if err != nil || verified.Sequence != 42 || verified.Files[0].Path != "LICENSE" {
			t.Fatal("manifest is not canonical")
		}
		other, _ := keys(t)
		if _, err = Verify(body, other, platform); !errors.Is(err, ErrIntegrity) {
			t.Fatal("wrong key accepted")
		}
		wrong := "darwin-arm64"
		if platform == wrong {
			wrong = "linux-amd64"
		}
		if _, err = Verify(body, pub, wrong); !errors.Is(err, ErrIntegrity) {
			t.Fatal("wrong platform accepted")
		}
		var env envelope
		if err = json.Unmarshal(body, &env); err != nil {
			t.Fatal(err)
		}
		env.Payload = bytes.ReplaceAll(env.Payload, []byte("main.lua"), []byte("fake.lua"))
		changed, _ := json.Marshal(env)
		if _, err = Verify(changed, pub, platform); !errors.Is(err, ErrIntegrity) {
			t.Fatal("altered file list accepted")
		}
	}
	if _, err := Sign(example("darwin-arm64"), nil); !errors.Is(err, ErrIntegrity) {
		t.Fatal("invalid signing key")
	}
}

func TestRejectUnsafePathsAndCollisions(t *testing.T) {
	pub, key := keys(t)
	cases := [][]string{
		{"/tmp/f"}, {""}, {"engine/../../bad"}, {"engine//ok"}, {`engine\bad.lua`}, {"games/file:stream"},
		{"licenses/con.txt"}, {"games/LpT2.lua"}, {"assets/NUL"}, {"games/folder./a"}, {"games/file "},
		{"assets/.hidden"}, {"assets/ä.PNG"}, {"assets/Foo", "assets/foo/bar"}, {"assets/foo", "assets/foo/bar"},
		{"engine/A.lua", "engine/a.lua"}, {"assets/Foo/a", "assets/foo/b"}, {"engine/main.lua"},
		{"roleplaycity"}, {"lib.dylib"}, {"licenses2/no"}, {"../x"}, {"games/" + strings.Repeat("A", 200)},
	}
	for _, paths := range cases {
		m := example("windows-amd64")
		for _, name := range paths {
			m.Files = append(m.Files, file(name, "a"))
		}
		if _, err := Sign(m, key); err != ErrIntegrity {
			t.Fatalf("signed unsafe paths: %v", paths)
		}
		slices.SortFunc(m.Files, func(a, b File) int { return strings.Compare(a.Path, b.Path) })
		p, _ := json.Marshal(m)
		raw, _ := json.Marshal(envelope{p, ed25519.Sign(key, p)})
		if _, err := Verify(raw, pub, m.Platform); err != ErrIntegrity {
			t.Fatalf("installed unsafe paths: %v", paths)
		}
	}
}

func TestManifestBounds(t *testing.T) {
	_, key := keys(t)
	for _, change := range []func(*Manifest){
		func(m *Manifest) { m.Sequence = 0 }, func(m *Manifest) { m.Files = nil }, func(m *Manifest) { m.Revision = "not-a-sha" },
		func(m *Manifest) { m.Files[0].Size = 513 << 20 }, func(m *Manifest) { m.Files[1].Size = -1 },
		func(m *Manifest) { m.Files[1].SHA256 = "abc" }, func(m *Manifest) { m.Files[1].SHA256 = m.Files[0].SHA256; m.Files[1].Size = 100 },
	} {
		m := example("darwin-arm64")
		change(&m)
		if _, err := Sign(m, key); err != ErrIntegrity {
			t.Fatal("signed invalid manifest metadata")
		}
	}
}
