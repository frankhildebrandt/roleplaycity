"""Optional orthographic studies. Blender 4.5 in background mode, LuaJIT on PATH."""

import subprocess
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/polizei/screens"
# Frame width, centre North, camera offset, aspect, rendered pixels.
SHOTS = {
    "stadt": (24.5, 6.95, (1, -14, 30), 1.015, 1624),
    "personal": (19.8, 5.6, (1, -14, 31), 1.385, 1756),
    "leitung": (19.8, 5.6, (1, -14, 31), 1.385, 1756),
    "trakt": (16.59, 3.26, (3.6, -18, 30), 1.49, 1710),
    "land": (17.85, 2.32, (1, -14, 30), 1.27, 1524),
    "posten": (14.2, 1.16, (1, -14, 30), 1.27, 1524),
    "platz": (63, 10.1, (-2, -38, 14), 2.1, 2160),
}
SHELLS = {"polizei_stadtwache", "polizei_landwache", "polizei_miniposten",
          "polizei_treppe", "polizei_dienstetage", "polizei_leitungsetage", "polizei_wc_tuer", "polizei_aussentuer",
          "polizei_zellentrakt", "polizei_zellenfront", "polizei_zellentuer", "polizei_sichtschutz"}


def material(name, colour):
    paint = bpy.data.materials.new(name)
    paint.diffuse_color = (*colour, 1)
    paint.roughness = .88
    return paint


def cut(mesh, height):
    """Slice the imported shell only. The game meshes on disk remain intact."""
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.bisect_plane(bm, geom=[*bm.verts, *bm.edges, *bm.faces],
                           plane_co=(0, 0, height), plane_no=(0, 0, 1), clear_outer=True)
    rim = [v for v in bm.verts if abs(v.co.z - height) < .0001]
    bmesh.ops.remove_doubles(bm, verts=rim, dist=.00005)
    edges = [e for e in bm.edges if all(abs(v.co.z - height) < .0001 for v in e.verts)]
    mesh.materials.append(material("Schnitt", (.042, .114, .153)))
    for face in bmesh.ops.holes_fill(bm, edges=edges)["faces"]:
        face.material_index = len(mesh.materials)-1
    bm.to_mesh(mesh)
    bm.free()


def load(name, view, z):
    path = ROOT / "assets/objects" / name / "model.glb"
    bpy.ops.import_scene.gltf(filepath=str(path), loglevel=40)
    near = bpy.data.objects["LOD0"]
    for level in ("LOD1", "LOD2"):
        bpy.data.objects.remove(bpy.data.objects[level], do_unlink=True)
    near.name = name
    if view == "trakt":
        if name == "polizei_zellentrakt":
            cut(near.data, 3.114)
    elif view != "platz" and name in SHELLS:
        cut(near.data, 1.075-z)
    return near


def assemble(scene, view):
    command = ["luajit", str(Path(__file__).with_name("plan.lua")), view]
    rows = subprocess.check_output(command, cwd=ROOT, text=True).splitlines()
    prototypes = {}
    for row in rows:
        name, *numbers = row.split()
        x, y, z, yaw, scale = map(float, numbers)
        if view == "trakt" and (name == "polizei_zellenlicht" or
                                (x < 1 and name in ("polizei_gewahrsam", "polizei_ausgang"))):
            continue
        section = view not in ("platz", "trakt")
        if section and (z > 1.07 or name in ("polizei_flagge", "polizei_stele")):
            continue
        key = name, z < 0
        if key in prototypes:
            item = prototypes[key].copy()
            scene.collection.objects.link(item)
        else:
            item = prototypes[key] = load(name, view, z)
        item.location = x, y, z
        item.rotation_mode = "XYZ"
        item.rotation_euler.z = yaw
        item.scale = (scale,)*3
        if name in ("polizei_deckenlicht", "polizei_zellenlicht"):
            bpy.ops.object.light_add(type="POINT", location=(x, y, z-.12))
            bulb = bpy.context.object.data
            bulb.energy, bulb.color, bulb.shadow_soft_size = 95, (1, .83, .67), .33


def render(view):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    assemble(scene, view)
    ground = -3.86 if view in ("personal", "leitung") else -.006
    bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 0, ground))
    bpy.context.object.data.materials.append(material("Grund", (.49, .665, .625)))
    scene.world = bpy.data.worlds.new("Himmel")
    scene.world.color = (.65, .76, .9)
    bpy.ops.object.light_add(type="SUN", rotation=(.46, -.58, -.37))
    sun = bpy.context.object.data
    sun.energy, sun.angle, sun.color = 3.4, .14, (1, .88, .68)
    width, north, offset, aspect, pixels = SHOTS[view]
    east = {"stadt": 1.13, "trakt": .62}.get(view, 0)
    target = Vector((east, north, {"platz": 4.7, "trakt": 1.4}.get(view, .45)))
    bpy.ops.object.camera_add(location=target + Vector(offset))
    scene.camera = camera = bpy.context.object
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.type, camera.data.ortho_scale = "ORTHO", width
    scene.render.engine = "CYCLES"
    scene.cycles.samples, scene.cycles.use_denoising = 24, True
    scene.cycles.max_bounces = 5
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.resolution_x, scene.render.resolution_y = pixels, round(pixels/aspect)
    scene.render.image_settings.color_mode = "RGB"
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = str(OUT / ("miniatur.png" if view == "platz" else "schnitt_" + view + ".png"))
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True, parents=True)
    for name in (sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else SHOTS):
        render(name)
