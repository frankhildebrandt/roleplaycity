"""A repeatable 2.4 m pavement square, flush with the shop's foundation."""

from random import Random

from PIL import Image, ImageDraw


def paving(m):
    image = Image.new("RGB", (432, 432), "#998B79")
    d = ImageDraw.Draw(image)
    rng = Random(53)
    for row in range(8):
        for col in range(-1, 4):
            x, y = col * 108 + (row % 2) * 54, row * 54
            sand = rng.choice(("#D8C7AD", "#E1D2BB", "#E0D0B8", "#D7CBB7", "#CFC4AF"))
            d.rounded_rectangle((x, y, x + 106, y + 52), radius=3, fill=sand)
            d.line((x + 3, y + 2, x + 102, y + 2), "#F3E0C8", width=2)
            for _ in range(29):
                d.point((x + rng.randrange(3, 104), y + rng.randrange(3, 50)), "#B0A596")
    m.paint("platten", image)
    m.box("#D8C7AD", (0, 0, -.021), (2.4, 2.4, .046))
    m.print("platten", (0, 0, .004), 2.4, 2.4, "detail", (-90, 0, 0))
    for x in (-1.198, 1.198):
        m.box("#A39583", (x, 0, .004), (.004, 2.398, .002), "fine")
