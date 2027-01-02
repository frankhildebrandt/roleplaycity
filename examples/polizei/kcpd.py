"""Klint service prints. Reuse the police joinery and keep the original island's signs intact."""

import subprocess
from functools import lru_cache, partial
from math import cos, sin, pi
from pathlib import Path

from PIL import Image, ImageDraw

import equipment
import joinery
from memorial import officer
import office
import signs
from printshop import dial, label

INK, BLUE, GOLD, PAPER = "#101e2b", "#253d51", "#d9b670", "#f7f1df"


def shield(d, x, y, r):
    path = [(0, -1), (.86, -.83), (.86, .16), (.68, .51), (0, 1),
            (-.68, .51), (-.86, .16), (-.86, -.83), (0, -1)]
    points = [(x+u*r, y+v*r) for u, v in path]
    d.polygon(points, INK)
    d.line(points, GOLD, width=max(2, round(.06*r)), joint="curve")
    star = []
    for i in range(10):
        radius = (.71 if i % 2 == 0 else .31)*r
        star.append((x+radius*sin(i*pi/5), y-.07*r-radius*cos(i*pi/5)))
    d.polygon(star, GOLD)


@lru_cache
def badge():
    image = Image.new("RGB", (256, 256), INK)
    d = ImageDraw.Draw(image)
    d.ellipse((4, 4, 251, 251), BLUE, GOLD, 5)
    shield(d, 128, 128, 94)
    return image


@lru_cache
def runner():
    image = Image.new("RGB", (1152, 384), INK)
    d = ImageDraw.Draw(image)
    for x in range(26, 1130, 8):
        d.line((x, 24, x, 360), "#1c2d3a", 3)
    for margin, width in ((16, 5), (28, 2)):
        d.rectangle((margin, margin, 1151-margin, 383-margin), outline=GOLD, width=width)
    shield(d, 221, 193, 128)
    label(d, (707, 146), "K C P D", 170, PAPER)
    d.line((415, 241, 999, 241), GOLD, 3)
    label(d, (707, 288), "KLINT CITY POLICE DEPARTMENT", 42, GOLD, width=610)
    return image


def mat(m):
    m.box("ink", (0, 0, .006), (3.36, 1.14, .012), .005)
    if m.lod < 2:
        m.panel(runner(), (0, 0, .013), 3.32, 1.10, turn=(-90, 0, 0))


@lru_cache
def plate(words):
    image = Image.new("RGB", (480, 122), INK)
    d = ImageDraw.Draw(image)
    label(d, (240, 56), words, 62, PAPER, width=436)
    d.rectangle((0, 111, 479, 121), GOLD)
    return image


@lru_cache
def channel():
    image = Image.new("RGB", (224, 96), "#91d0c4")
    d = ImageDraw.Draw(image)
    label(d, (76, 48), "KC 03", 48, INK)
    for i in range(4):
        d.rectangle((151+i*16, 61-i*13, 159+i*16, 77), INK)
    return image


@lru_cache
def report():
    image = Image.new("RGB", (256, 352), PAPER)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 255, 67), BLUE)
    shield(d, 33, 34, 24)
    label(d, (151, 34), "CASE REPORT", 27, width=170)
    label(d, (20, 96), "KCPD   /   KLINT CITY", 21, BLUE, "lm")
    for y in range(124, 319, 26):
        d.line((20, y, 233, y), "#8f9697", 2)
    d.ellipse((159, 247, 232, 320), outline="#99372b", width=4)
    label(d, (196, 283), "FILED", 21, "#99372b")
    return image


@lru_cache
def roster(notice=False):
    image = Image.new("RGB", (640, 380), PAPER)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 639, 90), INK)
    shield(d, 49, 45, 33)
    label(d, (105, 46), "KCPD   /   "+("PUBLIC NOTICES" if notice else "DISPATCH"), 41, PAPER, "lm")
    rows = (("Lost property", "Reception"), ("Statements", "Ground floor"), ("Visitor access", "Check in")) if notice else (
        ("Klint Central", "On scene"), ("Mist Wharf", "Patrol"), ("Ironhook Field", "Available"))
    for i, (name, state) in enumerate(rows):
        y = 138+i*94
        d.rectangle((20, y-32, 619, y+33), "#d8dfe0")
        d.rectangle((20, y-32, 30, y+33), GOLD)
        label(d, (52, y), name, 32, INK, "lm")
        label(d, (592, y), state, 29, BLUE, "rm")
    return image


@lru_cache
def week():
    """A plain calendar for offices outside the police."""
    image = Image.new("RGB", (512, 300), "#eef1ee")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 511, 53), "#3d4a50")
    label(d, (20, 27), "This week", 30, PAPER, "lm")
    for day, name in enumerate(("Mon", "Tue", "Wed", "Thu", "Fri")):
        x = 8+day*100
        d.rectangle((x, 60, x+95, 292), "#dbe2de")
        label(d, (x+48, 77), name, 22, INK)
    for day, start, hours, colour in ((0, 0, 2, "#5b8f8a"), (0, 3, 1, GOLD), (1, 1, 3, "#8a6f9c"), (2, 0, 1, GOLD),
                                      (2, 2, 2, "#5b8f8a"), (3, 1, 2, "#b9694f"), (4, 0, 3, "#5b8f8a")):
        x, y = 8+day*100, 96+start*48
        d.rounded_rectangle((x+5, y, x+90, y+hours*48-6), 6, colour)
    return image


@lru_cache
def sheet(title):
    """A typed page with a heading, two columns and a signature."""
    image = Image.new("RGB", (256, 352), PAPER)
    d = ImageDraw.Draw(image)
    label(d, (20, 36), title, 28, INK, "lm", width=216)
    d.line((20, 62, 235, 62), INK, 3)
    for y in range(92, 284, 24):
        d.line((20, y, 148, y), "#8f9697", 2)
        d.line((184, y, 235, y), "#8f9697", 2)
    d.line([(150+i*4, 318-9*sin(i*1.3)) for i in range(21)], BLUE, 3)
    return image


@lru_cache
def chart():
    root = Path(__file__).resolve().parents[2]
    data = subprocess.check_output(["luajit", "examples/ironhook/plan.lua"], cwd=root, text=True)
    image = Image.new("RGB", (1024, 640), INK)
    d = ImageDraw.Draw(image)
    d.rectangle((12, 12, 638, 628), BLUE)
    locations = {}

    def point(x, z):
        return 190 + .30*float(x), 28 + .30*(float(z)-11480)

    for line in data.splitlines():
        kind, *coords = line.split()
        if kind == "line":
            continue
        if kind == "stop":
            locations[" ".join(coords[2:])] = point(*coords[:2])
            continue
        path = [point(x, z) for x, z in zip(coords[::2], coords[1::2])]
        if kind == "coast":
            d.polygon(path, "#809a9d", PAPER, 2)
        elif kind == "bridge":
            d.line(path, GOLD, 6)
        else:
            d.line(path, "#486271", 2)

    shield(d, 725, 92, 63)
    label(d, (895, 69), "KLINT", 64, PAPER)
    label(d, (895, 128), "PATROL MAP", 29, GOLD)
    for i, name in enumerate(("KCPD", "Mist Wharf", "Slate Row", "Ashbank", "Klint Central",
                              "The Breakers", "Ironhook Field")):
        y = 215+58*i
        for u, v in (locations[name], (696, y)):
            d.ellipse((u-15, v-15, u+15, v+15), "#9a482f" if not i else INK, GOLD, 2)
            label(d, (u, v), str(i+1), 22, PAPER)
        label(d, (736, y), name, 32, PAPER, "lm")
    return image


def mirror(m):
    """Thin silver backing drawn only from the interview side of the glass."""
    m.box("steel", (0, 0, .82), (4.2, .008, 1.64), .002 if not m.lod else 0)
    if m.lod < 2:
        for s in (-1, 1):
            m.box("ink", (s*2.087, 0, .82), (.026, .012, 1.64))


RECIPES = {
    "kcpd_watch": officer,
    "kcpd_mirror": mirror,
    "kcpd_mat": mat,
    "kcpd_clock": partial(signs.wanduhr, artwork=partial(dial, "")),
    "kcpd_counter": partial(joinery.schalter, artwork=badge),
    "kcpd_safe": partial(equipment.waffenschrank, artwork=partial(plate, "KCPD  /  ARMORY"), badge=badge),
    "kcpd_board": partial(equipment.lagebild, artwork=chart),
    "kcpd_chief": partial(equipment.tischschild, artwork=partial(plate, "CHIEF OF POLICE"), wood="veneer"),
    "kcpd_map": partial(office.revierkarte, artwork=chart),
    "kcpd_notices": partial(office.pinnwand, artwork=partial(roster, True)),
    "kcpd_radio": partial(office.funkgeraet, artwork=channel),
    "kcpd_laptop": partial(office.notebook, artwork=roster),
    "kcpd_files": partial(office.akten, artwork=report),
    "kcpd_report": partial(office.formular, artwork=report),
    "klint_laptop": partial(office.notebook, artwork=week),
    "klint_files": partial(office.akten, artwork=partial(sheet, "Accounts")),
    "klint_form": partial(office.formular, artwork=partial(sheet, "Application")),
}
