"""Check which files an upload leaves out."""

import hashlib
import io
import json
import os
import tempfile
import unittest
import urllib.error
from pathlib import Path
from unittest.mock import Mock
from zipfile import ZipFile

import publish

FILES = {
    "darwin-arm64": {"client/darwin-arm64/roleplaycity": b"mac"},
    "windows-amd64": {"client/windows-amd64/roleplaycity.exe": b"windows"},
    "linux-amd64": {"roleplaycity-gate": b"gate", "world/engine/main.lua": b"new", "world/assets/tree.glb": b"tree"},
}


def checksum(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


class PublishTest(unittest.TestCase):
    def setUp(self):
        fixture = tempfile.TemporaryDirectory()
        self.addCleanup(fixture.cleanup)
        self.addCleanup(os.chdir, os.getcwd())
        os.chdir(Path(__file__).parent.parent)
        self.folder = Path(fixture.name)
        for platform, files in FILES.items():
            with ZipFile(self.folder / f"{platform}.zip", "w") as archive:
                for name, data in files.items():
                    archive.writestr(name, data)

    def combine(self, live):
        output = self.folder / "release.zip"
        publish.combine(self.folder, output, publish.unchanged(self.folder, live))
        with ZipFile(output) as archive:
            return {name: archive.read(name) for name in archive.namelist()}

    def test_sends_everything_to_an_older_receiver(self):
        self.assertEqual(self.combine({}), {name: data for files in FILES.values() for name, data in files.items()})

    def test_leaves_out_only_identical_world_files(self):
        live = {
            "world/engine/main.lua": checksum(b"old"),
            "world/assets/tree.glb": checksum(b"tree"),
            "world/assets/removed.glb": checksum(b"removed"),
            "roleplaycity-gate": checksum(b"gate"),
        }
        sent = self.combine(live)
        self.assertEqual(next(iter(sent)), "reused.json")
        self.assertEqual(json.loads(sent.pop("reused.json")), {"world/assets/tree.glb": checksum(b"tree")})
        self.assertNotIn("world/assets/tree.glb", sent)
        self.assertEqual(sent["world/engine/main.lua"], b"new")
        self.assertEqual(sent["roleplaycity-gate"], b"gate")

    def test_asks_the_server(self):
        http = Mock()
        http.open.return_value = io.BytesIO(b'{"world/LICENSE": "sum"}')
        self.assertEqual(publish.online(http), {"world/LICENSE": "sum"})
        for code in (404, 405):
            http.open.side_effect = urllib.error.HTTPError("", code, "", None, None)
            self.assertEqual(publish.online(http), {})
        http.open.side_effect = urllib.error.HTTPError("", 500, "", None, None)
        with self.assertRaises(urllib.error.HTTPError):
            publish.online(http)


if __name__ == "__main__":
    unittest.main()
