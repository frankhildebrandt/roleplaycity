"""Refine the fitting block where a pattern needs it and cut tops and bottoms from plain functions of the body.

Every field receives the pattern values and returns millimetres, positive inside the cloth. `x` and `y` start at the
breastbone and the shoulder, or at the pelvis. `a` is the distance from the centre, `u` follows the body from the
front to the middle of the back and `back` rises from 0 in front to 1 behind."""

import numpy as np

from complexion import fade
from layers_mesh import boundary
from gltf import normals
from underwear import bras, tangas
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH

# Cloth that waits outside the current cut.
ASIDE = -6


def frame(piece, scale, origin, depth):
    """Publish the pattern coordinates and split the cloth along its centre."""
    x, y, z = piece.points.T
    v = piece.values
    v.update(x=x * scale, y=1000 * (y - origin), back=fade(*depth, z), u=130 * np.arctan2(abs(x), -z - 0.035))
    piece.cut(v["x"], CLOTH)
    v["a"] = abs(v["x"])


def edges(piece):
    """Return each corner's edge as one number, its length in millimetres and whether it closes the whole piece."""
    start, end = piece.faces, np.roll(piece.faces, -1, axis=1)
    keys = np.minimum(start, end) * len(piece.points) + np.maximum(start, end)
    length = 1000 * np.linalg.norm(piece.points[end] - piece.points[start], axis=2)
    rim = np.sort(boundary(piece.faces), axis=1) @ [len(piece.points), 1]
    return keys, np.where(np.isin(keys, rim), 0, length)


def halve(piece, keys, chosen):
    """Split edges at their middle. No triangle may own more than one of them."""
    size = len(piece.points)
    a, b = chosen // size, chosen % size
    for name, data in piece.values.items():
        piece.values[name] = np.concatenate((data, (data[a] + data[b]) / 2))
    row, i = np.nonzero(np.isin(keys, chosen))
    j, k = (i + 1) % 3, (i + 2) % 3
    middle = size + np.searchsorted(chosen, keys[row, i])
    seam = (piece.uv[row, i] + piece.uv[row, j]) / 2
    first, second = piece.faces[row].copy(), piece.faces[row].copy()
    corners, others = piece.uv[row].copy(), piece.uv[row].copy()
    each = np.arange(len(row))
    first[each, j], corners[each, j] = middle, seam
    second[each, i], others[each, i] = middle, seam
    piece.faces[row], piece.uv[row] = first, corners
    piece.faces = np.vstack((piece.faces, second))
    piece.uv = np.concatenate((piece.uv, others))
    piece.material = np.append(piece.material, piece.material[row])


def curved(values, keys, size, field, tolerance):
    """Tell which edges cannot carry a field on a straight line within the tolerance in millimetres."""
    a, b = keys // size, keys % size
    middle = {name: (data[a] + data[b]) / 2 for name, data in values.items() if data.ndim == 1 or name == "points"}
    d = field(values)
    return d, abs(field(middle) - (d[a] + d[b]) / 2) > tolerance


def refine(piece, field, step=7, tolerance=0.7, *, near=True, detail=1000):
    """Bisect the triangles in which the zero line of a field bends, until their edges fall below the step.
    Without near, the whole field counts, as for a raised surface. Shapes smaller than a source triangle need edges no
    longer than the detail. Triangles on the rim of the whole piece keep their shape."""
    rim = np.unique(boundary(piece.faces))
    for _ in range(60):
        keys, length = edges(piece)
        longest = length.argmax(axis=1)
        each = np.arange(len(keys))
        own, size = keys[each, longest], length[each, longest]
        d, bent = curved(piece.values, keys, len(piece.points), field, tolerance)
        coarse = (size > step) & (bent.any(axis=1) | (size > detail)) & (piece.material >= 0)
        coarse &= ~np.isin(piece.faces, rim).any(axis=1)
        if near:
            coarse &= abs(d[piece.faces]).min(axis=1) < 0.7 * size
        wanted = np.unique(own[coarse])
        beside = np.isin(keys, wanted).any(axis=1)
        votes, count = np.unique(own, return_counts=True)
        chosen = votes[(count == 2) & np.isin(votes, own[beside])]
        if not len(wanted) or not len(chosen):
            return
        halve(piece, keys, chosen)


def panel(piece, field, role=BAND, step=7, detail=1000):
    """Turn the cloth where a field is negative into another material."""
    refine(piece, field, step, detail=detail)
    piece.cut(field(piece.values), role)


def line(piece, field, width=3, role=STITCH, within=(), step=8):
    """Sew a seam or a flat ribbon along the zero line of a field, where every limit is positive."""
    refine(piece, field, step)
    for limit in within:
        piece.cut(limit(piece.values), ASIDE)
    piece.seam(field(piece.values), width, role)
    piece.material[piece.material == ASIDE] = CLOTH


def hole(piece, field, width=4, role=STITCH, step=6):
    """Open the cloth where a field is negative and bind the edge."""
    refine(piece, field, step)
    piece.values["hole"] = field(piece.values)
    piece.cut(piece.values["hole"], SKIN)
    piece.binding(piece.values["hole"], width, role)


def bridge(piece, areas, ribbons, width, role=BAND):
    """Open the cloth where every area is negative and leave only ribbons across the gap."""
    for area in areas:
        piece.cut(-area(piece.values), ASIDE)
    for ribbon in ribbons:
        piece.seam(ribbon(piece.values), width, role)
    piece.material[piece.material == CLOTH] = SKIN
    piece.material[piece.material == ASIDE] = CLOTH


def crease(piece, area, folds, seams=(), width=2):
    """Lay an edge along every fold and a seam along every valley where the area is negative, so that pleats stay
    sharp on large triangles."""
    refine(piece, area)
    piece.cut(-area(piece.values), ASIDE)
    for fold in folds:
        piece.cut(fold(piece.values), CLOTH)
    for seam in seams:
        piece.seam(seam(piece.values), width)
    piece.material[piece.material == ASIDE] = CLOTH


def publish(piece, step, detail, **fields):
    for field in fields.values():
        refine(piece, field, step, detail=detail)
    for name, field in fields.items():
        piece.values[name] = field(piece.values)


def top(piece, block, *, neck, arm, hem, bind=(5, STITCH), sleeve=(4, STITCH), band=(14, BAND), step=11,
        detail=1000):
    """Cut the upper half along its neckline, armholes and hem and bind each edge."""
    frame(piece, 175 / block.width, block.shoulder, (-0.055, 0.005))
    publish(piece, step, detail, neck=neck, arm=arm, hem=hem)
    for name in ("arm", "hem", "neck"):
        piece.cut(piece.values[name], SKIN)
    for name, edge in (("hem", band), ("arm", sleeve), ("neck", bind)):
        piece.binding(piece.values[name], *edge)


def bottom(piece, block, *, rise, leg, band=(14, BAND), bind=(4, STITCH), step=13,
           detail=1000):
    """Cut the lower half. The waistband comes first and stays whole where the leg opening reaches it."""
    tangas.fit_waist(piece, block.hip)
    frame(piece, 1000, block.hip, (-0.080, 0.008))
    publish(piece, step, detail, rise=rise, hem=leg)
    piece.cut(piece.values["rise"], SKIN)
    piece.binding(piece.values["rise"], *band)
    piece.cut(piece.values["hem"], LEGS)
    piece.binding(piece.values["hem"], *bind)


def relief(piece, height, step=0):
    """Raise the cloth by a height in millimetres and turn its normals with the new surface. A step above zero first
    splits the cloth wherever the height bends."""
    if step:
        refine(piece, height, step, 0.5, near=False)
    v = piece.values
    cloth = piece.faces[piece.material >= 0]
    flat = normals(v["outer"], cloth)
    fixed = np.unique(piece.faces[piece.material < 0])
    lift = height(v)
    lift[fixed] = 0
    v["outer"] = v["outer"] + 0.001 * lift[:, None] * v["normal"]
    turned = v["normal"] + normals(v["outer"], cloth) - flat
    free = np.setdiff1d(cloth, np.append(fixed, boundary(cloth)))
    v["normal"][free] = (turned / np.linalg.norm(turned, axis=1)[:, None])[free]


def both(front, rear):
    """Blend the front and the back pattern at the side seams."""
    return lambda v: front(v) + v["back"] * (rear(v) - front(v))


def ahead(field, side=0):
    """Keep a panel off the back, or off the front with side = 1."""
    return lambda v: field(v) + 400 * abs(v["back"] - side)


def front(v):
    return 100 * (0.5 - v["back"])


def rear(v):
    return -front(v)


def above(height):
    return lambda v: v["y"] - height


def below(height):
    return lambda v: height - v["y"]


def clear(inner, v):
    """Lead a narrow neckline outwards above the shoulder, before it meets the edge of the head."""
    return inner + fade(15, 65, v["y"]) * max(0, 82 - inner)


def scoop(inner, depth, radius):
    return lambda v: bras.scoop(v["a"], v["y"], clear(inner, v), -depth, radius)


def vee(inner, depth, slope, soft=0.8):
    return lambda v: np.maximum(v["a"] - clear(inner, v), soft * (slope * v["a"] - depth - v["y"]))


def armhole(outer, *, power=2, rear=0):
    """Lead the armhole from the shoulder to the side seam. A rear value pulls it towards a racer back."""
    def field(v):
        descent = np.clip((16 - v["y"]) / 159, 0, 1)
        start = outer - rear * v["back"] * fade(47, -38, v["y"])
        return start + (180 - start) * descent**power - v["a"]
    return field


def classic(*values):
    """Reuse the neckline and the armhole of a fitted bra from the first collection."""
    cut = bras.Cut(*values)
    return tuple(lambda v, i=i: bras.straps(cut, v["a"], v["y"], v["back"])[i] for i in (0, 1))


def level(drop, shape=lambda v: 0):
    """Cut a hem at a depth below the shoulder. A positive shape shortens it."""
    return lambda v: v["y"] + drop - shape(v)


def waistline(hip, front, back, *, slope=0):
    """Dip the waist evenly from both hips towards the centre."""
    return lambda v: (hip + slope * v["x"] - v["y"]
                      - (hip - front - v["back"] * (back - front)) * fade(140, 0, v["a"]))


def highleg(bib, seat):
    """Use the half-widths of the front and the seat as in underwear.tangas."""
    cut = tangas.Cut("", 0, 0, 0, 0, bib, seat)
    return lambda v: tangas.opening(cut, v["x"], v["y"], v["back"])


def leg(inside, outside):
    """Cut a short leg between two heights at the inner and the outer thigh."""
    return lambda v: v["y"] - inside - fade(24, 194, v["a"]) * (outside - inside)
