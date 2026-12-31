"""Loose beech tools for the wash bench and the ironing board."""

from functools import cache
from math import cos, pi, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

from examples.restaurant.model import take_face
from paint import BRASS, LINEN, OAK, STEEL, WALNUT


@cache
def beech():
    """Follow the length of the grip with two wandering growth rings and a faded workshop stamp."""
    y, x = np.indices((96, 256))
    ring = y + 3*np.sin(x*.027 + y*.05) + 1.7*np.sin(x*.071 - y*.06)
    tint = 1 + .045*np.sin(ring*1.7) + .051*np.cos(ring*.51) + .018*np.sin(ring*3)
    image = Image.new("RGB", (256, 128))
    image.paste(Image.fromarray((tint[..., None] * [204, 139, 77]).astype("uint8")))
    d = ImageDraw.Draw(image)
    for i in range(256):
        shade = 19*sin(i*1.77) + 10*sin(i*.27)
        tip = tuple(round(v+shade) for v in (214, 188, 143))
        d.line((i, 96, i+1, 127), tip)
        d.line((i, 96, i, 101+i%3), tuple(v-43 for v in tip))
    for h in (43, 53):
        d.line([(x, h + 4*sin(x*pi/14)) for x in range(108, 149)], WALNUT, 3)
    for x, y, length in ((36, 31, 15), (54, 15, 7), (134, 67, 25), (163, 75, 12)):
        d.line((x, y, x+length, y+1), "#ad6c42")
        d.line((x, y-1, x+length, y), "#e8b17c")
    return image


def wood(m, shape):
    """Sweep the grain over both faces and the rounded edges without a separate material."""
    part = m.put(beech if m.near else OAK, shape)
    if m.near:
        xyz = part.positions
        x, y, z = ((xyz-xyz.min(axis=0))/np.ptp(xyz, axis=0)).T
        part.uv0[:, 0] = .01 + .98*x
        part.uv0[:, 1] = .72 - .53*y - .15*z


def rivet(m, x, y, z):
    """Round the edge of the peened head into a shallow dome."""
    head = m.lathe(BRASS, (x, y, z), [(.0039, 0), (.0038, .001), (.0026, .0019), (.001, .0022)], 8)
    take_face(head, 2, -1)


def brush(m):
    """Waist the palm block, taper the fibre bundles and splay the two worn end rows."""
    n = (24, 14, 8)[m.lod]
    angles = [tau*i/n for i in range(n)]
    outline = [(.087*cos(a), .033*sin(a)*(1-.24*cos(4*a))) for a in angles]
    top = [(x*.96, y*.86) for x, y in outline]
    if m.fine:
        sections = [(.024, .97, .91), (.0265, 1, 1), (.036, 1, 1), (.041, .987, .973),
                    (.044, .96, .88), (.045, .93, .78)]
        path = [(0, 0, h) for h, _, _ in sections]
        profiles = [[(x*sx, y*sy) for x, y in outline] for _, sx, sy in sections]
        wood(m, gw.loft(profiles, path=path, crease_deg=56))
    else:
        wood(m, gw.loft([outline, top], .021, at=(0, 0, .024), crease_deg=46))
        m.put(LINEN, gw.loft([outline, top], .024, crease_deg=54))
        return
    for x in (-.053, .053):
        rivet(m, x, 0, .045)
    for i in range(-5, 6):
        for j in range(-1, 2):
            x, y = .014*i, .014*j
            if abs(i) == 5 and j:
                continue
            phase = sin(i*17+j*3)
            tuft = [(cos(a*tau/5 + phase), sin(a*tau/5 + phase)) for a in range(5)]
            end = [(u*.0067 + x*1.07, v*.0075 + y*1.1) for u, v in tuft]
            root = [(u*.0053 + x, v*.0054 + y) for u, v in tuft]
            worn = .0016*max(0, phase)
            part = m.put(beech, gw.loft([end, root], .024-worn, at=(0, 0, worn)))
            take_face(part, 2, 1)
            u, v, z = part.positions.T
            part.uv0[:, 0] = .5 + 5*u + 1.8*v
            part.uv0[:, 1] = .99 - 9*z


def shoulders(outline):
    """Inset each corner along its bisector, rounding both faces of the wooden bow."""
    points = np.array(outline)
    edges = np.roll(points, -1, axis=0) - points
    unit = edges / np.linalg.norm(edges, axis=1)[:, None]
    inward = unit[:, ::-1] * (-1, 1)
    previous = np.roll(inward, 1, axis=0)
    offset = (previous+inward)/(1 + (previous*inward).sum(axis=1)[:, None])
    rings = [(0, .0036), (.001, .001), (.0036, 0), (.0184, 0), (.021, .001), (.022, .0036)]
    profiles = [points + inset*offset for _, inset in rings]
    return gw.loft(profiles, path=[(0, 0, h) for h, _ in rings], crease_deg=57)


def hanger(m):
    """Lay the shoulders flat. The trouser bar and the open hook stay clear of the board."""
    half = [(0, .037), (.017, .037), (.064, .023), (.106, .003), (.14, -.011),
            (.151, -.022), (.16, -.019), (.196, -.032), (.219, -.049), (.225, -.065),
            (.225, -.08), (.221, -.084), (.207, -.084), (.207, -.064), (.197, -.054),
            (.14, -.036), (.075, -.016), (.033, -.001), (0, .003)]
    if not m.fine:
        keep = (0, 1, 3, 7, 9, 10, 12, 13, 14, 16, 18) if m.near else (0, 7, 10, 12, 13, 18)
        half = [half[i] for i in keep]
    outline = [(-x, y) for x, y in half] + half[-2:0:-1]
    wood(m, shoulders(outline) if m.fine else gw.loft([outline], .022, crease_deg=44))
    m.disc(WALNUT, (0, -.076, .011), .0055, .414, "+x", 12)
    n = (14, 8, 5)[m.lod]
    arc = [i * 1.39*pi/n for i in range(n+1)]
    hook = [(0, .045 if m.fine else .037, .011)] + [(.028*cos(a)-.028, .072+.028*sin(a), .011) for a in arc]
    wire = profile_circle(.0034, sides=(7, 5, 3)[m.lod])
    m.put(STEEL, gw.sweep(wire, hook, round_ends=(0, .0034 if m.fine else 0), crease_deg=80))
    if m.fine:
        m.disc(BRASS, (0, .041, .011), .0054, .008, "+y", 10)
        for x in (-.215, .215):
            rivet(m, x, -.074, .022)
