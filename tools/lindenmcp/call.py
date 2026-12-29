"""Call the solo lab over stdio. Keep screenshots in its private build directory."""
import base64
import json
import os
from pathlib import Path
import selectors
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build"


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
        if not self.reply.select(12):
            raise TimeoutError(method)
        response = json.loads(self.process.stdout.readline())
        if response.get("id") != self.seq or "error" in response:
            raise RuntimeError(response)
        return response["result"]


def call(name, arguments):
    cmd = [BUILD / "lindenmcp", "-project", ROOT, "-game", BUILD / "roleplaycity"]
    env = dict(os.environ, LOCALAPPDATA=str(BUILD / "solo"))
    with subprocess.Popen(cmd, cwd=ROOT, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True) as process:
        client = MCP(process)
        try:
            client.send("initialize", protocolVersion="2025-11-25", capabilities={},
                        clientInfo={"name": "Lua-Labor", "version": "1"})
            client.send("notifications/initialized")
            if name == "tools":
                return json.dumps(client.send("tools/list")["tools"], indent=2, ensure_ascii=False)
            result = client.send("tools/call", name=name, arguments=arguments)
            item = result["content"][0]
            if result.get("isError"):
                raise SystemExit(item["text"])
            if item["type"] == "image" and item["mimeType"] == "image/png":
                folder = BUILD / "labor"
                folder.mkdir(exist_ok=True)
                with tempfile.NamedTemporaryFile(dir=folder, prefix="mcp-", suffix=".png", delete=False) as image:
                    image.write(base64.b64decode(item["data"], validate=True))
                    return image.name
            return item["text"]
        finally:
            process.stdin.close()
            process.wait(timeout=5)


if __name__ == "__main__":
    print(call(sys.argv[1] if len(sys.argv) > 1 else "linden_status",
               json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}))
