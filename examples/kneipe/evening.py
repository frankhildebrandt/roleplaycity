"""Optional Cycles stills and editable ensemble, using LOD0 of the actual game GLBs."""

import csv
from math import radians
from pathlib import Path
import sys

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "build/kneipe"
LAMPS = {"kneipe_haengelampe", "kneipe_wandlaterne", "kneipe_windlicht"}


def load(name):
    """Keep the original base colour. Only the offline scene adds glow and glossy highlights."""
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/objects" / name / "model.glb"))
    for obj in list(bpy.context.selected_objects):
        if obj.name.split(".")[0] == "LOD0":
            mesh = obj.data
        bpy.data.objects.remove(obj, do_unlink=True)
    mesh.name = name
    mat = mesh.materials[0]
    mat.name = name
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    shiny = name in {"kneipe_zapfanlage", "kneipe_kaigold", "kneipe_sanddorn", "kneipe_roter_priel",
                     "kneipe_wasserglas", "kneipe_pils"}
    bsdf.inputs["Roughness"].default_value = .265 if shiny else .64
    if name in LAMPS:
        color = bsdf.inputs["Base Color"].links[0].from_socket
        mask = nodes.new("ShaderNodeMath")
        mask.operation = "GREATER_THAN"
        mask.inputs[1].default_value = .76
        links.new(color, mask.inputs[0])
        bsdf.inputs["Emission Color"].default_value = (5, 2.45, .8, 1)
        links.new(mask.outputs[0], bsdf.inputs["Emission Strength"])
    return mesh


def link(name, data, position):
    obj = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(obj)
    obj.location = position
    return obj


def lamp(at, intensity, size):
    data = bpy.data.lights.new("Licht", "POINT")
    data.color = (1, .72, .446)
    data.energy = intensity
    data.shadow_soft_size = size
    link("Licht", data, at)


def assemble():
    meshes = {}
    with (WORK / "ensemble.csv").open() as source:
        for name, *values in csv.reader(source):
            x, y, z, yaw, scale = map(float, values)
            if name not in meshes:
                meshes[name] = load(name)
            item = link(name, meshes[name], (x, -z, y))
            item.rotation_euler.z = yaw
            item.scale = (scale,) * 3
            if name == "kneipe_haengelampe":
                lamp((x, -z, y - 1.08), 87, .28)
            elif name == "kneipe_wandlaterne":
                lamp(item.matrix_basis @ Vector((0, -.52, 0)), 66, .18)
            elif name == "kneipe_windlicht":
                lamp((x, -z, y + .218), 3.5, .087)
            elif name == "polizei_schreibtischlampe":
                lamp(item.matrix_basis @ Vector((0, -.158, .277)), 5.2, .081)
    bpy.ops.outliner.orphans_purge(do_recursive=True)
    bpy.ops.file.pack_all()


def setup(scene):
    scene.world = bpy.data.worlds.new("Blaue Stunde")
    scene.world.use_nodes = True
    sky = scene.world.node_tree.nodes.get("Background")
    sky.inputs["Color"].default_value = (.114, .271, .532, 1)
    sky.inputs["Strength"].default_value = .64
    sun = bpy.data.lights.new("Abendsonne", "SUN")
    sun.energy = 2.05
    sun.color = (1, .584, .291)
    sun.angle = radians(8)
    direction = Vector((.9, .46, -.19)).to_track_quat("-Z", "Y")
    link("Abendsonne", sun, (0, 0, 9)).rotation_euler = direction.to_euler()
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 48
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 5
    scene.render.resolution_x, scene.render.resolution_y = 1800, 1125
    scene.render.resolution_percentage = 45 if "--draft" in sys.argv else 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.view_settings.exposure = .1
    if "--draft" in sys.argv:
        scene.cycles.samples = 8


def camera(name, eye, target, lens):
    cam = link(name, bpy.data.cameras.new(name), eye)
    cam.data.lens = lens
    cam.rotation_euler = (Vector(target) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
    return cam


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    assemble()
    scene = bpy.context.scene
    setup(scene)
    overview = camera("Schankraum", (5.16, .671, 1.726), (-.46, 6.108, 1.353), 19)
    counter = camera("Tresen", (-3.85, 3.32, 1.45), (-.43, 6.71, 1.301), 20.5)
    office = camera("Büro", (-1.253, 11.754, 1.658), (1.087, 13.617, 1.254), 16.7)
    washroom = camera("WC", (-2.528, 11.719, 1.512), (-3.705, 13.979, 1.074), 15.8)
    plan = camera("Grundriss", (-.24, 6.51, 16), (-.24, 6.51, 0), 50)
    plan.data.type = "ORTHO"
    plan.data.sensor_fit = "VERTICAL"
    plan.data.ortho_scale = 17.55
    plan.data.clip_start = 14.35
    scene.camera = overview
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            area.spaces.active.region_3d.view_perspective = "CAMERA"
            area.spaces.active.shading.color_type = "TEXTURE"
    bpy.ops.wm.save_as_mainfile(filepath=str(WORK / "Kuttermond.blend"), compress=True)
    for name, cam in (("grundriss", plan), ("buero_abend", office), ("wc_abend", washroom),
                      ("abend", overview), ("ausschank", counter)):
        scene.camera = cam
        scene.render.resolution_x, scene.render.resolution_y = (1440, 1740) if cam == plan else (1800, 1125)
        scene.render.film_transparent = cam == plan
        scene.view_settings.exposure = .76 if cam == plan else .1
        scene.render.filepath = str(WORK / "screens" / (name + ".png"))
        bpy.ops.render.render(write_still=True)


main()
