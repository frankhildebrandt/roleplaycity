"""Paint the houseplant: waxy leaves, matte undersides, scarred canes, potting soil and a glazed cachepot."""

from math import cos, exp, floor, hypot, pi, sin
from random import Random

from PIL import Image

from houseplant_sheet import (
    CANE, GUTTER, NAME, POT, POT_TOP, SIZE, SOIL, TEAR, TOPS, UNDERSIDES, half_width)

# Young, grown and old blades keep the clinic's three greens, only less bright.
BLADES = [((98, 130, 62), (150, 168, 92)), ((49, 101, 66), (112, 144, 88)), ((33, 76, 56), (92, 124, 80))]
BACKS = [((124, 146, 98), (176, 184, 134)), ((92, 122, 88), (158, 170, 124))]


def mix(a, b, t):
    t = min(1, max(0, t))
    return tuple(u + (v - u) * t for u, v in zip(a, b))


def tint(colour, amount):
    return tuple(c * amount for c in colour)


def line(distance, width):
    """Soft profile of a thin line."""
    return exp(-(distance / width) ** 2)


class Noise:
    """Smooth value noise. It repeats across the given number of columns."""

    def __init__(self, seed):
        rng = Random(seed)
        self.values = [rng.random() for _ in range(4096)]

    def __call__(self, x, y, wrap=64):
        i, j = floor(x), floor(y)
        u, v = x - i, y - j
        u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)

        def at(a, b):
            return self.values[((i + a) % wrap + 64 * (j + b)) % 4096]
        return (at(0, 0) * (1 - u) + at(1, 0) * u) * (1 - v) + (at(0, 1) * (1 - u) + at(1, 1) * u) * v


noise = Noise(1931)


def veins(x, s, count):
    """Side veins leave the midrib in turn and bend towards the tip. Return the line and the bulge between two."""
    side = abs(x)
    row = (s - .20 * side - .09 * side * side) * count + (.5 if x > 0 else 0)
    phase = row - floor(row)
    return line(phase - .5, .085) * (1 - .45 * side), sin(2 * pi * phase)


def blade(age):
    """The waxy upper side. Old leaves carry a dry tip, a torn margin and a few pale scars."""
    base, pale = BLADES[age]

    def paint(u, s):
        x = 2 * u - 1
        edge = half_width(s) - abs(x)
        cloud = noise(u * 5 + 9 * age, s * 9) - .5
        colour = tint(base, 1 + .20 * cloud + .06 * (noise(u * 31, s * 47 + age) - .5))
        colour = mix(colour, pale, .30 * line(x, .30) + .12 * s)
        vein, bulge = veins(x, s, 12)
        colour = tint(colour, 1 + .055 * bulge)
        colour = mix(colour, pale, .50 * vein)
        colour = tint(colour, 1 - .20 * line(x - .075, .05))
        colour = mix(colour, tint(pale, 1.14), .85 * line(x, .055 - .025 * s))
        colour = mix(colour, tint(pale, .92), .45 * line(edge, .045))
        rough = 116 + 40 * vein + 30 * cloud
        ragged = noise(u * 9, s * 12 + 7) - .5
        dry = (s - (1.0, .95, .90)[age] + .06 * ragged) * 13
        if age == 2:
            dry = max(dry, 1.3 - hypot(x - TEAR[0], (s - TEAR[1]) * 3.4) * 5 + ragged)
        if age:
            fleck = max(0, noise(u * 13 + 31, s * 24) - .82) * 2.0
            colour, rough = mix(colour, (164, 156, 92), fleck), rough + 90 * fleck
        colour = mix(colour, (172, 156, 86), dry)
        colour = mix(colour, (132, 96, 58), dry - .55)
        rough = rough + (205 - rough) * min(1, max(0, dry))
        return mix(tint(pale, .96), colour, (s - .06) / .18), rough
    return paint


def back(age):
    """The matte underside shows its raised veins on a greyer green."""
    base, pale = BACKS[age]

    def paint(u, s):
        x = 2 * u - 1
        vein, bulge = veins(x, s, 12)
        colour = tint(base, 1 + .13 * (noise(u * 6, s * 10 + 20 * age) - .5) - .035 * bulge)
        colour = mix(colour, pale, .55 * vein)
        colour = tint(colour, 1 - .16 * line(abs(x) - .11, .05))
        colour = mix(colour, tint(pale, 1.05), line(x, .08 - .035 * s))
        return mix(colour, (150, 122, 76), (s - (.97, .92)[age]) * 9), 190
    return paint


def cane(u, v):
    """Leaf scars ring the woody cane. The young end turns green."""
    ring = v * 19 + .07 * sin(2 * pi * u) + 1.3 * noise(1, v * 8)
    scar = ring - floor(ring)
    fibre = noise(u * 16, v * 30, 16) - .5
    colour = mix((124, 98, 72), (157, 132, 96), .5 + .9 * fibre)
    colour = mix(colour, (112, 128, 76), (v - .60) * 2.1)
    colour = tint(colour, 1 - .22 * line(scar - .5, .09) + .06 * line(scar - .68, .09))
    return tint(colour, .72 + .28 * min(1, v * 9)), 215


def crackle(u, v):
    """Hairlines run where two neighbouring cells of the old glaze meet."""
    x, y = u * 26, v * 11
    i, j = floor(x), floor(y)
    near = sorted(hypot(i + a + noise.values[((i + a) % 26) * 37 + (j + b) * 11 & 4095] - x,
                        j + b + noise.values[((i + a) % 26) * 53 + (j + b) * 17 + 5 & 4095] - y)
                  for a in (-1, 0, 1) for b in (-1, 0, 1))
    return line(near[1] - near[0], .045)


def pot(u, v):
    """A bare standing ring, cream glaze and the teal band between two worn golden lines."""
    h = v * POT_TOP
    cloud = noise(u * 6, v * 5, 6) - .5
    fine = noise(u * 48, v * 26, 48) - .5
    if h < .015 + .004 * noise(u * 18, 3, 18):
        return tint((171, 146, 116), 1 + .22 * fine), 225
    crack = crackle(u, v)
    colour = tint((237, 220, 188), 1 + .06 * cloud + .025 * fine)
    colour = mix(colour, (196, 170, 130), .26 * crack + .55 * line(h - .017, .011))
    colour = mix(colour, (214, 196, 160), .55 * max(0, 1 - h / .16) * (.5 + noise(u * 11, v * 9, 11)))
    colour = mix(colour, (151, 118, 84), 4 * max(0, noise(u * 57, v * 33 + 40, 57) - .90))
    rough = 92 + 34 * crack + 26 * cloud
    if h > .400:
        colour = tint(colour, 1 - .30 * line(h - .434, .018))
    if h > .438:
        pool = line(h - .449, .010) + line(h - .545, .010)
        colour = mix((30, 128, 126), (62, 158, 150), .5 + 1.1 * cloud + .5 * fine)
        colour = mix(colour, (17, 84, 90), .62 * pool + .30 * crack)
        rough = 80 + 30 * crack
    for middle in (.440, .553):
        worn = noise(u * 27, middle * 90, 27)
        gilt = line(h - middle, .0062) * min(1, 1.5 - worn)
        colour = mix(colour, tint((222, 168, 84), 1 + .2 * fine), 1.25 * gilt)
        rough += 26 * gilt
    if h > .562:
        colour = mix(colour, (226, 210, 178), (h - .562) * 130)
    return colour, rough


def soil(u, v):
    """Crumbs, bark and a little grit. The earth is damp around the canes and shaded below the rim."""
    x, y = 2 * u - 1, 2 * v - 1
    r = hypot(x, y)
    crumb = .55 * noise(u * 19, v * 19) + .45 * noise(u * 41, v * 41 + 9)
    colour = mix((64, 47, 36), (136, 104, 77), 1.5 * crumb - .25)
    grit = noise(u * 33 + 5, v * 33 + 60)
    colour = mix(colour, (186, 172, 146), 6 * max(0, grit - .84))
    colour = mix(colour, (137, 92, 56), 5 * max(0, .16 - grit))
    damp = max(0, 1 - r / .48)
    shade = 1 - .22 * damp - .42 * min(1, max(0, (r - .72) / .28)) ** 1.4
    for i in range(3):
        a = i * 2.09
        shade -= .28 * line(hypot(x - .20 * cos(a), y - .20 * sin(a)), .12)
    return tint(colour, shade), 240 - 45 * damp


def generate(folder):
    """Save the colours and, at half the size, the packed roughness of the whole sheet."""
    paint, finish = Image.new("RGB", SIZE), Image.new("RGB", SIZE)
    painters = [*zip(TOPS, map(blade, range(3))), *zip(UNDERSIDES, map(back, range(2))),
                (CANE, cane), (POT, pot), (SOIL, soil)]
    for (left, top, width, height), painter in painters:
        for y in range(height):
            v = 1 - (y + .5 - GUTTER) / (height - 2 * GUTTER)
            for x in range(width):
                u = (x + .5 - GUTTER) / (width - 2 * GUTTER)
                colour, rough = painter(u, min(1, max(0, v)))
                paint.putpixel((left + x, top + y), tuple(round(min(255, max(0, c))) for c in colour))
                finish.putpixel((left + x, top + y), (255, round(min(255, max(0, rough))), 0))
    for name, sheet, colours in ((NAME, paint, 192), (NAME + "_glanz", finish.reduce(2), 24)):
        reduced = sheet.quantize(colours, method=Image.Quantize.MEDIANCUT, kmeans=2, dither=Image.Dither.NONE)
        reduced.save(folder / (name + ".png"))
