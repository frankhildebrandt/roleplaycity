"""Check which files an upload leaves out."""

import hashlib
import io
import json
import os
import socket
import tempfile
import unittest
import urllib.error
from http.client import BadStatusLine, IncompleteRead
from pathlib import Path
from unittest.mock import Mock, patch
from zipfile import ZipFile

import publish

FILES = {
    "darwin-arm64": {"client/darwin-arm64/roleplaycity": b"mac"},
    "windows-amd64": {"client/windows-amd64/roleplaycity.exe": b"windows"},
    "linux-amd64": {"roleplaycity-gate": b"gate", "world/engine/main.lua": b"new", "world/assets/tree.glb": b"tree"},
}


def checksum(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def release(revision: str, sequence: int = 41_000_002) -> io.BytesIO:
    """What /healthz says about a running release."""
    return io.BytesIO(json.dumps({"revision": revision, "sequence": sequence}).encode())


def refusal(code: int) -> urllib.error.HTTPError:
    return urllib.error.HTTPError("", code, "", None, None)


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

    def publish(self, *answers):
        """Publish against these answers of the server, one per request. Returns how many it left over."""
        folder = self.folder / "incoming"
        folder.mkdir()
        for platform in FILES:
            (self.folder / f"{platform}.zip").rename(folder / f"{platform}.zip")
        web, now = Mock(), [0.0]
        answers = [io.BytesIO(b"{}"), io.BytesIO(b'{"value": "token"}'), *answers]
        web.open.side_effect = answers
        environment = {
            "GITHUB_SHA": "new",
            "GITHUB_RUN_NUMBER": "41",
            "GITHUB_RUN_ATTEMPT": "2",
            "ACTIONS_ID_TOKEN_REQUEST_URL": "https://id.actions.githubusercontent.com/token",
            "ACTIONS_ID_TOKEN_REQUEST_TOKEN": "secret",
        }
        with (
            patch.dict(os.environ, environment),
            patch("urllib.request.build_opener", return_value=web),
            patch("time.monotonic", lambda: now[0]),
            patch("time.sleep", lambda seconds: now.__setitem__(0, now[0] + seconds)),
        ):
            publish.publish(folder)
        upload = web.open.call_args_list[2]
        # The notice takes 300 s, both health checks up to 72 s. Unpacking needs the rest.
        self.assertGreaterEqual(upload.kwargs["timeout"], 600)
        return len(answers) - web.open.call_count

    def test_confirms_the_release(self):
        self.assertEqual(self.publish(io.BytesIO(b"new\n"), release("new")), 0)

    def test_asks_which_release_is_online_after_a_lost_connection(self):
        for error in (ConnectionResetError(), TimeoutError(), urllib.error.URLError("gone")):
            with self.subTest(error):
                self.setUp()
                online = [release("old"), refusal(502), release("new")]
                self.assertEqual(self.publish(error, *online), 0)

    def test_fails_when_the_lost_release_never_appears(self):
        with self.assertRaisesRegex(RuntimeError, "did not return this release"):
            self.publish(ConnectionResetError(), *(release("old") for _ in range(100)))

    def test_asks_which_release_is_online_without_a_clear_answer(self):
        for answer in (refusal(502), refusal(503), refusal(504), io.BytesIO(b"ne"), io.BytesIO(), IncompleteRead(b"n")):
            with self.subTest(answer):
                self.setUp()
                self.assertEqual(self.publish(answer, release("old"), release("new")), 0)

    def test_keeps_asking_after_a_broken_answer(self):
        for broken in (BadStatusLine(""), IncompleteRead(b"{"), io.BytesIO(b'{"revision": "ne')):
            with self.subTest(broken):
                self.setUp()
                self.assertEqual(self.publish(ConnectionResetError(), broken, release("new")), 0)

    def test_an_earlier_build_of_the_same_commit_is_no_success(self):
        with self.assertRaisesRegex(RuntimeError, "did not return this release"):
            self.publish(ConnectionResetError(), *(release("new", 41_000_001) for _ in range(100)))

    def test_does_not_wait_after_a_refusal(self):
        for code in (400, 401, 409, 413, 500):
            with self.subTest(code):
                self.setUp()
                with self.assertRaises(urllib.error.HTTPError):
                    self.publish(refusal(code))

    def test_keeps_a_silent_connection_open(self):
        listener = socket.create_server(("127.0.0.1", 0))
        self.addCleanup(listener.close)
        connection = publish.Connection("127.0.0.1", listener.getsockname()[1])
        connection._context = Mock(wrap_socket=lambda plain, server_hostname: plain)
        connection.connect()
        self.addCleanup(connection.close)
        self.assertNotEqual(connection.sock.getsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE), 0)


if __name__ == "__main__":
    unittest.main()
