"""One small surface set for the extinguisher, its dial and the matching wall plaque."""

from functools import cache
from math import cos, radians, sin

import numpy as np
from PIL import Image, ImageDraw

from frachtatlas import Atlas, Region, noise

BODY = Region(16, 8, 480, 340)
SIGN, DIAL = Region(8, 360, 144, 144), Region(168, 360, 128, 128)
RED, GRIP, BRASS, HOSE, CLIP = (Region(x, 360, 32, 64) for x in range(312, 504, 40))
LEVER = Region(312, 436, 192, 68)
IVORY, INK = "#fff9e6", "#202933"


def enamel(atlas):
    """Wrap chipped paint around the shell and collect dust against the moulded base."""
    rng = np.random.default_rng(8158)
    shape = 340, 480
    y, x = np.indices(shape)
    mottling = noise(rng, shape, (8, 2))
    dust = np.exp(-abs(y-310)/15)*np.clip(.46+.23*mottling, 0, 1)
    scratches = Image.new("L", shape[::-1])
    pen = ImageDraw.Draw(scratches)
    for _ in range(45):
        a, b = rng.integers((10, 23), (465, 320))
        pen.line((a, b, a+rng.integers(-9, 12), b+rng.integers(-5, 6)), int(rng.integers(60, 220)))
    chip = np.asarray(scratches)/255
    shade = 3*mottling+noise(rng, shape, (42, 17))*5-17*np.cos(x*np.pi/240)
    shade += 18*np.exp(-((y-28)/8)**2)-34*np.exp(-y/10)
    rgb = [186, 36, 27]+shade[..., None]*[1, .54, .38]
    foot = y >= 314
    rgb[foot] = [40, 42, 45]+(shade[foot]*.42)[..., None]
    rgb += (22*np.exp(-((y-315)/1.7)**2)-35*np.exp(-((y-311)/2)**2))[..., None]
    rgb += chip[..., None]*([161, 147, 126]-rgb)+dust[..., None]*[51, 41, 28]
    height = .5+.011*mottling-.24*chip+.1*np.exp(-((y-314)/2)**2)
    rough = .33+.34*foot+.27*dust+.025*mottling
    occlusion = 1-.2*np.exp(-((y-311)/3)**2)-.16*np.exp(-y/10-((x-240)/37)**2)
    wrap = np.ix_(np.clip(np.arange(-4, 344), 0, 339), np.arange(-8, 488)%480)
    atlas.paint(Region(8, 4, 496, 348), rgb[wrap], height[wrap], rough[wrap], (.06+.64*chip)[wrap],
                occlusion[wrap])


def plaque(draw):
    """A white tank, open handle, bent hose and flame, legible even at a distance."""
    draw.rectangle((4, 356, 155, 507), "#c72120")
    draw.rounded_rectangle((13, 365, 146, 498), 6, outline=IVORY, width=4)
    for x, y in ((22, 374), (138, 490)):
        draw.ellipse((x-2, y-2, x+2, y+2), "#edd9b8")
    draw.rounded_rectangle((44, 412, 83, 480), 8, fill=IVORY)
    draw.rectangle((57, 400, 69, 419), IVORY)
    draw.polygon(((38, 388), (71, 394), (71, 400), (37, 395)), IVORY)
    draw.polygon(((37, 403), (68, 396), (70, 401), (38, 410)), IVORY)
    draw.line(((66, 399), (82, 397), (91, 402), (95, 412), (95, 433)), IVORY, 6, joint="curve")
    draw.polygon(((91, 428), (98, 428), (102, 446), (89, 446)), IVORY)
    draw.polygon(((108, 479), (96, 473), (95, 460), (103, 452), (103, 462), (112, 451),
                  (111, 434), (123, 447), (122, 458), (130, 450), (131, 469), (123, 479)), IVORY)


def manometer(draw):
    """Print pressure sectors, thin graduations and the needle inside a turned brass rim."""
    def radial(a, r):
        return 232+r*cos(radians(a)), 424+r*sin(radians(a))

    for r, colour in ((66, "#795630"), (61, "#f5d894"), (58, "#353531"), (53, IVORY)):
        draw.ellipse((232-r, 424-r, 232+r, 424+r), colour)
    for left, right, colour in ((145, 224, "#bf2c20"), (224, 311, "#20854a"), (311, 395, "#d54225")):
        draw.arc((184, 376, 280, 472), left, right, colour, 15)
    for a in range(145, 396, 10):
        draw.line((radial(a, 48), radial(a, 34 if a%50 == 45 else 42)), INK, 2)
    draw.polygon((radial(94, 13), radial(188, 5), radial(281, 44), radial(8, 5)), INK)
    draw.ellipse((225, 417, 239, 431), INK)
    draw.ellipse((229, 421, 235, 427), "#aa834b")


def inspection(draw):
    """Curve a pictorial decal and a punched inspection seal around the vessel, without lettering."""
    draw.rounded_rectangle((200, 116, 312, 240), 4, IVORY)
    draw.rectangle((202, 120, 310, 134), "#9c241b")
    draw.polygon(((218, 198), (211, 183), (219, 167), (220, 179), (231, 162),
                  (229, 142), (244, 157), (249, 179), (256, 169), (254, 192), (248, 198)), INK)
    draw.polygon(((269, 158), (298, 143), (304, 156), (272, 165)), INK)
    for y in (153, 164, 175):
        draw.line((267, 163, 254, y), "#c13a24", 3)
    draw.line((211, 207, 299, 207), INK, 2)
    draw.rectangle((211, 217, 300, 228), "#9c241b")
    draw.ellipse((314, 75, 358, 119), "#f6c02f", outline=INK, width=2)
    for i in range(12):
        a = radians(i*30)
        x, y = 336+16*cos(a), 97+16*sin(a)
        draw.ellipse((x-2, y-2, x+2, y+2), INK if i != 10 else "#b74129")
    draw.line((328, 97, 334, 103, 344, 91), INK, 4)


@cache
def atlas():
    """Pack every finish into one material and filter the fine print before export."""
    sheet = Atlas(.65)
    enamel(sheet)
    for area, colour, rough, metal in (
        (RED, (173, 36, 26), .38, .08), (GRIP, (35, 40, 43), .54, .23),
        (BRASS, (192, 154, 87), .32, .78), (CLIP, (92, 102, 103), .44, .73),
        (HOSE, (33, 39, 43), .63, 0), (SIGN, (191, 30, 25), .51, .04),
        (DIAL, (236, 228, 198), .17, .03), (LEVER, (186, 36, 27), .32, .08),
    ):
        sheet.paint(Region(area.x-4, area.y-4, area.w+8, area.h+8), colour, .5, rough, metal)
    sheet.paint(Region(HOSE.x, 360, 32, 6), (176, 142, 83), .56, .31, .75)
    sheet.paint(Region(HOSE.x, 414, 32, 4), (146, 150, 141), .57, .41, .74)
    sheet.paint(Region(CLIP.x, 363, 32, 4), (153, 158, 151), .57, .38, .78)
    sheet.paint(Region(CLIP.x, 414, 32, 6), (56, 61, 58), .46, .53, .68)
    v, u = LEVER.grid
    rivet = np.hypot(u*LEVER.w-171, v*LEVER.h-22)
    metal = np.clip(8-rivet, 0, 1)
    sheet.paint(LEVER, (186, 36, 27), .5+.21*metal, .32, .08+.68*metal)
    sheet.paint(Region(200, 116, 112, 124), (243, 238, 222), .54, .58)
    image = sheet.print()
    drawing = ImageDraw.Draw(image)
    plaque(drawing)
    manometer(drawing)
    inspection(drawing)
    drawing.ellipse((475, 450, 490, 465), "#5e3028")
    drawing.ellipse((477, 452, 488, 463), "#efd6a4")
    drawing.line((480, 456, 485, 459), "#705232", 2)
    colour, orm, normal = [pic.resize((256, 256), Image.Resampling.BOX) for pic in (image, *sheet.maps())]
    return colour, (orm, normal)
