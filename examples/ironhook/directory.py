"""Printed Klint arrivals directory, with north up and the airport in the south."""

import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

from examples.ironhook.prints import DISPLAY, GOLD, INK, PAPER, RED, type_at


def plan():
    root = Path(__file__).resolve().parents[2]
    data = subprocess.check_output(["luajit", "examples/ironhook/plan.lua"], cwd=root, text=True)
    destinations = []
    image = Image.new("RGB", (1080, 720), INK)
    d = ImageDraw.Draw(image)
    d.rectangle((15, 15, 665, 704), "#2B5362")
    stops = {}

    def point(x, z):
        return 202 + 0.35 * float(x), 27 + 0.35 * (float(z) - 11480)

    for line in data.splitlines():
        kind, *coords = line.split()
        if kind == "line":
            destinations.append(" ".join(coords))
            continue
        if kind == "stop":
            stops[" ".join(coords[2:])] = point(*coords[:2])
            continue
        path = [point(x, z) for x, z in zip(coords[::2], coords[1::2])]
        if kind == "coast":
            d.polygon(path, "#D1BA8D", outline=PAPER, width=3)
        else:
            d.line(path, "#937E5D" if kind == "road" else GOLD, 2 if kind == "road" else 7)

    def pin(pos, number):
        x, y = pos
        d.ellipse((x-19, y-19, x+19, y+19), INK, outline=GOLD, width=3)
        type_at(d, pos, number, 19, PAPER)

    type_at(d, (699, 89), "KLINT", 114, PAPER, DISPLAY, "lm")
    type_at(d, (702, 164), "GROUND TRANSPORT", 29, GOLD, anchor="lm")
    d.line((702, 201, 1042, 201), GOLD, 2)
    for i, name in enumerate(destinations):
        number, y = f"{i+1:02}", 251 + i*62
        pin(stops[name], number)
        pin((725, y), number)
        type_at(d, (768, y), name, 32, PAPER, anchor="lm")
    x, y = stops["Ironhook Field"]
    d.ellipse((x-14, y-14, x+14, y+14), RED, outline=PAPER, width=4)
    d.line((x, y+12, x, 659, 675, 659), RED, 5)
    type_at(d, (702, 659), "IRONHOOK FIELD", 33, "#FF8864", anchor="lm")
    d.polygon([(63, 66), (48, 113), (63, 104), (78, 113)], PAPER)
    type_at(d, (63, 46), "N", 21, PAPER)
    return image
