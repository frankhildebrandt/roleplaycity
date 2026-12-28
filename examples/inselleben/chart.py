"""North-up illustrated island and town maps. Regenerate from the local game atlas."""

from collections import defaultdict
from functools import cache
from math import cos, sin, tau
from pathlib import Path
from subprocess import check_output

from PIL import Image, ImageDraw

from examples.cafe.schrift import font
from .finishes import BRASS, CREAM, GOLD, INK, NAVY, RED, TEAL, WHITE, lettering

FOAM, WATER, GRASS = "#B3DEDB", "#71B6BF", "#CBDAA6"
ROOT = Path(__file__).resolve().parents[2]


def geography():
    source = check_output(["luajit", "examples/inselleben/atlas.lua"], cwd=ROOT, text=True)
    data = defaultdict(dict)
    for line in source.splitlines():
        key, name, *values = line.split("\t")
        if key == "label":
            data[key][name] = values[0]
            continue
        coords = iter(map(float, values))
        points = list(zip(coords, coords))
        if key in ("road", "house", "lake"):
            data[key].setdefault(name, []).append(points)
        else:
            data[key][name] = points[0] if key in ("venue", "stop") else points
    return data


def compass(d, x, y):
    d.ellipse((x-26, y-26, x+26, y+26), CREAM, TEAL, 2)
    for i in range(8):
        a = i*tau/8
        length = 38 if i%2 == 0 else 21
        tip = (x+length*sin(a), y-length*cos(a))
        for s in (-1, 1):
            ink = WHITE if s == -1 else (RED if i == 0 else TEAL)
            d.polygon(((x, y), (x+s*5*cos(a), y+s*5*sin(a)), tip), ink, TEAL)
    lettering(d, (x, y-52), "N", 19, NAVY, 20)


def sailboat(d, x, y):
    d.line((x, y-28, x, y), TEAL, 2)
    d.polygon(((x-21, y), (x+24, y), (x+15, y+7), (x-15, y+7)), TEAL)
    d.polygon(((x+3, y-27), (x+3, y-4), (x+19, y-4)), CREAM)
    d.polygon(((x-3, y-20), (x-3, y-4), (x-16, y-4)), "#D8704F")
    d.line([(x+t, y+11+sin(t*.4)) for t in range(-27, 28)], FOAM, 2)


def island(data):
    plate = Image.new("RGB", (550, 712), WATER)
    d = ImageDraw.Draw(plate)

    def xy(x, z):
        return round(275+.061*x), round(449+.061*z)

    for y in range(8, 705, 17):
        for x in range(y%41-60, 555, 79):
            d.line([(x+t, y+2*sin(t*.4)) for t in range(22)], FOAM)
    coast = [xy(*pos) for pos in next(iter(data["coast"].values()))]
    d.polygon(coast, GRASS)
    for width, ink in ((37, "#8AC9CC"), (24, FOAM), (16, WHITE), (13, "#F7DB92")):
        d.line(coast+[coast[0]], ink, width, joint="curve")
    for x, y, w, h in ((169, 147, 63, 54), (245, 142, 49, 40), (117, 230, 41, 58),
                       (341, 187, 80, 36), (409, 230, 23, 36), (171, 334, 26, 34)):
        d.ellipse((x-w, y-h, x+w, y+h), "#95BD86")
        for i in range(3*w//5):
            u, v = x+.87*w*sin(i*7.3)*cos(i), y+.84*h*sin(i)
            d.polygon(((u-4, v+4), (u, v-5), (u+4, v+4)), "#578B69")
    for x, y in ((131, 486), (157, 538), (364, 490), (101, 374), (386, 401), (291, 566)):
        for i in range(3):
            u, v = x+11*i, y+4*i
            d.polygon(((u, v), (u+9, v+3), (u-2, v+29), (u-11, v+26)),
                      ("#A9C178", "#E0CD80", "#A9C178")[i])
    for path in data["lake"][""]:
        d.polygon([xy(*p) for p in path], WATER, WHITE, 3)
    for kind, paths in data["road"].items():
        if kind == "street":
            continue
        for line in paths:
            curve = [xy(*p) for p in line]
            width = {"main": 7, "local": 5, "trail": 3}[kind]
            d.line(curve, "#A28457", width, joint="curve")
            d.line(curve, GOLD if kind=="main" else WHITE, width-2, joint="curve")
    locations = {"kap": (65, 0), "pass": (82, -5), "gipfel": (1, -22),
                 "forst": (75, 4), "see": (15, -29), "bad": (-12, 24),
                 "muehle": (-70, -5), "west": (29, 23), "marsch": (-74, -1), "sued": (-68, 0)}
    for name, (dx, dy) in locations.items():
        x, y = xy(*data["stop"][name])
        d.ellipse((x-6, y-6, x+6, y+6), TEAL, WHITE, 2)
        d.text((x+dx, y+dy), data["label"][name], INK, font(19, "sans"), "mm",
               stroke_width=2, stroke_fill=CREAM)
    d.rounded_rectangle((258, 435, 291, 465), 6, RED, WHITE, 2)
    d.rounded_rectangle((216, 469, 334, 496), 7, TEAL)
    lettering(d, (275, 483), "Altstadt", 20, WHITE, 108, "bold")
    sailboat(d, 482, 633)
    sailboat(d, 64, 81)
    compass(d, 477, 80)
    d.rectangle((22, 678, 144, 686), WHITE, TEAL, 2)
    d.rectangle((22, 678, 83, 686), TEAL)
    lettering(d, (83, 663), "2 km", 18, TEAL, 80)
    return plate


def marker(d, x, y, number):
    d.ellipse((x-13, y-13, x+13, y+13), RED, WHITE, 2)
    lettering(d, (x, y), str(number), 17, WHITE, 18)


def town(data):
    image = Image.new("RGB", (390, 350), "#E0D9B3")
    d = ImageDraw.Draw(image)

    def xy(x, z):
        return round(195+x*.77), round(165+z*.77)

    for kind, paths in data["road"].items():
        for path in paths:
            line = [xy(*p) for p in path]
            d.line(line, WHITE, 9)
            if kind != "street":
                d.line(line, GOLD, 6)
    for group in data["house"].values():
        for (x, z), (w, h) in group:
            corners = [xy(x-w/2, z-h/2), xy(x+w/2, z+h/2)]
            d.rectangle(corners, "#BF7653", "#9E553F")
    for x, z in data["venue"].values():
        if abs(x) < 225 and abs(z) < 189:
            d.rectangle([xy(x-8, z-7), xy(x+8, z+7)], "#996542", "#754025")
    for x, z in ((-78, 35), (70, 32), (-143, 39), (145, 105), (59, -79)):
        a, b = xy(x, z)
        for i in range(5):
            u, v = a+13*cos(3*i), b+9*sin(2*i)
            d.ellipse((u-5, v-5, u+5, v+5), "#83AA6A", "#699452")
    points = [data["stop"]["markt"], data["stop"]["kai"],
              data["venue"]["krankenhaus"], data["venue"]["stadt"]]
    for i, pos in enumerate(points, 1):
        marker(d, *xy(*pos), i)
    return image


def masthead(d):
    d.rounded_rectangle((589, 16, 981, 186), 10, TEAL)
    d.ellipse((748, 29, 822, 100), GOLD)
    d.rectangle((749, 92, 831, 111), TEAL)
    for i, fill in enumerate((RED, WHITE, RED)):
        y = 93-13*i
        w = 17-2*i
        d.polygon(((785-w, y), (785+w, y), (783+w, y-13), (787-w, y-13)), fill)
    d.rectangle((774, 41, 796, 56), INK)
    d.rectangle((779, 43, 791, 52), WHITE)
    d.polygon(((770, 42), (785, 29), (800, 42)), RED)
    for s in (-1, 1):
        for j in range(3):
            y = 66+j*11
            x = 785+s*(98+j*25)
            d.line([(x-15, y-4), (x-7, y-4), (x, y+1), (x+7, y-4), (x+15, y-4)], CREAM, 3)
    d.line([(684+t, 94+2*sin(t*.23)) for t in range(204)], FOAM, 3)
    lettering(d, (785, 137), "Lindenholm", 53, CREAM, 348, "bold")


@cache
def chart():
    data = geography()
    image = Image.new("RGB", (1000, 744), CREAM)
    d = ImageDraw.Draw(image)
    image.paste(island(data), (16, 16))
    d.rectangle((15, 15, 566, 728), outline=TEAL, width=3)
    masthead(d)
    lettering(d, (785, 214), "A L T S T A D T", 24, TEAL, 358)
    image.paste(town(data), (590, 239))
    d.rectangle((588, 237, 981, 590), outline=TEAL, width=3)
    for i, word in enumerate(("Alter Markt", "Lindenkai", "Klinik", "Stadtwache")):
        x, y = 607+i%2*190, 623+i//2*42
        marker(d, x, y, i+1)
        d.text((x+21, y), word, INK, font(22, "sans"), "lm")
    d.line((593, 690, 976, 690), BRASS, 2)
    lettering(d, (785, 710), "WEGE AUF DER INSEL", 18, TEAL, 358)
    d.rectangle((3, 3, 996, 740), outline=BRASS, width=3)
    return image
