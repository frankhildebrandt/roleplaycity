"""Offline release checks for all desktop layouts, independent of the build host."""

import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from zipfile import ZipFile

import launcher
from notices import copy_notices


class LauncherTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix="RoleplayCity Test ")
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        root = patch.object(launcher, "ROOT", self.root)
        root.start()
        self.addCleanup(root.stop)
        self.key = self.root / "deploy/update.pub"
        self.key.parent.mkdir()
        self.key.write_bytes(b"ac" * 32 + b"\n")

    def test_require_one_lowercase_public_key(self):
        valid = self.key.read_bytes()
        for bad in (b"", valid.upper(), valid[:-1], valid + valid, b"0" * 64 + b"\n"):
            self.key.write_bytes(bad)
            with self.assertRaises(ValueError):
                launcher.public_key()
        self.key.write_bytes(valid.replace(b"\n", b"\r\n"))
        self.assertEqual(launcher.public_key(), "ac" * 32)

    @patch.dict(os.environ, GOFLAGS="-ldflags=-X=main.publicKey=unexpected")
    @patch("launcher.prepare_module")
    @patch("launcher.subprocess.run")
    def test_embed_key_and_windows_gui(self, run, prepare):
        launcher.build_controller(self.root / "RoleplayCity.exe", self.root, "windows-amd64")
        prepare.assert_called_once_with(self.root, self.root / "module")
        args = run.call_args.args[0]
        flags = args[args.index("-ldflags") + 1].split()
        self.assertIn("main.publicKey=" + "ac" * 32, flags)
        self.assertIn("-H=windowsgui", flags)
        self.assertIn("-trimpath", args)
        self.assertIn("-mod=readonly", args)
        env = run.call_args.kwargs["env"]
        self.assertEqual(env["GOFLAGS"], "")
        self.assertEqual(env["CGO_ENABLED"], "0")
        self.assertEqual((env["GOOS"], env["GOARCH"]), ("windows", "amd64"))

    @patch("launcher.prepare_module")
    @patch("launcher.subprocess.run")
    def test_linux_controller(self, run, prepare):
        launcher.build_controller(self.root / "RoleplayCity", self.root, "linux-amd64")
        prepare.assert_not_called()
        args, env = run.call_args.args[0], run.call_args.kwargs["env"]
        self.assertNotIn("-H=windowsgui", args[args.index("-ldflags") + 1])
        self.assertEqual((env["GOOS"], env["GOARCH"]), ("linux", "amd64"))

    def test_missing_notices(self):
        with self.assertRaises(FileNotFoundError):
            launcher.resources(self.root, self.root / "app")

    def test_native_window_needs_no_game_libraries(self):
        destination = self.root / "licenses"
        copy_notices(self.root / "empty-build", destination, "ui")
        self.assertEqual(list(destination.iterdir()), [])
        self.assertEqual(set(launcher.NOTICES), {"LICENSE", "NOTICE.md", "go.txt", "source.txt"})

    @patch("launcher.seal")
    @patch("launcher.build_controller", side_effect=lambda path, *_: path.write_bytes(b"controller"))
    def test_zip_content_and_executable_modes(self, build, seal):
        stage = self.root / "stage"
        notices = stage / "ui/licenses"
        (notices / "extra").mkdir(parents=True)
        for name in (*launcher.NOTICES, "extra/grant.txt"):
            (notices / name).write_bytes(name.encode())
        for name in launcher.ARTWORK:
            (self.root / name).parent.mkdir(parents=True, exist_ok=True)
            (self.root / name).write_bytes(name.encode())
        (stage / "ui/local.log").write_bytes(b"unrelated")
        for system in launcher.PLATFORMS:
            with self.subTest(system=system):
                mac = system == "darwin-arm64"
                suffix = ".exe" if system == "windows-amd64" else ""
                (stage / ("ui/roleplaycity-ui" + suffix)).write_bytes(b"helper")
                work = self.root / system
                work.mkdir()
                package = launcher.assemble(stage, work, system)
                path = self.root / "launcher.zip"
                launcher.archive(package, path)
                app = "RoleplayCity.app/Contents/" if mac else "RoleplayCity/"
                binaries = app + "MacOS/" if mac else app
                files = app + "Resources/" if mac else app
                with ZipFile(path) as output:
                    self.assertIsNone(output.testzip())
                    self.assertFalse(any("local.log" in name for name in output.namelist()))
                    for name, data in [("RoleplayCity", b"controller"), ("roleplaycity-ui", b"helper")]:
                        entry = output.getinfo(binaries + name + suffix)
                        self.assertEqual(output.read(entry), data)
                        self.assertEqual(entry.external_attr >> 16 & 0o777, 0o755)
                    for name in (*launcher.NOTICES, "extra/grant.txt"):
                        self.assertEqual(output.read(files + "licenses/" + name), name.encode())
                        self.assertEqual(output.getinfo(files + "licenses/" + name).external_attr >> 16 & 0o777, 0o644)
                    for name in launcher.ARTWORK:
                        self.assertEqual(output.read(files + name), name.encode())
        seal.assert_called_once_with(self.root, self.root / "darwin-arm64/RoleplayCity.app")


if __name__ == "__main__":
    unittest.main()
