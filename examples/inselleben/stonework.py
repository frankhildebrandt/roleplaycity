"""Irregular, dry-laid fieldstones and a dark turf core, sloping in on both faces."""

from functools import cache
from random import Random

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

STONE = ("#91877A", "#969388", "#877565", "#78796D", "#AA9F8E", "#78665F")


@cache
def granite(i):
    rng = Random(i)
    img = Image.new("RGB", (72, 48), STONE[i])
    d = ImageDraw.Draw(img)
    for _ in range(470):
        x, y = rng.randrange(72), rng.randrange(48)
        d.line((x, y, x+rng.randrange(2), y), rng.choice(("#69695F", "#C9B89F", *STONE)))
    for _ in range(i%3):
        x, y = rng.randrange(72), rng.randrange(48)
        for _ in range(27):
            u, v = x+rng.randrange(-6, 6), y+rng.randrange(-5, 5)
            d.ellipse((u, v, u+2, v+1), rng.choice(("#798141", "#A9AB73", "#84804A")))
    return img


@cache
def mortar():
    image = Image.new("RGB", (288, 48), "#554F47")
    d = ImageDraw.Draw(image)
    rng = Random(21)
    for j in (0, 1):
        for i in range(11):
            x, y = i*30-12*j, j*24
            d.rounded_rectangle((x, y, x+29, y+22), rng.randint(5, 10), rng.choice(STONE))
            d.line((x+7, y+18, x+22, y+18), "#BCA890", 2)
    return image


def stone(m, rng, at, width, height, depth=.117):
    """Tilt the top while keeping the foot level. Transform the normals with the local slope."""
    outline = [(-.98, -.49), (-.71, -.94), (.65, -.97), (1, -.51),
               (.95, .63), (.53, .9), (-.69, .98), (-.96, .57)]
    dx = rng.uniform(-.17, .17)
    offset = rng.uniform(-.21, .21)
    rings = []
    for z, k in ((0, .83), (.32, 1), (.68, .99), (1, rng.uniform(.60, .85))):
        rings.append([(width*.5*(x*k+dx*(z-.5)), depth*(k*y+offset*x+rng.uniform(-.056, .056)))
                      for x, y in outline])
    rock = m.put(granite(rng.randrange(6)), gw.loft(rings, height, at=at, crease_deg=40))
    x, y, z = (rock.positions-at).T
    a, b = rng.uniform(-.31, .31)/width, rng.uniform(-.53, .53)
    slope = a*x + b*y
    rock.positions[:, 2] += z*slope
    rock.normals[:, 2] /= 1+slope
    rock.normals[:, :2] -= (rock.normals[:, 2]*z)[:, None]*(a, b)
    rock.normals /= np.linalg.norm(rock.normals, axis=1, keepdims=True)
    plane = np.column_stack((x+.4*y, z+.32*y))
    rock.uv0[:] = (plane - plane.min(axis=0)) / np.ptp(plane, axis=0)


def wall(m, rng):
    if not m.fine:
        m.box(mortar(), (0, 0, .166), (2.398, .71, .332))
        return
    m.box("#544E40", (0, 0, .166), (2.298, .512, .332))
    for side in (-1, 1):
        for row, count in enumerate((8, 10)):
            dividers = [-1.189] + [2.4*i/count-1.2+rng.uniform(-.062, .062)
                                  for i in range(1, count)] + [1.189]
            for a, b in zip(dividers, dividers[1:]):
                centre = ((a+b)/2, side*(.293-.033*row), .16*row+rng.uniform(.001, .011))
                width = (b-a)*(.96 if a < -1.18 or b > 1.18 else 1.014)
                stone(m, rng, centre, width, rng.uniform(.168, .205))
    ends = Random(53)
    for side in (-1, 1):
        with m.frame((side*1.137, 0, 0), yaw=90*side):
            for row, count in enumerate((3, 2)):
                width = .536/count
                for i in range(count):
                    x = (i+.5-count/2)*width
                    stone(m, ends, (x, 0, .003+.159*row), width, .187, .046)
