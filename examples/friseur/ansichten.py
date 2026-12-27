"""Render the actual offline Lua placement with Blender 4.5 in background mode."""

import argparse
import subprocess
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
LUA = """
package.path = "./?.lua;./?/init.lua;" .. package.path
local objects = require("engine.world.objects").new(48, function() return 0 end)
require("games.linden.placements.friseur")(objects, {x = 0, z = 0})
for _, item in ipairs(objects.all) do
    print(item.shape.id, item.x, item.y, item.z, item.yaw, item.scale)
end
"""
VIEWS = {
    "fassade": ((3.87, -13.1, 2.26), (0, .7, 2.51), 29),
    "eingang": ((0, 1.23, 1.62), (0, 6.93, 1.06), 16),
    "platz": ((1.01, 3.343, 1.587), (5.07, 5.981, 1.04), 23),
    "empfang": ((.34, .94, 1.61), (3.91, 2.57, 1.06), 24),
    "bank": ((-1.42, 3.88, 1.62), (-5.61, 2.14, 1.048), 29),
    "becken": ((.52, 7.212, 1.637), (0, 11.35, 1.124), 23),
    "stuhl": ((3.72, 3.23, 1.412), (4.98, 4.51, .674), 28),
    "werkzeug": ((5.716, 6.285, 1.56), (6.425, 6.42, .94), 22),
    "kasse": ((2.676, 1.206, 1.73), (3.432, 2.425, 1.219), 36),
    "bedienung": ((3.863, 3.484, 1.598), (3.515, 2.506, 1.249), 33),
    "personal": ((-3.368, 9.939, 1.637), (-5.23, 11.98, 1.091), 18),
    "wc": ((3.09, 10.105, 1.634), (5.369, 12.261, 1.051), 18),
    "seite": ((16, -5, 6.15), (0, 5.73, 1.84), 29),
    "hinten": ((-6, 27, 4.1), (0, 11.6, 1.95), 31),
    "stuhl_vorn": ((5.868, 3.383, 1.403), (4.906, 4.456, .573), 19),
    "waschschale": ((2.004, 10.434, 1.769), (1.131, 11.273, .914), 33),
    "schnitt": ((3.87, -9.34, 54), (0, 6.65, .82), 27.65),
}


def load(name, level):
    """Import one shared mesh per ID and remove the other levels from the render."""
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/objects" / name / "model.glb"))
    objects = list(bpy.context.selected_objects)
    mesh = next(obj.data for obj in objects if obj.name.startswith(f"LOD{level}"))
    for obj in objects:
        bpy.data.objects.remove(obj, do_unlink=True)
    return mesh


def populate(scene, level):
    meshes = {}
    output = subprocess.check_output(["luajit", "-e", LUA], cwd=ROOT, text=True)
    for line in output.splitlines():
        name, *values = line.split()
        x, y, z, yaw, scale = map(float, values)
        if name not in meshes:
            meshes[name] = load(name, level)
        obj = bpy.data.objects.new(name, meshes[name])
        obj.location = (x, -z, y)
        obj.rotation_euler.z = yaw
        obj.scale = (scale,) * 3
        scene.collection.objects.link(obj)
        if name == "friseur_leuchte":
            light = bpy.data.lights.new(name, "POINT")
            light.energy, light.color, light.shadow_soft_size = 92, (1, .84, .61), .34
            fixture = bpy.data.objects.new("Licht", light)
            fixture.location = (x, -z, y-.16)
            scene.collection.objects.link(fixture)


def cutaway(scene):
    """Retain the room divisions but clip the roof and the high shopfront."""
    for obj in scene.objects:
        if obj.name.startswith("friseur_haus"):
            mesh = bmesh.new()
            mesh.from_mesh(obj.data)
            bmesh.ops.bisect_plane(mesh, geom=[*mesh.verts, *mesh.edges, *mesh.faces],
                                   plane_co=(0, 0, 2.526), plane_no=(0, 0, 1), clear_outer=True)
            remove = [v for v in mesh.verts if v.co.y < .8 and v.co.z > .62]
            bmesh.ops.delete(mesh, geom=remove, context="VERTS")
            mesh.to_mesh(obj.data)
            mesh.free()
        elif obj.type == "MESH" and (obj.location.y < .7 or obj.location.z >= 2.56):
            obj.hide_render = True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("views", nargs="*")
    parser.add_argument("--output", type=Path, default=ROOT / "build/friseur/bilder")
    parser.add_argument("--level", type=int, default=0, choices=range(3))
    parser.add_argument("--width", type=int, default=1280)
    parser.add_argument("--samples", type=int, default=12)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    args.output.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    populate(scene, args.level)
    bpy.ops.mesh.primitive_plane_add(size=220, location=(0, 0, -.006))
    pavement = bpy.data.materials.new("Sand")
    pavement.diffuse_color = (.43, .39, .313, 1)
    bpy.context.object.data.materials.append(pavement)
    scene.world = bpy.data.worlds.new("Himmel")
    scene.world.color = (.67, .808, .92)
    bpy.ops.object.light_add(type="SUN", location=(0, -8, 12))
    sun = bpy.context.object
    sun.rotation_euler = Vector((-6, 8, -15)).to_track_quat("-Z", "Y").to_euler()
    sun.data.energy = 2.24
    sun.data.angle = .137
    bpy.ops.object.camera_add()
    camera = scene.camera = bpy.context.object
    scene.render.engine = "CYCLES"
    scene.cycles.samples = args.samples
    scene.cycles.use_denoising = True
    scene.render.resolution_x = args.width
    scene.render.resolution_y = round(args.width*.61)
    scene.render.resolution_percentage = 100
    scene.render.image_settings.color_mode = "RGB"
    scene.view_settings.look = "AgX - Medium High Contrast"
    for name in sorted(args.views or VIEWS, key=lambda view: view == "schnitt"):
        eye, target, lens = VIEWS[name]
        camera.location = eye
        camera.rotation_euler = (Vector(target)-camera.location).to_track_quat("-Z", "Y").to_euler()
        camera.data.lens = lens
        if name == "schnitt":
            cutaway(scene)
            camera.data.type = "ORTHO"
            camera.data.ortho_scale = lens
        scene.render.filepath = str(args.output.resolve() / f"{name}.png")
        bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
