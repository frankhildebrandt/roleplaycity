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
    """Seat the belly of each tapered shaving in a slope and turn up its broken ends."""
    rng = np.random.default_rng(440+len(points))
    slopes = points[faces]
    a, b, c = slopes.swapaxes(0, 1)
    area = np.cross(b-a, c-a)[:, 2]
    area[slopes[:, :, 2].mean(axis=1) < .36*points[:, 2].max()] = 0
    for i in rng.choice(len(slopes), count, replace=False, p=area/area.sum()):
        normal = np.cross(b[i]-a[i], c[i]-a[i])
        normal /= np.linalg.norm(normal)
        angle = rng.uniform(0, tau)
        along = np.cross(normal, (cos(angle), sin(angle), 0))
        along /= np.linalg.norm(along)
        length = rng.uniform(.089, .134)
        width = rng.uniform(.012, .018)*np.cross(normal, along)
        rise = rng.uniform(.27, .47)
        centre = slopes[i].mean(axis=0)
        strip, triangles = [], []
        for u, h, w in ((-.44, .096, .55), (0, -.009, 1), (.27, .094, .91),
                        (.28, rise*.82, .74), (.044, rise, .35)):
            p = centre+length*(u*along+h*normal)
            j = len(strip)
            strip.extend((p-w*width, p+w*width+u*.009*along))
            if j:
                triangles.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
        paint = ("#F8CE8D", "#FFE8BB", "#ECAE60")[i%3]
        m.put(paint, gw.mesh(strip, triangles))
        m.put("#DFA664", gw.mesh(strip, [(a, c, b) for a, b, c in triangles]))


def heap(m, crest, rim, count):
    """Join the spill to an offset crown and stitch across the top without a common apex."""
    cx, cy, height = crest
    image, origin, size = finish.chips(tuple(rim))
    rim = np.asarray(rim if m.fine else rim[::2])
    n = len(rim)
    angle = np.arange(n)*tau/n+.14
    oval = np.column_stack((np.cos(angle), np.sin(angle)))
    crown = (cx, cy)+.15*np.ptp(rim, axis=0)*oval
    level = .93+.05*np.cos(angle)+.02*np.sin(2*angle)
    rings = [np.column_stack((crown, height*level))]
    if m.fine:
        shoulder = .5*rim+.25*(np.roll(rim, 1, axis=0)+np.roll(rim, -1, axis=0))
        level = .39+.06*np.sin(2*angle)+.04*np.cos(3*angle)
        rings.append(np.column_stack((.57*shoulder+.43*crown, height*level)))
    rings.append(np.column_stack((rim, np.zeros(n))))
    faces = []
    for i in range(n-2):
        a, b = i//2, n-1-i//2
        faces.append((a+1, b-1, b) if i%2 else (a, a+1, b))
    for i in range(n):
        j = (i+1)%n
        faces.extend(((i, i+n, j+n), (i, j+n, j)))
    if m.fine:
        following = np.roll(rim, -1, axis=0)
        split = (rim+following)/2
        amount = .18+.14*np.sin(2.65*np.arange(n))
        split += amount[:, None]*(rings[1][:, :2]-split)
        rings.append(np.column_stack((split, np.zeros(n))))
        for i in range(n):
            a, b = n+i, n+(i+1)%n
            faces.extend(((a, a+n, a+2*n), (a, a+2*n, b), (b, a+2*n, b+n)))
    points = np.vstack(rings)
    uv = (points[:, :2]-origin)/size
    m.put(image, gw.mesh(points, faces, uv0=uv))
    if m.fine:
        curls(m, points, faces, count)


def cuttings(m):
    """The blade ejects a narrow tongue towards the infeed and a loose spill towards the aisle."""
    heap(m, (.072, -.086, .142), [
        (.464, .03), (.433, .27), (.37, .47), (.1, .51), (-.16, .6), (-.29, .39), (-.45, .29),
        (-.468, .045), (-.443, -.23), (-.35, -.37), (-.22, -.51), (.02, -.47), (.23, -.56),
        (.39, -.40), (.465, -.23),
    ], 5)
    if m.fine:
        heap(m, (.046, -.897, .073), [
            (.39, -.83), (.29, -.69), (.12, -.56), (-.09, -.53), (-.15, -.71), (-.18, -.89),
            (-.28, -1.16), (-.16, -1.4), (-.052, -1.37), (.105, -1.14), (.29, -1.033),
        ], 2)
        heap(m, (-.6, -.692, .052), [
            (-.305, -.644), (-.401, -.5), (-.535, -.416), (-.76, -.445), (-.85, -.58),
            (-.935, -.73), (-.794, -.859), (-.664, -.934), (-.479, -.906), (-.336, -.833),
        ], 2)


def support(m, x, y, sole):
    """Keep the profile's bevels in bare iron and fit each oil streak between the two welds."""
    leg = m.box(IRON, (x, y, (.76+sole)/2), (.144, .17, .76-sole), .011)
    for axis in (0, 1):
        for sign in (-1, 1):
            face = take_face(leg, axis, sign)
            plane = leg.positions[:, (1-axis, 2)]*(sign*np.sign(x), 1)
            edge = plane[face].reshape(-1, 2)
            uv = (plane-edge.min(axis=0))/np.ptp(edge, axis=0)
            m.parts.append((finish.support(), replace(leg, indices=face, uv0=uv)))


def feet(m, side):
    """Anchor the stands and share the centre mounting plate with the portal."""
    x = side*.58
    sole = .036 if m.fine else 0
    for y in (-3.54, 0, 3.54):
        support(m, x, y, sole)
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
