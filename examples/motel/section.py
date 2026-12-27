"""Orthographic section through one reception, one double and one twin room. Blender 4.5."""

import subprocess
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build/motel/screens"
HIDDEN = {"leuchtschild", "wappen", "rezeptionsschild", "vorhaenge", "pendelleuchte",
          "wandleuchte", "handtuchhalter"}
CUTS = {"rezeption": (.32, .337), "zimmer": (.32, .337), "badwand": (-3.29, .806),
        "aussengang": (.12, 0), "stuetze": (.45, 0), "tuer": (.56, 0), "dusche": (2.31, 0)}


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
    if key in CUTS:
        section(main.data, cap, *CUTS[key])
    return main


def equipment():
    cap = finish("Section", (.88, .75, .55))
    prototypes = {}
    rows = subprocess.check_output(["luajit", "examples/motel/section.lua"], cwd=ROOT, text=True)
    for row in rows.splitlines():
        name, *numbers = row.split()
        x, y, z, yaw, scale = map(float, numbers)
        key = name.removeprefix("motel_")
        if key in HIDDEN or key.startswith("nummer_"):
            continue
        if key in {"kuestenbild", "rettungsring", "namenszug"} and y < 5:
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


def aim(obj):
    obj.rotation_euler = (Vector((0, 2.45, .91)) - obj.location).to_track_quat("-Z", "Y").to_euler()


def light(at, power, size, color):
    bpy.ops.object.light_add(type="AREA", location=at)
    lamp = bpy.context.object
    lamp.data.energy, lamp.data.size, lamp.data.color = power, size, color
    aim(lamp)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    equipment()
    plinth((0, 2.38, -.12), (18.9, 10.74, .22), (.79, .715, .555), .086)
    plinth((0, 2.38, -.324), (19.05, 10.895, .211), (.028, .179, .189), .082)
    plinth((0, 2.38, -.469), (170, 170, .077), (.39, .595, .59), .022)
    scene.world = bpy.data.worlds.new("Sky")
    scene.world.color = (.51, .625, .77)
    light((-6, -6, 12), 3380, 7.6, (1, .84, .64))
    light((9, 0, 11), 1770, 8, (.79, .905, 1))
    bpy.ops.object.camera_add(location=(1.67, -18.2, 30))
    scene.camera = bpy.context.object
    aim(scene.camera)
    scene.camera.data.type = "ORTHO"
    scene.camera.data.ortho_scale = 22.8
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = "Khronos PBR Neutral"
    scene.render.resolution_x, scene.render.resolution_y = 1920, 1152
    BUILD.mkdir(parents=True, exist_ok=True)
    scene.render.filepath = str(BUILD / "schnitt.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
