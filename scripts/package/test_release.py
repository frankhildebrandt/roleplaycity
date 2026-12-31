"""Exercise all release layouts without running a platform compiler or fetching dependencies."""

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from zipfile import ZipFile

import release
import release_sources
from release_archive import Archive

REVISION = "3" * 40
WORLD = [("engine/main.lua", b"test"), ("LICENSE", b"GPL"), ("NOTICE.md", b"notices")]
WIN = "windows-amd64"
MAC = "darwin-arm64"
LINUX = "linux-amd64"


class ReleaseTest(unittest.TestCase):
    def setUp(self):
        fixture = tempfile.TemporaryDirectory()
        self.addCleanup(fixture.cleanup)
        base = Path(fixture.name)
        self.stage, self.dist = base / "stage", base / "dist"
        self.dist.mkdir()
        self.status = base / "vcpkg_installed/vcpkg/status"
        self.status.parent.mkdir(parents=True)
        self.versions()

    def versions(self, opus="1.6", reverse=False, vulkan=True):
        packages = {"luajit": "2.1", "opus": opus, "sdl3": "3.4"}
        rows = [f"Package: {name}\nVersion: {version}" for name, version in packages.items()]
        if vulkan:
            rows.append("Package: sdl3\nFeature: vulkan")
        tail = "\nArchitecture: x64-windows-static\nStatus: install ok installed\n\n"
        self.status.write_text("".join(row + tail for row in sorted(rows, reverse=reverse)))

    def prepare(self, system):
        for role in ("server", "client", "ui"):
            folder = self.stage / role
            (folder / "licenses").mkdir(parents=True)
            binary = "roleplaycity" + ("" if role == "client" else "-" + role)
            (folder / (binary + (".exe" if system == WIN else ""))).write_bytes(b"binary")
            (folder / "licenses/enet.txt").write_bytes(b"library")
        with patch("release.git", return_value=b"project"), patch("release.go_notices", return_value=b"Go"):
            release.notices(self.stage, system, REVISION)
        if system == LINUX:
            (self.stage / "roleplaycity-gate").write_bytes(b"gateway")
        (self.stage / f"{system}.index").write_bytes(b"index")
        with ZipFile(self.dist / "launcher.zip", "w") as launcher:
            launcher.writestr("RoleplayCity", b"launcher")

    def pack(self, system):
        dpkg = "libluajit-5.1-dev 2.1\nlibopus-dev 1.4\n"
        with patch("release.world", return_value=WORLD), patch("release_sources.git", return_value=b"trees"), \
                patch("release_sources.subprocess.check_output", return_value=dpkg):
            release.pack(self.stage, self.dist, system, REVISION)

    def test_windows_handover(self):
        self.prepare(WIN)
        launcher = (self.dist / "launcher.zip").read_bytes()
        self.pack(WIN)
        with ZipFile(self.dist / f"{WIN}.zip") as archive:
            root = f"client/{WIN}/"
            download = f"downloads/{WIN}.zip"
            index = f"world/games/linden/baked/{WIN}.index"
            self.assertTrue(all(path.startswith(root) or path in (download, index) for path in archive.namelist()))
            self.assertEqual(archive.read(index), b"index")
            self.assertEqual(archive.read(download), launcher)
            self.assertEqual(archive.read(root + "roleplaycity.exe"), b"binary")
            self.assertRegex(archive.read(root + "native.sha256"), rb"^[0-9a-f]{64}\n\Z")
            self.assertNotIn(root + "licenses/go.txt", archive.namelist())
        self.assertIn(REVISION, (self.stage / "ui/licenses/source.txt").read_text(encoding="utf-8"))
        self.assertEqual((self.stage / "ui/licenses/go.txt").read_bytes(), b"Go")

    def test_linux_handover_and_standalone(self):
        self.prepare(LINUX)
        self.pack(LINUX)
        with ZipFile(self.dist / f"{LINUX}.zip") as archive:
            self.assertEqual(archive.read("roleplaycity-gate"), b"gateway")
            self.assertEqual(archive.read("server/licenses/go.txt"), b"Go")
            self.assertEqual(archive.read(f"client/{LINUX}/roleplaycity"), b"binary")
            self.assertRegex(archive.read(f"client/{LINUX}/native.sha256"), rb"^[0-9a-f]{64}\n\Z")
            self.assertEqual(archive.read("server/licenses/enet.txt"), b"library")
            self.assertTrue(all(path == "roleplaycity-gate" or path == f"downloads/{LINUX}.zip" or
                                path.startswith(("server/", "world/", f"client/{LINUX}/"))
                                for path in archive.namelist()))
            for name, data in WORLD:
                self.assertEqual(archive.read("world/" + name), data)
            self.assertEqual(archive.read(f"world/games/linden/baked/{LINUX}.index"), b"index")
        with ZipFile(self.dist / f"server-{LINUX}.zip") as archive:
            self.assertNotIn("roleplaycity-gate", archive.namelist())
            self.assertEqual(archive.getinfo("roleplaycity-server").external_attr >> 16, 0o100755)
            self.assertIn(b"127.0.0.1", archive.read("START.txt"))
            for name, data in WORLD:
                self.assertEqual(archive.read(name), data)

    def test_no_unexpected_or_stale_artifacts(self):
        self.prepare(MAC)
        (self.stage / "server/licenses/private.txt").write_bytes(b"test")
        with self.assertRaises(ValueError):
            self.pack(MAC)
        self.assertEqual(list(self.dist.iterdir()), [self.dist / "launcher.zip"])

    def test_portable_paths(self):
        with Archive(self.dist / "paths.zip") as archive:
            archive.add("assets/Turm.glb", b"example")
            for bad in ("/root", ".env", "a/.git/x", "../file", "a//b", "assets/NUL.png", "a:a",
                        "a\\b", "test.", "x" * 201, "assets/turm.glb", "Assets/tree.glb", "assets"):
                with self.subTest(path=bad), self.assertRaises(ValueError):
                    archive.add(bad, b"bad")

    def test_windows_requires_vulkan_in_the_target_triplet(self):
        self.prepare(WIN)
        self.versions(vulkan=False)
        with self.assertRaisesRegex(ValueError, r"sdl3\[vulkan\]"):
            self.pack(WIN)
        with self.status.open("a", encoding="utf-8") as status:
            status.write("Package: sdl3\nFeature: vulkan\nArchitecture: x64-windows\n"
                         "Status: install ok installed\n\n")
        with self.assertRaisesRegex(ValueError, r"sdl3\[vulkan\]"):
            self.pack(WIN)
        self.assertEqual(list(self.dist.iterdir()), [self.dist / "launcher.zip"])

    def test_fingerprint_ignores_revision_but_tracks_native_inputs(self):
        with patch("release_sources.git", return_value=b"stable") as git:
            original = release_sources.native_fingerprint(self.stage, WIN, REVISION)
            self.versions(reverse=True)
            self.assertEqual(original, release_sources.native_fingerprint(self.stage, WIN, "4" * 40))
            self.versions(opus="1.7")
            self.assertNotEqual(original, release_sources.native_fingerprint(self.stage, WIN, REVISION))
            self.versions()
            git.return_value = b"changed"
            self.assertNotEqual(original, release_sources.native_fingerprint(self.stage, WIN, REVISION))
            git.assert_any_call("rev-parse", *(f"{REVISION}:{item}" for item in release_sources.NATIVE))


if __name__ == "__main__":
    unittest.main()
