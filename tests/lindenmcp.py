"""Exercise the stdio MCP against a hidden game client, a disposable source copy and a private mailbox."""
import base64
import runpy
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]


Client = runpy.run_path(str(ROOT / "tools/lindenmcp/call.py"))["MCP"]


class MCP(Client):
    def screenshot(self):
        data = self.send("tools/call", name="linden_screenshot", arguments={})
        assert not data.get("isError"), data
        image, = data["content"]
        assert image["type"] == "image" and image["mimeType"] == "image/png"
        png = base64.b64decode(image["data"], validate=True)
        assert png.startswith(b"\x89PNG\r\n\x1a\n") and png.endswith(b"IEND\xae\x42\x60\x82")
        assert len(png) > 8192
        return png

    def tool(self, tool, fail=False, **args):
        data = self.send("tools/call", name="linden_" + tool, arguments=args)
        assert bool(data.get("isError")) == fail, data
        return data["content"][0]["text"]


def initialize(client):
    client.send("initialize", protocolVersion="2025-11-25", capabilities={},
                clientInfo={"name": "Lindenholm test", "version": "1"})
    client.send("notifications/initialized")
    tools = {t["name"] for t in client.send("tools/list")["tools"]}
    allowed = ("list status preview check preview_stop reset save_location lua_reload lua_event "
               "model_reload nearby lua_save_location screenshot map_reload").split()
    assert tools == {"linden_" + name for name in allowed}


def exercise(client, project):
    call = client.tool
    assert "freischalten" in call("lua_reload", True, id="lotse")
    client.screenshot()
    assert "Solo-Labor" in call("map_reload", True)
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


def exercise_lab(client, project):
    call = client.tool
    folder = project / "packages/lotse"
    source, place = folder / "labor.lua", folder / "place.lua"
    original, anchor = source.read_text(), place.read_text()
    assert "bank@" in call("nearby", radius=40)
    assert "höchstens" not in call("lua_reload", id="lotse", at="file")
    client.screenshot()
    assert "open=true" in call("lua_event", name="use")
    before = call("status").splitlines()[1]
    assert "neu geladen" in call("map_reload")
    after = call("status")
    assert before in after and "open=true" in after
    client.screenshot()
    source.write_text("return function(\n")
    assert "labor.lua" in call("lua_reload", True, id="lotse")
    assert "open=true" in call("status")
    source.write_text(original.replace("Durchfahrt schließen", "Poller hochfahren"))
    assert "Poller hochfahren" in call("lua_reload", id="lotse", at="ahead")
    assert "open=true" in call("status")
    assert "Diff" in call("lua_save_location", True, id="lotse", before="stale")
    assert "place.lua" in call("lua_save_location", id="lotse", before=anchor)
    assert place.read_text() != anchor
    source.write_text(original)
    assert "geändert" in call("lua_save_location", True, id="lotse", before=place.read_text())
    obj = project / "assets/objects/baudi_hof_poller"
    assert "3 LOD" in call("model_reload", id=obj.name)
    bank = ROOT / "assets/objects/bank"
    shutil.copyfile(bank / "manifest.lua", obj / "manifest.lua")
    assert "Manifest" in call("model_reload", True, id=obj.name)
    assert "open=true" in call("status")
    shutil.copyfile(bank / "model.glb", obj / "model.glb")
    assert "3 LOD" in call("model_reload", id=obj.name)
    (obj / "model.glb").write_bytes(b"partial")
    call("model_reload", True, id=obj.name)
    assert "GLB baudi_hof_poller" in call("status")
    assert "storm=true" in call("lua_event", name="storm", value="on")
    call("reset")
    assert "GLB " not in call("status")
    fresh = obj.parent / "lab_new_bench"
    shutil.copytree(bank, fresh)
    assert "3 LOD" in call("model_reload", id=fresh.name)
    assert "lab_new_bench · " in call("status")
    client.screenshot()
    source.write_text('return function(w) w.prop("demo","lab_new_bench") end')
    assert "1 Modelle" in call("lua_reload", id="lotse")
    client.screenshot()
    call("reset")
    assert "GLB " not in call("status")
    print("PASS PNG screenshots, map and Lua reload, state, events, placement, GLB swap, new ID, rollback")


def run(build, work, mode):
    home = work / "test-werkstatt"
    channel = home / ".roleplaycity/linden/werkstatt"
    for name in ("engine", "games"):
        (work / name).symlink_to(ROOT / name, target_is_directory=True)
    shutil.copytree(ROOT / "packages/tiedje", work / "packages/tiedje")
    shutil.copytree(ROOT / "packages/lotse", work / "packages/lotse")
    model = Path("assets/objects/baudi_hof_poller")
    shutil.copytree(ROOT / model, work / model)
    game = build / "roleplaycity"
    shutil.copy2(game, work)
    args = [game, "check3d", mode, work, channel]
    env = dict(os.environ, HOME=str(home), LOCALAPPDATA=str(home), SDL_AUDIO_DRIVER="dummy")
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
                    client = MCP(editor)
                    initialize(client)
                    (exercise if mode == "packages" else exercise_lab)(client, work)
                finally:
                    editor.stdin.close()
                assert editor.wait(timeout=5) == 0
                assert set(channel.iterdir()) == {channel / "ready"}
        finally:
            if channel.exists():
                (channel / "done").touch()
        assert player.wait(timeout=30) == 0


if __name__ == "__main__":
    target = Path(sys.argv[1] if len(sys.argv) > 1 else "build-gpu").resolve()
    for module in ("packages", "labor"):
        with tempfile.TemporaryDirectory() as isolated:
            run(target, Path(isolated), module)
