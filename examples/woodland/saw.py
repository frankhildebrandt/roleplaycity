"""The through-feed circular saw. The operator stands at the left post, facing +Y."""

from dataclasses import replace
from math import cos, sin, tau

import greenware as gw
import numpy as np

from examples.restaurant.model import take_face
from examples.tontechnik.finishes import front
from examples.woodland import saw_finishes as finish
from examples.woodland.coating import planar
from examples.woodland.materials import IRON, STEEL, TEAL, ZINC


def curls(m, points, faces, count):
    """Curl sapwood strips along the slope with the bend seated in a real triangle."""
    rng = np.random.default_rng(440+count)
    slopes = np.asarray(points)[faces]
    a, b, c = slopes.swapaxes(0, 1)
    area = np.cross(b-a, c-a)[:, 2]
    for i in rng.choice(len(slopes), count, replace=False, p=area/area.sum()):
        normal = np.cross(b[i]-a[i], c[i]-a[i])
        normal /= np.linalg.norm(normal)
        angle = rng.uniform(0, tau)
        along = np.cross(normal, (cos(angle), sin(angle), 0))
        along /= np.linalg.norm(along)
        length = rng.uniform(.066, .116)
        width = .093*length*np.cross(normal, along)
        centre = slopes[i].mean(axis=0)
        strip, triangles = [], []
        for u, h in ((-.37, .1), (0, -.018), (.38, .052), (.57, .224), (.4, .359)):
            p = centre+length*(u*along+h*normal)
            j = len(strip)
            strip.extend((p-width, p+width))
            if j:
                triangles.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
        m.put(("#D2A46B", "#BF864D", "#E1BB84")[i%3], gw.mesh(strip, triangles, two_sided=True))


def heap(m, peak, rim, count):
    """Follow a broken shoulder from the discharge point down to the concrete."""
    cx, cy, height = peak
    image, origin, size = finish.chips(tuple(rim))
    points, faces = [peak], []
    if m.fine:
        corners = np.asarray(rim)
        next_corner = np.roll(corners, -1, axis=0)
        rim = np.stack((.78*corners+.22*next_corner, .22*corners+.78*next_corner), axis=1).reshape(-1, 2)
        rim += (rim-(cx, cy))*(.089*np.sin(2.84*np.arange(len(rim))))[:, None]
    else:
        rim = rim[::2]
    for i, (x, y) in enumerate(rim):
        j = i*2+1
        k = (i+1) % len(rim)*2+1
        r = .48+.11*cos(4.3*i)
        points.append((cx+r*(x-cx), cy+r*(y-cy), height*(.44+.13*sin(2.4*i))))
        points.append((x, y, 0))
        faces.extend(((0, j, k), (j, j+1, k+1), (j, k+1, k)))
    uv = (np.asarray(points)[:, :2]-origin)/size
    m.put(image, gw.mesh(points, faces, uv0=uv, crease_deg=50))
    if m.fine:
        curls(m, points, faces, count)


def cuttings(m):
    """The blade ejects a narrow tongue towards the infeed and a loose spill towards the aisle."""
    heap(m, (.113, 0, .228), [
        (.71, .03), (.51, .27), (.4, .58), (.1, .45), (-.16, .62), (-.26, .39), (-.55, .29),
        (-.52, .045), (-.69, -.21), (-.35, -.30), (-.22, -.53), (.02, -.39), (.26, -.66),
        (.45, -.40), (.67, -.23),
    ], 10)
    if m.fine:
        heap(m, (.056, -.822, .103), [
            (.39, -.78), (.29, -.69), (.12, -.54), (-.09, -.53), (-.15, -.71), (-.11, -.84),
            (-.28, -1.16), (-.16, -1.4), (-.052, -1.37), (.05, -1.17), (.22, -.97),
        ], 5)
        heap(m, (-.56, -.64, .074), [
            (-.28, -.61), (-.42, -.39), (-.56, -.43), (-.81, -.53), (-.77, -.69),
            (-.90, -.82), (-.79, -.86), (-.59, -.92), (-.47, -.79), (-.37, -.85),
        ], 4)


def feet(m, side):
    """Anchor the stands and share the centre mounting plate with the portal."""
    x = side*.58
    sole = .036 if m.fine else 0
    for y in (-3.54, 0, 3.54):
        m.box(IRON, (x, y, (.76+sole)/2), (.144, .17, .76-sole), .011)
        if m.fine and y != 0:
            plate = m.box(STEEL, (x, y, .018), (.223, .262, .036), .007)
            m.top(plate, finish.mounting_plate())
            for sign in (-1, 1):
                m.disc(ZINC, (x+sign*.084, y+sign*.101, .046), .018, .024, sides=6)
    if m.fine:
        plate = m.box(STEEL, (side*.719, 0, .018), (.492, .75, .036), .007)
        m.top(plate, finish.mounting_plate(side))
        for x in (.524, .889):
            for y in (-.337, .337):
                m.disc(ZINC, (side*x, y, .05), .022, .032, sides=6)


def rail(m, side):
    """Map all six faces at the same scale without dragging the journal marks across the bevel."""
    part = m.box(TEAL, (side*.6, 0, .81), (.14, 7.4, .23), .015)
    x, y, z = part.positions.T
    across = x-side*.6
    for axis in range(3):
        u = .5+(across if axis == 1 else y)/7.4
        v = .5+(across if axis == 2 else z-.81)/.23
        for sign in (-1, 1):
            face = take_face(part, axis, sign)
            m.parts.append((finish.rail_paint(), replace(part, indices=face, uv0=np.column_stack((u, v)))))


def frame(m):
    """Join the enamelled rails to the posts below the spindle and the bolted crosshead."""
    for side in (-1, 1):
        feet(m, side)
        rail(m, side)
        sole = .036 if m.fine else 0
        at = (side*.803, 0, (3.12+sole)/2)
        post = m.box(finish.enamel(), at, (.248, .61, 3.12-sole), .021)
        post.uv0 = .5+planar(post, at, (1, 2, 0))/(.636, 3.12-sole)
        if m.fine:
            m.box(STEEL, (side*.674, 0, .78), (.036, .594, .147), .005)
            m.box(STEEL, (side*.803, -.313, 2.463), (.203, .032, .355), .009)
            for z in (2.35, 2.576):
                m.disc(ZINC, (side*.803, -.339, z), .025, .025, "+y", 6)
            for z in (2.862, 3.218):
                m.disc(IRON, (side*.895, 0, z), .027, .809, "+y", 6)
    m.box(STEEL, (0, 0, 2.463), (1.65, .31, .17), .016)
    beam = m.box(finish.casing(yellow=True), (0, 0, 3.04), (1.951, .78, .54), .045)
    front(m, beam, finish.warning())
    front(m, beam, finish.warning(), rear=True)
    if m.fine:
        m.box(IRON, (0, 0, 2.77), (1.865, .712, .033), .007)


def feed(m, bearing):
    """Meet the lowest bark facet with the roller crowns and carry each journal through both rails."""
    if not m.near:
        m.box(STEEL, (0, 0, bearing-.078), (1.11, 7.3, .156))
        return
    for i in range(17):
        y = (i-8)*.444
        roller = m.disc(finish.roller(), (0, y, 0), .102, 1.08, "+x", 16 if m.fine else 10)
        height = bearing-roller.positions[:, 2].max()
        roller.positions[:, 2] += height
        if m.fine:
            m.disc(IRON, (0, y, height), .055, 1.368, "+x", 10)
            m.disc(ZINC, (0, y, height), .031, 1.401, "+x", 6)


def blade(m):
    """Form the gullets and the raked cutting edges in the actual outline of the saw plate."""
    x, z = .113, 1.67
    if m.fine:
        outline = []
        for i in range(32):
            for offset, radius in ((0, .566), (.39, .583), (.81, .625), (.93, .625)):
                a = tau*(i+offset)/32
                outline.append((radius*cos(a), radius*sin(a)))
        sheet = gw.loft([outline], .024, axis="+x", at=(x-.012, 0, z), crease_deg=29)
        disc = m.put(finish.blade(), sheet)
    else:
        disc = m.disc(finish.blade(), (x, 0, z), .61, .032, "+x", 36)
    disc.uv0 = .5+planar(disc, (x, 0, z), (1, 2, 0))/1.25
    m.disc(STEEL, (0, 0, z), .063, 1.54, "+x", 16)
    if m.near:
        m.disc(IRON, (x, 0, z), .131, .154, "+x", 18)
    if m.fine:
        m.disc(ZINC, (x, 0, z), .082, .205, "+x", 16)
        for side in (-1, 1):
            m.disc(IRON, (side*.653, 0, z), .137, .104, "+x", 16)
        for i in range(6):
            a = tau*i/6
            m.disc(ZINC, (x, .104*cos(a), z+.104*sin(a)), .013, .174, "+x", 6)


def push_button(m, colour, z, stop):
    """Flare the red stop cap above its collar so the three controls have distinct profiles."""
    m.disc(ZINC, (-.79, -.433, z), .066, .028, "+y", 14)
    m.disc(IRON, (-.79, -.45, z), .055, .019, "+y", 14)
    radius, height = (.059, .062) if stop else (.046, .038)
    profile = [(0, 0), (.042, 0), (radius, height-.013), (radius-.006, height-.003), (0, height)]
    cap = m.lathe(finish.button(colour), (-.79, -.458, z), profile, 16, (90, 0, 0))
    cap.uv0 = .5+planar(cap, (-.79, -.458-height/2, z), (0, 2, 1))/(2*radius)


def controls(m):
    """Seat the raised caps inside metal collars and return the armoured cable to the post."""
    at = (-.79, -.35, 1.54)
    box = m.box(finish.casing(), at, (.38, .15, .58), .023)
    box.uv0 = .5+planar(box, at, (2, 0, 1))/(.58, .38)
    front(m, box, finish.controls())
    if m.fine:
        for i, colour in enumerate(finish.BUTTONS):
            push_button(m, colour, 1.38+.16*i, stop=i == 2)
        for x in (-.93, -.65):
            for z in (1.31, 1.77):
                m.disc(ZINC, (x, -.428, z), .012, .012, "+y", 6)
        m.disc(STEEL, (-.79, -.35, 1.232), .039, .05, sides=8)
        m.disc(STEEL, (-.79, -.324, .973), .043, .057, "+y", 8)
        m.rail(IRON, [(-.79, -.35, 1.22), (-.79, -.35, 1.13), (-.79, -.45, 1.05),
                      (-.79, -.44, .973), (-.79, -.34, .973)], .019, .026, 7)


def machine(m, bearing):
    frame(m)
    feed(m, bearing)
    blade(m)
    if m.near:
        controls(m)
        cuttings(m)
