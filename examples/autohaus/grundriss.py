"""Blender 4.5 cutaway. Read the actual Lua placement and use one shared LOD0 mesh per ID."""

import subprocess
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
LUA = """
package.path = "./?.lua;./?/init.lua"
local objects = require("engine.world.objects").new(48, function() return 0 end)
require("games.linden.placements.autohaus")(objects, {x = 0, z = 0})
for _, item in ipairs(objects.all) do
    print(item.shape.id, item.x, item.y, item.z, item.yaw, item.scale)
end
"""


def cutaway(mesh, annex):
    """Keep the back walls, lintels and low window sills in the in-memory render."""
    bm = bmesh.new()
    bm.from_mesh(mesh)

    def hidden(x, y, z):
        if annex:
            return abs(x) > 7
        rear = y >= 15.55 or (x < -11.5 and y >= 11.68) or (x > 11.5 and y >= 13.8)
        return z > 4.38 or (z > .61 and not rear)

    remove = [v for v in bm.verts if hidden(*v.co)]
    bmesh.ops.delete(bm, geom=remove, context="VERTS")
    bm.to_mesh(mesh)
    bm.free()


def load(name):
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/objects" / name / "model.glb"))
    objects = list(bpy.context.selected_objects)
    mesh = next(obj.data for obj in objects if obj.name.startswith("LOD0"))
    for obj in objects:
        bpy.data.objects.remove(obj, do_unlink=True)
    if name in ("autohaus_halle", "autohaus_anbau"):
        cutaway(mesh, name == "autohaus_anbau")
    return mesh


def showroom(scene):
    meshes = {}
    output = subprocess.check_output(["luajit", "-e", LUA], cwd=ROOT, text=True)
    for line in output.splitlines():
        name, *values = line.split()
        x, y, z, yaw, scale = map(float, values)
        if y >= 3 or name in ("autohaus_pflaster", "autohaus_stele", "autohaus_ringlicht"):
            continue
        if name not in meshes:
            meshes[name] = load(name)
        obj = bpy.data.objects.new(name, meshes[name])
        obj.location = (x, -z, y)
        obj.rotation_euler.z = yaw
        obj.scale = (scale,) * 3
        scene.collection.objects.link(obj)


def render():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    showroom(scene)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -.12))
    background = bpy.data.materials.new("Seeglas")
    background.diffuse_color = (.52, .69, .65, 1)
    bpy.context.object.data.materials.append(background)
    scene.world = bpy.data.worlds.new("Himmel")
    scene.world.color = (.73, .85, 1)
    bpy.ops.object.light_add(type="SUN", location=(0, 0, 12))
    sun = bpy.context.object
    sun.rotation_euler = Vector((7, 9, -15)).to_track_quat("-Z", "Y").to_euler()
    sun.data.energy = 2.85
    sun.data.angle = .18
    bpy.ops.object.camera_add(location=(6, -29, 82))
    camera = scene.camera = bpy.context.object
    camera.rotation_euler = (Vector((.12, 10.11, .78)) - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = 36.3
    scene.render.engine = "CYCLES"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.view_settings.exposure = -.25
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.render.resolution_x = 1620
    scene.render.resolution_y = 1116
    scene.render.resolution_percentage = 100
    scene.render.image_settings.color_mode = "RGB"
    scene.render.image_settings.compression = 85
    scene.render.filepath = str(ROOT / "build/autohaus/bilder/grundriss.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    render()
