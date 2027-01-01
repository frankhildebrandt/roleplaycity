"""Loose groceries. The origin of each package is the centre of its base."""

import greenware as gw
from PIL import Image, ImageDraw

from labels import BERRY, LABELS, back, label
from model import BRASS, CREAM, FOAM, METAL, NAVY, RED, SEA, WHITE
from wrappers import side_panel, wrap


def carton(m, key, width, depth, height):
    paper = LABELS[key][0]
    m.paint("etikett", label(key))
    m.paint("inhalt", back(key))
    m.paint("seite", side_panel(key))
    m.eased(paper, (0, 0, height / 2), (width, depth, height), .003)
    for sign in (-1, 1):
        m.print("seite", (sign * (width / 2 + .0007), 0, height / 2),
                depth - .006, height - .006, "fine", (0, 0, 90 * sign))
    m.print("etikett", (0, -depth / 2 - .0006, height / 2), width - .005, height - .005)
    m.print("inhalt", (0, depth / 2 + .0006, height / 2), width * .92, height * .92,
            "fine", (0, 0, 180))
    if key in ("tee", "kakao", "muesli"):
        m.box(LABELS[key][2], (0, 0, height), (width - .009, .008, .002), "fine")


def fold(m, width, depth, z, colour, seam):
    points = [(x, y, h) for x in (-width / 2, width / 2)
              for y, h in ((-depth / 2, z), (depth / 2, z), (0, z + .039))]
    m.add(colour, gw.mesh(points, [(0, 3, 5), (0, 5, 2), (1, 2, 5), (1, 5, 4), (0, 2, 1), (3, 4, 5)]),
          group="detail")
    m.box(seam, (0, 0, z + .044), (width + .002, .009, .014), "detail")


def milk(m):
    carton(m, "milch", .092, .089, .187)
    fold(m, .092, .089, .187, WHITE, FOAM)
    cap = gw.revolve([(.017, 0), (.017, .004), (.015, .005), (.015, .013), (.013, .015)], sides=16)
    m.add(SEA, cap, (.018, -.022, .206), "fine", turn=(41, 0, 0))


def bag(m, key, width, depth, height):
    carton(m, key, width, depth, height)
    fold(m, width, depth, height, LABELS[key][0], LABELS[key][2])
    for side in (-1, 1):
        m.box(LABELS[key][2], (side * width / 2, 0, height / 2), (.003, .008, height - .01), "fine")


def container(m, key, colour, profile, low, high, cap=None, neck=False):
    """Use one continuous printed surface, including the shoulder, seal and cap. "neck" keeps the shoulder without one."""
    radius, height = max(r for r, _ in profile), max(h for _, h in profile)
    outline = [(0, 0), *profile, (0, profile[-1][1])]
    m.paint("wrap", wrap(key, outline, colour, low, high, cap))
    m.lathe("wrap", (0, 0, 0), outline, "fine", sides=16)
    if cap or neck:
        middle = [(0, 0), (radius, 0), (radius, .176), (.022, height), (0, height)]
        m.lathe(colour, (0, 0, 0), [(radius, 0), (radius, .179), (0, height)], "far", sides=5)
    else:
        middle = [(0, 0), profile[0], (radius, height), (0, height)]
        m.lathe(colour, (0, 0, 0), [profile[0], (radius, height)], "far", sides=4)
    m.lathe("wrap", (0, 0, 0), middle, "mid", sides=6)


BODY = [(.039, 0), (.047, .007), (.049, .016), (.049, .168), (.046, .182), (.026, .207), (.019, .219)]


def bottle(m, key, glass, cap):
    profile = [*BODY, (.019, .232), (.022, .234), (.022, .256), (.019, .259)]
    container(m, key, glass, profile, .031, .162, cap)


def open_bottle(m, key, glass):
    """The same bottle without its cap, with the thread around the neck and a mouth one can look into."""
    profile = [*BODY, (.022, .221), (.022, .224), (.018, .226), (.018, .239), (.014, .239), (.014, .212)]
    container(m, key, glass, profile, .031, .162, neck=True)


def jar(m):
    container(m, "konfituere", BERRY, [(.046, 0), (.054, .009), (.054, .102), (.049, .115)],
              .017, .1)
    m.lathe(RED, (0, 0, 0), [(.055, .109), (.055, .125), (.052, .1295)], "fine")
    m.disc(BRASS, (0, 0, .111), .056, .005, "fine", sides=16)
    lid = Image.new("RGB", (72, 72), RED)
    d = ImageDraw.Draw(lid)
    for x in range(0, 72, 12):
        d.rectangle((x, 0, x + 5, 71), "#FF9285")
        d.rectangle((0, x, 71, x + 5), CREAM)
    m.paint("karo", lid)
    m.print("karo", (0, 0, .13), .102, .102, "fine", (-90, 0, 0), circle=True)


def salt(m):
    container(m, "salz", FOAM, [(.042, 0), (.044, .005), (.044, .16)], .017, .144)
    m.lathe(NAVY, (0, 0, 0), [(.046, .149), (.046, .162), (.043, .165)], "fine")
    m.disc(METAL, (0, 0, .006), .045, .007, "fine", sides=16)
    m.disc(WHITE, (.019, 0, .166), .012, .003, "fine")
    for x, y in ((.015, -.004), (.015, .004), (.023, 0)):
        m.disc(NAVY, (x, y, .1676), .002, .0005, "fine", sides=6)


def yoghurt(m, key):
    paper = LABELS[key][0]
    container(m, key, WHITE, [(.042, 0), (.046, .005), (.059, .099)], .006, .092)
    m.disc(paper, (0, 0, .101), .065, .009, "fine", sides=20)
    m.disc(METAL, (0, 0, .096), .066, .004, "fine", sides=20)
    m.box(paper, (.057, 0, .103), (.043, .035, .003), "fine", edge=.001)
    m.paint("lid", label(key))
    m.print("lid", (0, 0, .106), .112, .112, "fine", (-90, 0, 0), circle=True)
