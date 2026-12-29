"""Exercise the stdio MCP against a hidden game client, a disposable source copy and a private mailbox."""
import json
import os
from pathlib import Path
import selectors
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]


class MCP:
    def __init__(self, process):
        self.process, self.seq = process, 0
        self.reply = selectors.DefaultSelector()
        self.reply.register(process.stdout, selectors.EVENT_READ)

    def send(self, method, **params):
        self.seq += 1
        query = {"jsonrpc": "2.0", "method": method, "params": params}
        notify = method.startswith("notifications/")
        if not notify:
            query["id"] = self.seq
        print(json.dumps(query), file=self.process.stdin, flush=True)
        if notify:
            return
        assert self.reply.select(12), method
        response = json.loads(self.process.stdout.readline())
        assert response["id"] == self.seq and "error" not in response, response
        return response["result"]

    def tool(self, tool, fail=False, **args):
        data = self.send("tools/call", name="linden_" + tool, arguments=args)
        assert bool(data.get("isError")) == fail, data
        return data["content"][0]["text"]


def exercise(client, project):
    client.send("initialize", protocolVersion="2025-11-25", capabilities={},
                clientInfo={"name": "Lindenholm test", "version": "1"})
    client.send("notifications/initialized")
    tools = {t["name"] for t in client.send("tools/list")["tools"]}
    allowed = "list status preview check preview_stop reset save_location".split()
    assert tools == {"linden_" + name for name in allowed}
    call = client.tool
    assert "tiedje" in call("list")
    assert "Ungültige" in call("check", True, id="../tiedje")
    source = project / "packages" / "tiedje"
    place, main = source / "place.lua", source / "main.lua"
    original = place.read_text()
    assert "Revision 0" in call("status")
    assert original.strip() in call("check", id="tiedje")
    assert "testen" in call("save_location", True, id="tiedje", before=original)
    for at in ("file", "feet", "aim", "ahead"):
        assert "Nur lokal" in call("preview", id="tiedje", at=at)
        assert "angezeigt" in call("status")
    before = main.read_text()
    main.write_text("return { broken")
    assert "main.lua" in call("preview", True, id="tiedje")
    assert "angezeigt" in call("status")
    main.write_text(before.replace("Cappuccino", "Kaffee"))
    assert "geändert" in call("save_location", True, id="tiedje", before=original)
    main.write_text(before)
    assert "Diff" in call("save_location", True, id="tiedje", before="stale")
    assert place.read_text() == original
    assert "place.lua" in call("save_location", id="tiedje", before=original)
    assert place.read_text() != original
    assert call("check", id="tiedje").split("\n\n", 1)[1] in call("preview", id="tiedje")
    assert "unbekannt" in call("preview_stop", True, id="tiedje")
    call("reset")
    assert "Vorschau" not in call("status")
    print("PASS stdio MCP, camera, four placements, invalid source, version check, diff, save and reset")


def run(build, work):
    home = work / "test-werkstatt"
    channel = home / ".roleplaycity/linden/werkstatt"
    for name in ("engine", "games"):
        (work / name).symlink_to(ROOT / name, target_is_directory=True)
    shutil.copytree(ROOT / "packages/tiedje", work / "packages/tiedje")
    game = build / "roleplaycity"
    shutil.copy2(game, work)
    args = [game, "check3d", "packages", work, channel]
    env = dict(os.environ, HOME=str(home), SDL_AUDIO_DRIVER="dummy")
    with subprocess.Popen(args, cwd=ROOT, env=env) as player:
        try:
            end = time.monotonic() + 50
            while not (channel / "ready").exists():
                assert player.poll() is None and time.monotonic() < end, "Client not ready"
                time.sleep(0.05)
            cmd = [build / "lindenmcp", "-project", work, "-game", work / game.name]
            with subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  text=True, cwd=work, env=env) as editor:
                try:
                    exercise(MCP(editor), work)
                finally:
                    editor.stdin.close()
                assert editor.wait(timeout=5) == 0
        finally:
            if channel.exists():
                (channel / "done").touch()
        assert player.wait(timeout=30) == 0


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as isolated:
        run(Path(sys.argv[1] if len(sys.argv) > 1 else "build-gpu").resolve(), Path(isolated))
