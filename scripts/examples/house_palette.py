"""Original tileable surfaces for the visitor house, generated in Blender's Python."""

import bpy
import numpy as np


CEDAR, STONE, OAK, IVORY = "Larch", "Granite", "Oak", "Ivory"
ROOF, GLASS, GOLD, LEAF = "Verdigris", "LakeGlass", "Honey", "Fern"


def timber(u, v):
    """Eight horizontal planks with grain bending around a knot on each board."""
    row, y = np.floor(v * 8), v * 8 % 1
    x = (u + row * 0.382) % 1
    radius = np.hypot((x - 0.5) * 6, y - 0.53)
    wave = 0.46 * np.sin(x * 12.566 + row) + 0.25 * np.sin(x * 25.133)
    grain = np.sin(y * 65 + wave * 2 + 5.2 * np.exp(-radius * 6)) * 0.035
    knot = np.exp(-radius * 7) * (0.32 - 0.1 * np.cos(radius * 65))
    shade = 0.94 + np.sin(row * 1.75) * 0.065 + grain - knot
    shade += (y > 0.92) * 0.09 - (y < 0.07) * 0.22
    return shade[..., None] * [191, 123, 74]


def granite(u, v):
    """Rough-cut masonry with staggered joints, varied courses and chamfered edges."""
    row, y = np.floor(v * 5), v * 5 % 1
    x = (u * 5 + row * 0.54) % 5
    stone = np.floor(x) + row * 5
    noise = np.sin(138 * u + 20 * v) * np.sin(113 * v - 50 * u)
    dx, dy = np.abs(x % 1 - 0.5), np.abs(y - 0.5)
    edge = np.maximum(np.maximum(dx, dy), dx + dy - 0.39) + noise * 0.021
    shade = 0.98 + np.sin(stone * 17) * 0.14 + noise * 0.035
    shade += (edge > 0.403) * np.where(y < 0.5, -0.15, 0.13)
    return np.where(edge > 0.466, 0.53, shade)[..., None] * [159, 151, 137]


def surface(name, recipe):
    width, height = 512, 256
    v, u = np.mgrid[:height, :width]
    rgb = recipe((u + 0.5) / width, (v + 0.5) / height)
    rgba = np.ones((height, width, 4), dtype=np.float32)
    rgba[:, :, :3] = np.clip(rgb / 255, 0, 1)
    image = bpy.data.images.new(name, width, height, alpha=False)
    image.pixels.foreach_set(rgba.ravel())
    image.file_format = "PNG"
    image.pack()
    return image


def material(name, color, recipe=None):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    shader = nodes["Principled BSDF"]
    shader.inputs["Roughness"].default_value = 0.32 if name == GLASS else 0.79
    rgb = bytes.fromhex(color)
    mat.diffuse_color = [(value / 255) ** 2.2 for value in rgb] + [1]
    if recipe:
        texture = nodes.new("ShaderNodeTexImage")
        texture.location = (-610, 190)
        texture.image = surface(name, recipe)
        mat.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    else:
        shader.inputs["Base Color"].default_value = mat.diffuse_color
    return mat


def materials():
    return {
        CEDAR: material(CEDAR, "b07549", timber),
        STONE: material(STONE, "9e9286", granite),
        OAK: material(OAK, "624334"),
        IVORY: material(IVORY, "f3e5c7"),
        ROOF: material(ROOF, "31675d"),
        GLASS: material(GLASS, "45687b"),
        GOLD: material(GOLD, "e6a14a"),
        LEAF: material(LEAF, "7b984c"),
    }
