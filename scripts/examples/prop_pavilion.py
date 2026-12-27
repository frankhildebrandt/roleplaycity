"""A small open-sided timber pavilion replacing the game's 5.6 x 4.6 metre draft."""

import bpy

from house_mesh import Model
from house_palette import CEDAR, GOLD, IVORY, OAK, ROOF, materials


def collection(name):
    group = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(group)
    return group


def roof(model, level):
    model.box(ROOF, 0, 0, 4.03, 0.21, 4.6, 0.19)
    if level < 2:
        for side in (-1, 1):
            model.box(CEDAR, 0, side * 1.9, 2.93, 5.43, 0.2, 0.26)
    for sign in (-1, 1):
        model.beam(ROOF, 0, (0, 4), (sign * 2.8, 3), 4.6, 0.15)
        if level == 2:
            continue
        model.box(OAK, sign * 2.4, 0, 2.95, 0.21, 4.5, 0.25)
        for side in (-1, 1):
            model.beam(IVORY, side * 2.3, (0, 4), (sign * 2.8, 3), 0.09, 0.15)
            model.beam(OAK, side * 1.9, (sign * 2.4, 2.3), (sign * 1.74, 2.92), 0.14, 0.14)
        if level == 0:
            for i in range(-6, 7):
                model.beam(ROOF, i * 0.35, (0, 4.09), (sign * 2.79, 3.09), 0.05, 0.07)


def build():
    palette = materials()
    boxes = []
    for level in range(3):
        model = Model()
        roof(model, level)
        for x in (-2.4, 2.4):
            for y in (-1.9, 1.9):
                model.box(CEDAR, x, y, 1.53, 0.2, 0.2, 3.06)
                if level == 0:
                    boxes.append((x, y, 1.53, 0.2, 0.2, 3.06))
                    model.box(OAK, x, y, 0.17, 0.23, 0.23, 0.34)
                    model.box(GOLD, x, y, 0.37, 0.24, 0.24, 0.06)
                    model.box(GOLD, x, y, 2.75, 0.24, 0.24, 0.08)
        if level < 2:
            for y in (-1.9, 1.9):
                model.box(OAK, 0, y, 3.49, 0.1, 0.1, 0.91)
                model.disc(GOLD, 0, y, 3.47, 0.28, 0.18)
                model.disc(ROOF, 0, y, 3.47, 0.23, 0.20)
                if level == 0:
                    model.disc(IVORY, 0, y, 3.47, 0.13, 0.21, sides=4)
        model.emit(collection(f"LOD{level}"), palette)

    boxes.append((0, 0, 3.31, 5.6, 4.6, 0.96))
    for i, box in enumerate(boxes):
        model = Model()
        model.box(OAK, *box)
        model.emit(collection(f"COL_{i}"), palette)
