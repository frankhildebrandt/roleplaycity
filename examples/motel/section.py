"""Actual ground-floor plan, room detail and complete model. Blender 4.5, Cycles."""

import subprocess
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build/motel/screens"
HIDDEN = {"leuchtschild", "wappen", "rezeptionsschild", "vorhaenge", "pendelleuchte",
          "wandleuchte", "handtuchhalter", "gesims", "hallengesims", "kuechenschild",
          "blumenkasten", "wegweiser_west", "wegweiser_ost"}
CUTS = {"halle": (.32, .337), "zimmermodul": (.32, .337), "badwand": (-3.29, .806),
        "laubengang": (.12, 0), "vorhalle": (.12, 0), "pfeiler": (.45, 0),
        "tuer": (.56, 0), "dusche": (2.31, 0)}


def finish(name, rgb):
    material = bpy.data.materials.new(name)
    material.diffuse_color = (*rgb, 1)
    return material


def section(mesh, cap, height, pitch):
    """Cut only the presentation copy. Close section edges with a plain cap."""
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=.00001)
    result = bmesh.ops.bisect_plane(bm, geom=[*bm.verts, *bm.edges, *bm.faces],
                                    plane_co=(0, 0, height), plane_no=(0, -pitch, 1),
                                    clear_outer=True)
    edges = [e for e in result["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_boundary]
    mesh.materials.append(cap)
    for face in bmesh.ops.holes_fill(bm, edges=edges)["faces"]:
        face.material_index = len(mesh.materials)-1
    bm.to_mesh(mesh)
    bm.free()


def load(name, cap):
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/objects" / name / "model.glb"))
    objects = list(bpy.context.selected_objects)
    main = next(o for o in objects if o.name.startswith("LOD0"))
    for obj in objects:
        if obj != main:
            bpy.data.objects.remove(obj, do_unlink=True)
    main.name = name
    key = name.removeprefix("motel_")
    if cap and key in CUTS:
        section(main.data, cap, *CUTS[key])
    return main


def hidden(key, x, y, z):
    if z >= 3.84 or key in HIDDEN or key.startswith("nummer_"):
        return True
    if key == "strandrose" and y < -11:
        return True
    return key == "rettungsring" and abs(x) < 9 and y < 1


def equipment(cut):
    cap = finish("Section", (.88, .75, .55)) if cut else None
    prototypes = {}
    rows = subprocess.check_output(["luajit", "examples/motel/section.lua"], cwd=ROOT, text=True)
    for row in rows.splitlines():
        name, *numbers = row.split()
        x, y, z, yaw, scale = map(float, numbers)
        key = name.removeprefix("motel_")
        if cut and hidden(key, x, y, z):
            continue
        if name in prototypes:
            obj = prototypes[name].copy()
            bpy.context.collection.objects.link(obj)
        else:
            obj = prototypes[name] = load(name, cap)
        obj.location = (x, y, z)
        obj.rotation_mode = "XYZ"
        obj.rotation_euler.z = yaw
        obj.scale = (scale, scale, scale)


def plinth(location, dimensions, color, radius):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(finish("Display", color))
    bevel = obj.modifiers.new("Edge", "BEVEL")
    bevel.width, bevel.segments = radius, 4


def aim(obj, point):
    obj.rotation_euler = (Vector(point) - obj.location).to_track_quat("-Z", "Y").to_euler()


def light(at, power, size, color):
    bpy.ops.object.light_add(type="AREA", location=at)
    lamp = bpy.context.object
    lamp.data.energy, lamp.data.size, lamp.data.color = power, size, color
    aim(lamp, (0, 0, 1))


def render(scene, name, eye, target, span):
    scene.camera.location = eye
    aim(scene.camera, target)
    scene.camera.data.ortho_scale = span
    scene.render.filepath = str(BUILD / (name + ".png"))
    bpy.ops.render.render(write_still=True)


def room_pair(scene):
    """Isolate rooms 01 and 02 with their entrance deck at the original Lua coordinates."""
    for obj in scene.objects:
        x, y, _ = obj.location
        if obj.type == "MESH":
            obj.hide_render = not (-21.5 < x < -10.72 and -11.53 < y < -.87)
    plinth((-15.85, -6.12, -.12), (10.4, 10.96, .22), (.79, .715, .555), .095)
    plinth((-15.85, -6.12, -.37), (10.6, 11.16, .32), (.028, .179, .189), .096)
    plinth((-15.85, -6.12, -.57), (100, 100, .077), (.36, .558, .563), .022)
    scene.render.resolution_x, scene.render.resolution_y = 1800, 1560
    render(scene, "schnitt", (7.2, -6.12, 27), (-16.45, -6.12, .72), 12.33)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    cut = "--exterior" not in sys.argv
    equipment(cut)
    plinth((0, 0, -.12), (43.8, 24.9, .22), (.79, .715, .555), .095)
    plinth((0, 0, -.37), (44.03, 25.13, .32), (.028, .179, .189), .096)
    plinth((0, 0, -.57), (200, 200, .077), (.36, .558, .563), .022)
    scene.world = bpy.data.worlds.new("Sky")
    scene.world.color = (.51, .625, .77)
    light((-12, -16, 23), 14350, 11.6, (1, .84, .64))
    light((16, -3, 21), 8310, 13, (.79, .905, 1))
    bpy.ops.object.camera_add()
    scene.camera = bpy.context.object
    scene.camera.data.type = "ORTHO"
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = "Khronos PBR Neutral"
    scene.render.resolution_x, scene.render.resolution_y = 2240, 1344
    BUILD.mkdir(parents=True, exist_ok=True)
    if cut:
        render(scene, "grundriss", (0, -4.1, 62), (0, 0, .74), 46.9)
        room_pair(scene)
    else:
        render(scene, "modell", (-11, -61, 30), (0, 0, 3.58), 52.15)


if __name__ == "__main__":
    main()
