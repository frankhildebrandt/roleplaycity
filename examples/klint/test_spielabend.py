"""Exercise the actual terminal entry point with only synthetic surroundings."""

import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

START = Path(__file__).with_name("spielabend.py").resolve()
CLUBS = START.parents[2] / "games/linden/klint/clubs/sites.lua"


class Spielabend(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory(prefix="klint test ")
        self.addCleanup(directory.cleanup)
        self.home = Path(directory.name)
        self.marker = self.home / "profile-4a756c65.txt"
        self.marker.write_text("Testmarke")

    def launch(self, answers, *args):
        env = {
            "PATH": os.environ["PATH"], "TMPDIR": str(self.home), "HOME": str(self.home),
            "RPC_PROFILES": str(self.home), "RPC_ROSTER": str(self.marker),
            "LUA_INIT": "error('inherited Lua settings')",
        }
        result = subprocess.run(
            [sys.executable, "-B", START, *args], cwd=self.home, env=env,
            input=answers, capture_output=True, text=True, timeout=60,
        )
        self.assertEqual(list(self.home.iterdir()), [self.marker])
        self.assertEqual(self.marker.read_text(), "Testmarke")
        return result

    def test_no_start_options(self):
        for option in ("server", "--lan", "--profiles", "--name", str(self.home)):
            with self.subTest(option=option):
                result = self.launch("", option)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("ohne Argumente", result.stderr)
                self.assertFalse(result.stdout)

    def test_cancel(self):
        for answers in ("", "q\n"):
            result = self.launch(answers)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("Probe beendet.", result.stdout)
            self.assertNotIn("Mist Wharf", result.stdout)

    def test_two_fresh_rounds(self):
        for line, club in [(2, "Velvet Finch"), (3, "Ruby Rooms")]:
            with self.subTest(club=club):
                result = self.launch(f"falsch\n1\n2\n{line}\n1\n3\n")
                self.assertEqual(result.returncode, 0, result.stderr)
                out = result.stdout
                self.assertIn("angezeigten Ziffern", out)
                for name in ("Jule", "Finn"):
                    self.assertIn(f"{name} West · Lindenkai · 500,00 EUR", out)
                self.assertIn("Finn · Croissant · übrig 497,90 EUR", out)
                self.assertIn("Jule · Cappuccino · übrig 496,85 EUR", out)
                self.assertIn("Südhafen · Mit der Fähre nach Mist Wharf", out)
                if not CLUBS.is_file():
                    self.assertIn("Die Probe endet in Mist Wharf.", out)
                    continue
                for venue in ("Aftercut", club):
                    self.assertIn(f"{venue} · Zwei Plätze an der Theke", out)
                self.assertIn("Finn · Mineralwasser · übrig 495,40 EUR", out)
                self.assertEqual(out.count("Jule und Finn tanzen zusammen."), 2)
                self.assertIn("Feierabend", out)


if __name__ == "__main__":
    unittest.main()
