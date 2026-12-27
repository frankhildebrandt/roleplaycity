"""Loose groceries. The origin of each package is the centre of its base."""

from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from labels import BERRY, LABELS, back, label
from model import BRASS, CREAM, FOAM, METAL, NAVY, RED, SEA, WHITE


def carton(m, key, width, depth, height):
    paper, _, accent = LABELS[key][:3]
    m.paint("etikett", label(key))
    m.paint("inhalt", back(key))
    m.box(paper, (0, 0, height / 2), (width, depth, height))
    m.print("etikett", (0, -depth / 2 - .0006, height / 2), width, height)
    m.print("inhalt", (0, depth / 2 + .0006, height / 2), width * .92, height * .92,
            "fine", (0, 0, 180))
    m.box(accent, (0, 0, height * .135), (width + .002, depth - .001, .008), "fine")
    m.box(accent, (0, 0, height - .004), (width + .002, depth - .001, .006), "fine")


def fold(m, width, depth, z, colour, seam):
    points = [(x, y, h) for x in (-width / 2, width / 2)
              for y, h in ((-depth / 2, z), (depth / 2, z), (0, z + .039))]
    m.add(colour, gw.mesh(points, [(0, 3, 5), (0, 5, 2), (1, 2, 5), (1, 5, 4), (0, 2, 1), (3, 4, 5)]),
          group="detail")
    m.box(seam, (0, 0, z + .044), (width + .002, .009, .014), "detail")


def milk(m):
    carton(m, "milch", .092, .089, .187)
    fold(m, .092, .089, .187, WHITE, FOAM)
    m.add(SEA, gw.cylinder(.016, .013, sides=10), (.018, -.022, .206), "fine", turn=(41, 0, 0))


def bag(m, key, width, depth, height):
    carton(m, key, width, depth, height)
    fold(m, width, depth, height, LABELS[key][0], LABELS[key][2])
    for side in (-1, 1):
        m.box(LABELS[key][2], (side * width / 2, 0, height / 2), (.003, .011, height - .01), "fine")


def band(m, key, low, high, radius, top_radius=None):
    """Match the label to the facets of a twelve-sided bottle, jar or tub."""
    top_radius = top_radius or radius
    m.paint("band", label(key))
    m.paint("rueckseite", back(key))
    points, uv, faces = [], [], []
    for i in range(5):
        a = (i - 2) * pi / 6
        for v, r, h in ((1, radius, low), (0, top_radius, high)):
            points.append(((r + .0009) * sin(a), -(r + .0009) * cos(a), h))
            uv.append((i / 4, v))
        j = i * 2
        if i:
            faces.extend([(j - 2, j, j + 1), (j - 2, j + 1, j - 1)])
    shape = gw.mesh(points, faces, uv0=uv)
    m.add("band", shape, group="fine")
    m.add("rueckseite", shape, group="fine", turn=(0, 0, 180))


def proxy(m, colour, width, height):
    """Use a printed block for distant round containers, then drop the label."""
    m.box(colour, (0, 0, height / 2), (width, width, height), "plain")
    m.print("band", (0, -width / 2 - .001, height / 2), width, min(height * .85, width * 1.4), "mid")


def bottle(m, key, glass, cap):
    m.lathe(glass, (0, 0, 0), [(.039, 0), (.048, .012), (.048, .174), (.021, .216),
                               (.019, .242)], "fine", sides=12)
    m.disc(cap, (0, 0, .246), .022, .026, "fine", sides=8)
    m.disc(CREAM, (0, 0, .227), .022, .007, "fine")
    m.disc(LABELS[key][0], (0, 0, .17), .049, .007, "fine")
    band(m, key, .032, .161, .048)
    proxy(m, glass, .078, .216)
    m.box(cap, (0, 0, .232), (.04, .04, .039), "mid")


def jar(m):
    m.lathe(BERRY, (0, 0, 0), [(.046, 0), (.054, .009), (.054, .105), (.049, .115)],
            "fine", sides=12)
    m.disc(RED, (0, 0, .12), .055, .019, "fine")
    m.disc(BRASS, (0, 0, .111), .056, .005, "fine")
    lid = Image.new("RGB", (72, 72), RED)
    d = ImageDraw.Draw(lid)
    for x in range(0, 72, 12):
        d.rectangle((x, 0, x + 5, 71), "#FF9285")
        d.rectangle((0, x, 71, x + 5), CREAM)
    m.paint("karo", lid)
    m.print("karo", (0, 0, .13), .106, .106, "fine", (-90, 0, 0), circle=True)
    band(m, "konfituere", .017, .1, .054)
    proxy(m, BERRY, .091, .128)


def salt(m):
    m.disc(FOAM, (0, 0, .08), .044, .16, "fine")
    m.disc(NAVY, (0, 0, .157), .046, .016, "fine")
    m.disc(METAL, (0, 0, .006), .045, .007, "fine")
    m.disc(WHITE, (.019, 0, .166), .012, .003, "fine", sides=8)
    band(m, "salz", .017, .144, .044)
    proxy(m, FOAM, .076, .16)


def yoghurt(m, key):
    paper = LABELS[key][0]
    m.lathe(WHITE, (0, 0, 0), [(.045, 0), (.059, .099)], "fine", sides=12)
    m.disc(paper, (0, 0, .101), .065, .009, "fine")
    m.disc(METAL, (0, 0, .096), .066, .004, "fine")
    m.box(paper, (.057, 0, .103), (.043, .035, .003), "fine")
    band(m, key, .005, .092, .0457, .058)
    m.print("band", (0, 0, .106), .112, .112, "fine", (-90, 0, 0), circle=True)
    proxy(m, paper, .098, .104)
