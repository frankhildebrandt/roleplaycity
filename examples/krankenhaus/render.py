"""Studio renders of the imported GLBs at their Lua positions."""

import argparse
from pathlib import Path
import subprocess
import sys

import bpy
from mathutils import Vector

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CUT = {"krankenhaus_" + key for key in ("dach", "ostdach", "emblem", "leuchte", "vordach", "schriftzug")}


def model(name):
    """Keep the original materials and LOD0 mesh. All copies share that mesh."""
    path = ROOT / "assets/objects" / name / "model.glb"
    bpy.ops.import_scene.gltf(filepath=str(path), merge_vertices=False)
    parts = {obj.name: obj for obj in bpy.context.selected_objects}
    item = parts.pop("LOD0")
    for obj in parts.values():
        bpy.data.objects.remove(obj, do_unlink=True)
    item.name = name
    return item


def stage(lua):
    rows = subprocess.check_output([lua, str(HERE / "stage.lua")], cwd=ROOT, text=True)
    models, cut = {}, []
    for line in rows.splitlines():
        name, *numbers = line.split()
        x, y, z, yaw, scale = map(float, numbers)
        if name in models:
            obj = models[name].copy()
            bpy.context.scene.collection.objects.link(obj)
        else:
            obj = models[name] = model(name)
        obj.location = x, -z, y
        obj.rotation_mode = "XYZ"
        obj.rotation_euler = (0, 0, yaw)
        obj.scale = (scale,) * 3
        if name in CUT:
            cut.append(obj)
    return cut


def platform(location, dimensions, colour, bevel):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    edge = obj.modifiers.new("Edge", "BEVEL")
    edge.width, edge.segments = bevel, 4
    material = bpy.data.materials.new("Studio")
    material.diffuse_color = (*colour, 1)
    obj.data.materials.append(material)


def light(location, strength, size, colour):
    bpy.ops.object.light_add(type="AREA", location=location)
    obj = bpy.context.object
    obj.data.energy, obj.data.shape, obj.data.size = strength, "DISK", size
    obj.data.color = colour
    obj.rotation_euler = (Vector((0, 4, 1)) - obj.location).to_track_quat("-Z", "Y").to_euler()


def setup(samples, width):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 5
    scene.render.resolution_x = width
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.world = bpy.data.worlds.new("Coastal sky")
    scene.world.use_nodes = True
    scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.73, .86, 1, 1)
    scene.world.node_tree.nodes["Background"].inputs[1].default_value = .79
    platform((2.88, 3.40, -.25), (27.84, 19.7, .5), (.31, .495, .258), .20)
    platform((2.88, 3.40, -.56), (27.99, 19.85, .36), (.92, .791, .562), .165)
    platform((0, 3.40, -.992), (260, 260, .50), (.495, .680, .699), .12)
    light((-12, -9, 23), 7700, 7, (1, .84, .66))
    light((10, 0, 15), 2300, 12, (.74, .88, 1))
    bpy.ops.object.camera_add()
    scene.camera = bpy.context.object
    scene.camera.data.type = "ORTHO"
    return scene


def capture(scene, path, position, target, span, aspect):
    cam = scene.camera
    cam.location = position
    cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()
    if span:
        cam.data.ortho_scale = span
    else:
        cam.data.type = "PERSP"
        cam.data.lens = 31
    scene.render.resolution_y = round(scene.render.resolution_x / aspect)
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build/krankenhaus/renders")
    parser.add_argument("--lua", default="luajit")
    parser.add_argument("--width", type=int, default=1680)
    parser.add_argument("--samples", type=int, default=32)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
    args.out.mkdir(parents=True, exist_ok=True)
    scene = setup(args.samples, args.width)
    cut = stage(args.lua)
    capture(scene, args.out / "klinik.png", (19, -33, 17), (2.88, 3.3, 2.10), 36.3, 1.76)
    for obj in cut:
        obj.hide_render = True
    capture(scene, args.out / "grundriss.png", (3.17, .11, 42), (2.88, 3.42, 1.07), 31.7, 1.35)
    capture(scene, args.out / "behandlung.png", (-6.69, 6.56, 1.56), (-4.99, 9.78, .956), None, 1.40)


if __name__ == "__main__":
    main()
