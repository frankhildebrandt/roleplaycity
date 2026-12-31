"""Exercise the launcher with a fake executable and real profile round trips."""

import io
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]


@unittest.skipUnless(sys.platform == "darwin", "Die lokale Spielprobe setzt macOS voraus.")
class Spielabend(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory(prefix="klint test ")
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name).resolve()
        self.start = self.root / "examples/klint/spielabend.py"
        self.start.parent.mkdir(parents=True)
        for file in ("spielabend.py", "spielabend.lua", "route.lua"):
            shutil.copyfile(ROOT / "examples/klint" / file, self.start.with_name(file))
        for folder in ("assets", "engine", "games", "tests"):
            (self.root / folder).symlink_to(ROOT / folder, target_is_directory=True)
        self.game = self.root / "build/roleplaycity"
        self.game.parent.mkdir()
        self.home = self.root / "home"
        self.home.mkdir()
        self.marker = self.home / "profile-4672616e6b.txt"
        self.marker.write_text("Testmarke")

    def fake_game(self, body):
        self.game.write_text(f"""#!{shutil.which("luajit")}
assert(#arg == 0)
local home = assert(os.getenv("HOME"))
assert(os.getenv("TMPDIR") == home and os.getenv("CFFIXED_USER_HOME") == home)
assert(os.getenv("RPC_PROFILES") == home .. "/profiles")
assert(os.getenv("RPC_PHOTO_DIRECTORY") == home .. "/photos")
assert(os.getenv("RPC_CROP_CACHE") == home .. "/crop-cache")
for _, key in ipairs({{"RPC_ADMISSIONS", "RPC_DATABASE", "RPC_ROSTER", "RPC_GATEWAY", "RPC_HOST", "RPC_TOKEN"}}) do
    assert(not os.getenv(key), key)
end
print(home)
{body}
""")
        self.game.chmod(0o700)

    def launch(self, *args):
        env = {
            "PATH": os.environ["PATH"], "TMPDIR": str(self.home), "HOME": str(self.home),
            "CFFIXED_USER_HOME": str(self.home), "RPC_PROFILES": str(self.home),
            "RPC_PHOTO_DIRECTORY": str(self.home), "RPC_CROP_CACHE": str(self.home),
            "RPC_ROSTER": str(self.marker), "RPC_ADMISSIONS": str(self.home),
            "RPC_DATABASE": "test", "RPC_GATEWAY": "test", "RPC_HOST": "test", "RPC_TOKEN": "test",
            "LUA_INIT": "error('inherited Lua settings')",
        }
        result = subprocess.run(
            [sys.executable, "-B", self.start, *args], cwd=self.home, env=env,
            capture_output=True, text=True, timeout=60,
        )
        self.assertEqual(list(self.home.iterdir()), [self.marker])
        self.assertEqual(self.marker.read_text(), "Testmarke")
        return result

    def test_no_start_options(self):
        self.fake_game("error('unexpected launch')")
        for option in ("server", "--lan", "--profiles", "--host", "--name", str(self.home)):
            with self.subTest(option=option):
                result = self.launch(option)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("ohne Argumente", result.stderr)
                self.assertFalse(result.stdout)

    def test_missing_build(self):
        result = self.launch()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("build/roleplaycity", result.stderr)

    def test_local_clients(self):
        # Exercise the actual defaults without loading the server or spawning clients.
        self.fake_game("""
os.ensureDirectory = function(path) return path == os.getenv("RPC_PROFILES") end
package.loaded["engine.server"] = {new = function(_, config)
    assert(config.host == "127.0.0.1" and not config.lan and config.characters)
    assert(config.profiles.directory == os.getenv("RPC_PROFILES"))
    return {host = {port = function() return config.port end}, sim = {players = {true}},
            serve = function(_, running) assert(not running()) end}
end}
process = {start = function(args)
    print(table.concat(args, " "))
    return {status = function() return 0 end}
end}
dofile("engine/main.lua")
""")
        result = self.launch()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines()[-2:], [
            f"client --game linden --name {name} --slot {slot} --host 127.0.0.1 --port 27180"
            for slot, name in enumerate(("Frank", "Mira"), 1)
        ])

    def test_failed_setup(self):
        self.fake_game("error('unexpected launch')")
        self.start.with_suffix(".lua").write_text("error('test')")
        result = self.launch()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Testfiguren", result.stderr)
        self.assertFalse(result.stdout)

    def test_failed_game(self):
        self.fake_game("os.exit(7)")
        self.assertEqual(self.launch().returncode, 7)

    def test_interrupt(self):
        self.fake_game("error('unexpected launch')")
        results = [subprocess.CompletedProcess([], 0), KeyboardInterrupt]
        with patch.object(sys, "argv", [str(self.start)]), patch("subprocess.run", side_effect=results) as run:
            with patch.object(sys, "stderr", io.StringIO()) as errors, self.assertRaises(SystemExit) as stopped:
                runpy.run_path(str(self.start), run_name="__main__")
        self.assertEqual(run.call_args.args[0], [self.game])
        self.assertEqual(stopped.exception.code, 130)
        self.assertEqual(errors.getvalue(), "Spielprobe abgebrochen.\n")
        self.assertFalse(Path(run.call_args.kwargs["env"]["HOME"]).exists())

    def test_two_fresh_rounds(self):
        homes = set()
        for line, club in [(2, "Velvet Finch"), (3, "Ruby Rooms")]:
            with self.subTest(club=club):
                self.fake_game(f'require("examples.klint.route")({line})')
                result = self.launch()
                self.assertEqual(result.returncode, 0, result.stderr)
                home, *stops = result.stdout.splitlines()
                self.assertEqual(Path(home).parent, self.home)
                homes.add(home)
                expected = ["Mist Wharf"]
                if (ROOT / "games/linden/klint/clubs/sites.lua").is_file():
                    expected.extend(["Aftercut", club])
                self.assertEqual(stops, expected)
        self.assertEqual(len(homes), 2)


if __name__ == "__main__":
    unittest.main()
