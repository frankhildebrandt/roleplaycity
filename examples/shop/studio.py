"""Render selected game assets in Blender, with all scene positions from Lua."""

import subprocess
import sys
from pathlib import Path

import bpy
from mathutils import Vector

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

from cutaway import cut_shell

SCENE = bpy.context.scene
HIDDEN = {
    "shop_ausleger", "shop_emblem", "shop_schriftzug", "shop_markise", "shop_pendelleuchte",
    "shop_wandlampe", "shop_oeffnungszeiten", "shop_bild_hafen", "shop_wegweiser",
    "shop_buerotuer", "shop_wctuer", "polizei_deckenlicht", "polizei_zellenlicht",
    "polizei_spiegel", "motel_handtuchhalter", "krankenhaus_spender", "shop_waschhinweis",
}


def load_mesh(name):
    path = ROOT / "assets/objects" / name / "model.glb"
    bpy.ops.import_scene.gltf(filepath=str(path))
    objects = list(bpy.context.selected_objects)
    mesh = next(obj.data for obj in objects if obj.name.startswith("LOD0"))
    for obj in objects:
        bpy.data.objects.remove(obj, do_unlink=True)
    mesh.name = name
    return mesh


def place(data, xyz, yaw=0, scale=1):
    obj = bpy.data.objects.new(data.name, data)
    obj.location = xyz
    obj.rotation_euler.z = yaw
    obj.scale = (scale,) * 3
    SCENE.collection.objects.link(obj)
    return obj


def slab(name, centre, size, colour, radius):
    bpy.ops.mesh.primitive_cube_add(size=1, location=centre)
    obj = bpy.context.object
    obj.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    material = bpy.data.materials.new(name)
    material.diffuse_color = (*colour, 1)
    obj.data.materials.append(material)
    edge = obj.modifiers.new("Edge", "BEVEL")
    edge.width = radius
    edge.segments = 3


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def studio():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    SCENE.world.use_nodes = True
    SCENE.world.node_tree.nodes["Background"].inputs[0].default_value = (.78, .87, 1, 1)
    bpy.ops.object.light_add(type="SUN", location=(-7, -4, 17))
    sun = bpy.context.object
    aim(sun, (0, 4.25, .8))
    sun.data.energy = 2.25
    sun.data.angle = .18
    sun.data.color = (1, .84, .64)
    bpy.ops.object.camera_add()
    SCENE.camera = bpy.context.object
    SCENE.camera.data.type = "ORTHO"


def render(name, eye, target, span, height):
    SCENE.camera.location = eye
    aim(SCENE.camera, target)
    SCENE.camera.data.ortho_scale = span
    SCENE.render.engine = "CYCLES"
    SCENE.cycles.samples = 20
    SCENE.cycles.max_bounces = 4
    SCENE.cycles.use_denoising = True
    SCENE.render.resolution_x = 1920
    SCENE.render.resolution_y = height
    SCENE.render.resolution_percentage = 100
    SCENE.render.image_settings.color_mode = "RGB"
    SCENE.render.image_settings.compression = 95
    SCENE.render.dither_intensity = 0
    SCENE.view_settings.view_transform = "AgX"
    SCENE.view_settings.look = "AgX - Medium High Contrast"
    SCENE.render.filepath = str(ROOT / f"build/shop/screens/{name}.png")
    bpy.ops.render.render(write_still=True)


def shop():
    studio()
    slab("Sea", (0, 7.2, -.431), (120, 120, .26), (.53, .717, .716), .042)
    slab("Base", (0, 7.2, -.167), (14.415, 19.215, .26), (.049, .161, .20), .042)
    process = subprocess.run(["luajit", "examples/shop/instances.lua"], cwd=ROOT, check=True,
                             text=True, capture_output=True)
    meshes, overhead = {}, []
    for line in process.stdout.splitlines():
        name, *values = line.split()
        x, y, z, yaw, scale = map(float, values)
        if name not in meshes:
            meshes[name] = load_mesh(name)
        obj = place(meshes[name], (x, y, z), yaw, scale)
        if name in HIDDEN or (name == "shop_bild_deich" and y > 10):
            overhead.append(obj)
        if name == "shop_pendelleuchte":
            light = bpy.data.lights.new("Pendant", "POINT")
            light.color = (1, .77, .52)
            light.energy = 68
            light.shadow_soft_size = .21
            overhead.append(place(light, (x, y, z - .04)))
    render("modell", (13, -22, 14.8), (0, 6.15, 2.15), 23.4, 1344)
    for obj in overhead:
        obj.hide_render = True
    cut_shell(meshes["shop_laden"])
    cut_shell(meshes["shop_anbau"], wing=True)
    render("grundriss", (6, -17.5, 53), (0, 7.05, .72), 21.3, 1920)


def assortment():
    """Present a single copy of each loose product at its real relative scale."""
    studio()
    slab("Studio", (0, 0, -.183), (16, 16, .2), (.57, .77, .764), .024)
    slab("Plinth", (0, 0, -.043), (1.456, .616, .08), (.022, .084, .132), .013)
    slab("Lower", (0, 0, -.011), (1.466, .624, .022), (.79, .55, .28), .005)
    slab("Upper", (0, .151, .058), (1.429, .29, .116), (.032, .245, .271), .008)
    slab("Top", (0, .15, .12), (1.446, .299, .02), (.92, .71, .4), .005)
    for name, x, angle in (("kaffee", -.566, .19), ("muesli", -.357, -.082), ("milch", -.157, .16),
                           ("nudeln", .03, -.12), ("kakao", .241, .14), ("apfelsaft", .432, -.06),
                           ("wasser", .593, .084)):
        place(load_mesh("shop_" + name), (x, .145, .13), angle)
    for name, x, y, angle in (("tee", -.588, -.148, .173), ("konfituere", -.414, -.162, .01),
                              ("joghurt", -.24, -.13, .112), ("beerenjoghurt", -.045, -.16, -.09),
                              ("salz", .126, -.126, .125), ("orange", .33, -.16, 0),
                              ("birne", .462, -.12, -.46), ("apfel", .582, -.176, .725)):
        place(load_mesh("shop_" + name), (x, y, 0), angle)
    render("sortiment", (.21, -3.48, 1.44), (0, 0, .139), 1.714, 928)


if __name__ == "__main__":
    shop()
    assortment()
