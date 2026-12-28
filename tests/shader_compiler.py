"""Exercise the actual offline tools without depending on the current renderer's pass list."""

import json
import subprocess
import sys
import tempfile
import unittest
import zlib
from pathlib import Path


COMPILER = Path(__file__).resolve().parents[1] / "scripts/shaders/compile.py"


class ShaderCompiler(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.source = self.root / "source"
        self.source.mkdir()
        self.output = self.root / "shaders/gpu"
        self.report = self.root / "layout.txt"

    def build(self, *args, error=None):
        command = [sys.executable, COMPILER, "--source", self.source, "--output", self.output,
                   "--report", self.report, *args]
        result = subprocess.run(command, capture_output=True, text=True, timeout=30)
        if error is None:
            self.assertEqual(result.returncode, 0, result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(error, result.stderr)

    def reflect(self, name):
        command = ["spirv-cross", self.output / (name + ".spv"), "--reflect"]
        return json.loads(subprocess.check_output(command))

    def test_includes_defines_and_varyings(self):
        (self.source / "parts").mkdir()
        (self.source / "parts/input.glsl").write_text('#include "point.glsl"\nin vec3 vertexPosition;\n')
        (self.source / "parts/point.glsl").write_text("layout(location = 6) in vec2 point;\n")
        (self.source / "hud.vs").write_text("""#version 330
#ifdef RPC_GPU
#include "parts/input.glsl"
#endif
out vec2 uv; flat out int tag;
void main() {
    gl_Position = vec4(vertexPosition, 1);
    uv = point;
    tag = gl_VertexID + gl_InstanceID;
}
""")
        (self.source / "hud.fs").write_text("""#version 330
#ifndef RPC_GPU
#include "opengl-only.glsl"
#endif
flat in int tag; in vec2 uv;
layout(location = 0) out vec4 color;
out vec2 secondary;
void main() { color = vec4(uv, tag, RPC_GPU); secondary = uv; }
""")
        self.build()
        vs, fs = self.reflect("hud.vs"), self.reflect("hud.fs")
        self.assertEqual(vs["entryPoints"], [{"name": "main", "mode": "vert"}])
        self.assertEqual(fs["entryPoints"], [{"name": "main", "mode": "frag"}])
        self.assertEqual({i["name"]: i["location"] for i in vs["inputs"]}, {"point": 6, "vertexPosition": 0})
        self.assertCountEqual(vs["outputs"], fs["inputs"])
        self.assertEqual({i["name"]: i["location"] for i in fs["outputs"]}, {"color": 0, "secondary": 1})
        self.assertIn("float4 secondary [[color(1)]]", (self.output / "hud.fs.metal").read_text())

    def test_bindings_preserve_unused_slots_and_align_uniforms(self):
        (self.source / "light.fs").write_text("""#version 330
layout(std140) uniform Unused { float ignored; };
layout(std430) readonly buffer Cells { uvec4 cells[]; };
uniform sampler2D first;
uniform sampler2D activeMap;
uniform sampler2D last;
layout(std140) readonly buffer Scale { vec4 factors[16]; };
uniform mat4 basis;
uniform vec3 tint;
uniform int cell;
uniform bool enabled;
out vec4 color;
void main() {
    vec2 uv = vec2(cells[cell].xy);
    color = enabled ? basis * texture(activeMap, uv) * factors[cell] : vec4(tint, 1);
}
""")
        self.build()
        fs = self.reflect("light.fs")
        self.assertCountEqual([(t["set"], t["binding"]) for t in fs["textures"]], [(2, 0), (2, 1), (2, 2)])
        self.assertCountEqual([(t["set"], t["binding"]) for t in fs["ssbos"]], [(2, 3), (2, 4)])
        self.assertCountEqual([(u["set"], u["binding"]) for u in fs["ubos"]], [(3, 0), (3, 1)])
        msl = (self.output / "light.fs.metal").read_text()
        for token in ("activeMap [[texture(1)]]", "[[sampler(1)]]", "[[buffer(1)]]", "[[buffer(2)]]"):
            self.assertIn(token, msl)
        self.assertRegex(msl, r"device Scale& \w+ \[\[buffer\(3\)\]\]")
        report = self.report.read_text()
        for field in ("bytes=84  push=96", "+  76  int cell", "+  80  uint enabled", "array_stride=16"):
            self.assertIn(field, report)
        header, row = (self.output / "bindings.txt").read_text().splitlines()
        self.assertEqual(header, "RPC_GPU 1")
        prefix, spirv, metal = row.rsplit(" ", 2)
        self.assertEqual(prefix, "light.fs 3 0 2 2")
        for suffix, checksum in (("spv", spirv), ("metal", metal)):
            data = (self.output / f"light.fs.{suffix}").read_bytes()
            self.assertEqual(zlib.crc32(data, zlib.crc32(prefix.encode())), int(checksum))

    def test_shared_vertex_stage_and_shadow_samplers(self):
        (self.source / "world.vs").write_text("""#version 330
in vec3 vertexPosition;
out vec3 offset;
out vec3 normal;
out vec4 tint;
void main() {
    offset = vertexPosition;
    normal = vec3(0, 1, 0);
    tint = vec4(1);
    gl_Position = vec4(offset, 1);
}
""")
        (self.source / "cover.fs").write_text("""#version 330
in vec4 tint;
in vec3 offset;
out vec2 cover;
void main() { cover = vec2(offset.y, tint.a); }
""")
        (self.source / "depth.fs").write_text("#version 330\nvoid main() {}\n")
        (self.source / "world.fs").write_text("""#version 330
in vec3 offset;
in vec3 normal;
in vec4 tint;
uniform sampler2DArrayShadow shadowMap;
uniform sampler2DArray shadowDepth;
layout(std140) readonly buffer Lamps { vec4 light[255]; };
layout(std140) readonly buffer Cells { uvec4 cells[]; };
out vec4 color;
void main() {
    float depth = texture(shadowDepth, offset).r;
    color = tint * light[cells[0].x] * texture(shadowMap, vec4(normal, depth));
}
""")
        self.build()
        outputs = self.reflect("world.vs")["outputs"]
        self.assertCountEqual(outputs, self.reflect("world.fs")["inputs"])
        self.assertCountEqual([v for v in outputs if v["name"] != "normal"], self.reflect("cover.fs")["inputs"])
        self.assertFalse(self.reflect("depth.fs").get("inputs"))
        report = self.report.read_text()
        self.assertRegex(report, r"sampler 0  shadowMap .*type=sampler2DArrayShadow\n")
        self.assertRegex(report, r"sampler 1  shadowDepth .*type=sampler2DArray\n")
        self.assertIn("storage 0  Lamps  set=2 binding=2", report)
        self.assertIn("storage 1  Cells  set=2 binding=3  metal=buffer(1)  bytes=0+16*N", report)
        records = [row.rsplit(" ", 2)[0] for row in (self.output / "bindings.txt").read_text().splitlines()[1:]]
        self.assertEqual(records, ["cover.fs 0 0 0 0", "depth.fs 0 0 0 0", "world.fs 2 0 2 0", "world.vs 0 0 0 0"])

    def test_reproducibility_check_and_failed_rebuild(self):
        source = '#version 330\n#include "shade.glsl"\nvoid main() { color = shade; }\n'
        (self.source / "custom.fs").write_text(source)
        (self.source / "shade.glsl").write_text("out vec4 color; const vec4 shade = vec4(1);\n")
        self.build()
        original = {p.name: p.read_bytes() for p in self.output.iterdir()}
        self.source = self.source.rename(self.root / "another checkout")
        (self.source / "custom.fs").write_bytes(source.replace("\n", "\r\n").encode())
        self.build("--check")
        stale = self.output / "old.vs.metal"
        stale.write_text("obsolete")
        self.build("--check", error="old.vs.metal")
        stale.unlink()
        (self.source / "shade.glsl").write_text("out vec4 color; const vec4 shade = vec4(0);\n")
        self.build("--check", error="custom.fs.spv")
        (self.source / "z.fs").write_text('#version 330\n#include "absent.glsl"\n')
        self.build(error="absent.glsl")
        self.assertEqual(original, {p.name: p.read_bytes() for p in self.output.iterdir()})

    def test_vertex_storage_buffer_after_a_full_uniform_slot(self):
        (self.source / "lights.vs").write_text("""#version 450
layout(std140) uniform Frame { vec4 values[256]; };
layout(std140) readonly buffer Lights { vec4 positions[767]; };
void main() { gl_Position = positions[766] + values[255]; }
""")
        self.build()
        vs = self.reflect("lights.vs")
        self.assertEqual([(u["set"], u["binding"], u["block_size"]) for u in vs["ubos"]], [(1, 0, 4096)])
        self.assertEqual([(b["set"], b["binding"], b["block_size"]) for b in vs["ssbos"]], [(0, 0, 12272)])
        metal = (self.output / "lights.vs.metal").read_text()
        self.assertRegex(metal, r"device Lights& \w+ \[\[buffer\(1\)\]\]")

    def test_resource_limits_are_checked_before_publishing(self):
        cases = [
            ("uniform vec4 data[257];", "4096 per uniform slot"),
            ("uniform sampler2DMS depth;", "cannot bind multisample textures"),
            ("".join(f"uniform sampler2D s{i};\n" for i in range(17)), "16 textures"),
            ("".join(f"layout(std140) uniform B{i} {{ int v{i}; }};\n" for i in range(5)), "4 ubos"),
            ("layout(std140, set=1, binding=0) uniform Bad { int value; };", "set 3"),
            ("layout(location = 8) out vec4 invalidColor;", "fragment output"),
        ]
        for declaration, error in cases:
            with self.subTest(error=error):
                (self.source / "invalid.fs").write_text(f"#version 330\n{declaration}\nvoid main() {{}}\n")
                self.build(error=error)
                self.assertFalse(self.output.exists())


if __name__ == "__main__":
    unittest.main()
