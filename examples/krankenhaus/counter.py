"""Loose reception supplies. The paper rests in a tilted rack and a recessed dispenser."""

from itertools import accumulate
from math import copysign, cos, dist, pi, sin, tau


def cradle(m):
    """Fold up two cheeks and roll a brass edge around the thumb cutout."""
    for x in (-.049, .046):
        side = [(-.018, .007), (.002, .007), (.011, .049), (.007, .049), (-.018, .028)]
        m.solid("petrol", [(x, y, z) for y, z in side], [(x + .003, y, z) for y, z in side])
    notch = [(.022 * cos(i * pi / 8), .029 - .012 * sin(i * pi / 8)) for i in range(9)]
    edge = [(.049, .027), (.047, .029), *notch, (-.047, .029), (-.049, .027)]
    lip = [(-.049, .007), (.049, .007), *edge]
    m.solid("petrol", [(x, -.018, z) for x, z in lip], [(x, -.021, z) for x, z in lip])
    m.tube("brass", [(x, -.0195, z) for x, z in edge], .0016, 6, (0, 1, 0))


def kartenhalter(m):
    """Support staggered 85 × 55 mm appointment cards on a non-slip foot."""
    m.finishes = {"lack": "beschlag"}
    angle = .22

    def seat(depth, height, x=0):
        """Align parallel sheets along their common baseline."""
        return x, -.003 + depth / cos(angle) + height * sin(angle), .008 + height * cos(angle)

    m.smooth_rounds = True
    if m.lod:
        height = .026 if m.lod == 2 else .008
        m.box("petrol", (0, 0, height / 2), (.110, .061, height))
        m.box("linen", seat(-.0065, .0275), (.085, .013, .055), pitch=-angle)
        if m.lod == 1:
            m.box("petrol", (0, -.0195, .018), (.098, .003, .021))
            m.box("petrol", seat(.002, .023), (.098, .004, .046), pitch=-angle)
        return
    m.rounded("rubber", (0, 0, .001), (.102, .053, .002), .008, steps=2)
    m.rounded("petrol", (0, 0, .005), (.110, .061, .006), .011, .0015)
    m.rounded("petrol", seat(.002, .023), (.092, .004, .046), .004, .001, True, pitch=-angle)
    cradle(m)
    for i, paper in enumerate(("linen", "cream", "linen")):
        m.box(paper, seat(-.002 - i * .004, .0275), (.085, .004, .055), pitch=-angle)
    m.rounded("linen", seat(-.0125, .0275, .001), (.085, .001, .055), .002,
              upright=True, pitch=-angle, artwork="termin")


def carton(m):
    """Curve the printed sleeve into a soft shoulder and down into the oval slot."""
    n = 32
    circle = [(cos(i * tau / n), sin(i * tau / n)) for i in range(n)]

    def ring(w, d, z, p):
        return [(w * copysign(abs(x)**p, x), d * copysign(abs(y)**p, y), z) for x, y in circle]

    previous = ring(.106, .052, 0, .24)
    m.part("petrol", previous, [reversed(range(n))])
    faces = [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    for colour, w, d, z, power in (("petrol", .111, .057, .005, .24), ("tuch", .111, .057, .057, .24),
                                   ("foam", .108, .054, .065, .24), ("frost", .101, .048, .070, .32),
                                   ("frost", .066, .018, .069, .78), ("aqua", .060, .014, .067, 1),
                                   ("slate", .058, .013, .058, 1)):
        current = ring(w, d, z, power)
        if colour == "tuch":
            lengths = [dist(previous[i], previous[(i + 1) % n]) for i in range(n)]
            perimeter = sum(lengths)
            uv = [s / perimeter for s in accumulate(lengths, initial=0)]
            for i, (a, b) in enumerate(zip(uv, uv[1:]), len(m.faces)):
                m.prints[i] = [(a, .002), (b, .002), (b, .248), (a, .248)]
        m.smooth_faces.update(range(len(m.faces), len(m.faces) + n))
        m.part(colour, previous + current, faces)
        previous = current
    m.part("marine", previous, [range(n)])


def tissue(m):
    """Gather the sheet in the slot, then let its free edge fan out and curl forward."""
    columns, rows = ((28, 8), (8, 3), (4, 1))[m.lod]
    points, faces, uv = [], [], []
    for j in range(rows + 1):
        t = j / rows
        for i in range(columns + 1):
            u = 2 * i / columns - 1
            fold = max(0, t + .34 * u - 1.125)
            x = (.044 + .028 * t) * u + .009 * t**2 - .036 * fold
            y = (.005 + .009 * t) * sin(7.5 * u - .9 * t) - .017 * t**3 * (1 - u)
            y += .0038 * t * sin(17 * u + 3 * t) - .105 * fold
            z = .058 + t * (.088 - .028 * u**2 + .009 * sin(4 * u)) - .008 * t**3 * cos(7 * u)
            z += .0018 * t**3 * sin(24 * u) - .052 * fold
            points.append((x, y, z))
            uv.append((i / columns, (72 + 176 * t) / 256))
            if i < columns and j < rows:
                a = len(points) - 1
                faces.append((a, a + 1, a + columns + 2, a + columns + 1))
    if not m.lod:
        for index, face in enumerate(faces, len(m.faces)):
            m.prints[index] = [uv[i] for i in face]
    m.smooth_faces.update(range(len(m.faces), len(m.faces) + len(faces)))
    m.part("linen" if m.lod else "tuch", points, faces)


def tuchbox(m):
    m.finishes = {"lack": "beschlag", "tuch": "karton"}
    if not m.lod:
        carton(m)
    elif m.lod == 1:
        m.rounded("jade", (0, 0, .035), (.222, .114, .070), .015, steps=1)
        m.rounded("slate", (0, 0, .069), (.123, .030, .003), .014, steps=1)
    else:
        m.box("jade", (0, 0, .035), (.222, .114, .070))
    tissue(m)
