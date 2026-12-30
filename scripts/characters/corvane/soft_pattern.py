"""Draw outlines as smooth curves in millimetres. A field is positive on the cloth and negative beside it."""

import numpy as np

from layers_mesh import boundary
from underwear.atelier import upper
from underwear.panels import BAND, CLOTH, SKIN, STITCH
from underwear.ties import strap as strap_edges

FAR = 420


def curve(points, rounds=3):
    """Round the corners of an open line. A point given twice stays sharp."""
    path = np.asarray(points, float)
    for _ in range(rounds):
        a, b = path[:-1], path[1:]
        inner = np.stack((0.75 * a + 0.25 * b, 0.25 * a + 0.75 * b), axis=1).reshape(-1, 2)
        path = np.vstack((path[:1], inner[1:-1], path[-1:]))
    return path


def distance(x, y, path):
    """Measure the way to the nearest point of a line."""
    a, along = path[:-1], np.diff(path, axis=0)
    square = np.maximum(1e-9, np.sum(along**2, axis=1))
    dx, dy = x[:, None] - a[:, 0], y[:, None] - a[:, 1]
    share = np.clip((dx * along[:, 0] + dy * along[:, 1]) / square, 0, 1)
    return np.hypot(dx - share * along[:, 0], dy - share * along[:, 1]).min(axis=1)


def patch(x, y, path):
    """Return a field that is positive inside a closed line."""
    ring = np.vstack((path, path[:1]))
    (ax, ay), (bx, by) = ring[:-1].T, ring[1:].T
    crossing = (ay > y[:, None]) != (by > y[:, None])
    rise = np.where(ay == by, 1, by - ay)
    inside = (crossing & (x[:, None] < ax + (y[:, None] - ay) * (bx - ax) / rise)).sum(axis=1) % 2 == 1
    return np.where(inside, 1, -1) * distance(x, y, ring)


def panel(x, y, *points):
    """Cover a rounded shape."""
    return patch(x, y, curve((*points, points[0]))[:-1])


def neck(x, y, *points):
    """Free everything above a line that runs from the centre to both shoulders or to the outside of both arms."""
    if points[-1][0] >= 170:
        points = (*points, (FAR, points[-1][1]))
    half = curve(points)
    mirrored = half[::-1] * [-1, 1]
    top = [(half[-1, 0], FAR), (-half[-1, 0], FAR)]
    return -patch(x, y, np.vstack((mirrored, half, top)))


def arm(x, y, *points):
    """Free the sleeves beside a line that runs from the shoulder to the side."""
    line = curve((*points, (180, points[-1][1] - 30), (182, -FAR)))
    outside = [(FAR, -FAR), (FAR, FAR), (points[0][0], FAR)]
    return -patch(abs(x), y, np.vstack((line, outside)))


def strap(x, y, width, *points):
    """Lead a ribbon along a line."""
    return width / 2 - distance(x, y, curve(points))


def straps(x, y, width, *points):
    """Lead the same ribbon over both halves of the body."""
    return strap(abs(x), y, width, *points)


def nape(x, y, inner, outer):
    """Lead both straps of a halter towards the bow at the nape."""
    return both(*strap_edges(abs(x), y, inner, outer))


def either(*fields):
    return np.maximum.reduce(fields)


def both(*fields):
    return np.minimum.reduce(fields)


def blend(front, back, rear):
    """Join the drawing of the front to the one of the back across the shoulders and the sides."""
    return front + rear * (back - front)


def longest(faces, points):
    """Number all edges and return the longest one of every triangle."""
    edges = np.sort(np.stack((faces, np.roll(faces, -1, axis=1)), axis=2), axis=2)
    ids, index, shared = np.unique(edges.reshape(-1, 2), axis=0, return_inverse=True, return_counts=True)
    index = index.reshape(-1, 3)
    length = 1000 * np.linalg.norm(points[ids[:, 0]] - points[ids[:, 1]], axis=1)
    order = np.empty(len(ids), int)
    order[np.argsort(np.round(length, 4), kind="stable")] = np.arange(len(ids))
    side = order[index].argmax(axis=1)
    return ids, index, side, np.take_along_axis(index, side[:, None], axis=1)[:, 0], length, shared


def densify(piece, near, limit):
    """Halve edges above limit millimetres wherever a triangle reaches a zero of near(). The seams to the neck, the arms
    and the legs keep their corners."""
    while True:
        ids, index, side, edge, length, shared = longest(piece.faces, piece.points)
        wanted = (near()[piece.faces].min(axis=1) < 0.6 * length[edge]) & (length[edge] > limit)
        for _ in range(12):
            wanted |= np.isin(index, edge[wanted]).any(axis=1)
        agreed = np.bincount(edge, minlength=len(ids)) == shared
        chosen = agreed & (shared == 2) & np.isin(np.arange(len(ids)), edge[wanted])
        if not chosen.any():
            return
        halve(piece, ids, chosen, side, chosen[edge], edge)


def halve(piece, ids, chosen, side, rows, edge):
    """Split the chosen edges in their middle."""
    fresh = np.full(len(ids), -1)
    fresh[chosen] = len(piece.points) + np.arange(chosen.sum())
    a, b = ids[chosen].T
    for key, data in piece.values.items():
        piece.values[key] = np.concatenate((data, 0.5 * (data[a] + data[b])))
    turn = (side[rows, None] + np.arange(3)) % 3
    i, j, k = np.take_along_axis(piece.faces[rows], turn, axis=1).T
    u, v, w = np.take_along_axis(piece.uv[rows], turn[:, :, None], axis=1).transpose(1, 0, 2)
    middle, uv = fresh[edge[rows]], 0.5 * (u + v)
    halves = np.vstack((np.column_stack((i, middle, k)), np.column_stack((middle, j, k))))
    corners = np.concatenate((np.stack((u, uv, w), axis=1), np.stack((uv, v, w), axis=1)))
    piece.faces = np.vstack((piece.faces[~rows], halves))
    piece.uv = np.concatenate((piece.uv[~rows], corners))
    piece.material = np.append(piece.material[~rows], np.tile(piece.material[rows], 2))


def lay(piece, block, draw, fine, lower):
    """Publish the pattern coordinates, refine the block along the drawn edges and the hem and return their fields."""
    upper(piece, block)

    def fields():
        x, y, back = (piece.values[key] for key in ("x", "y", "back"))
        first, *others = draw(x, y, back)
        return both(first, 179 - abs(x)), *others

    densify(piece, lambda: np.minimum.reduce([abs(field) for field in fields()[:-1]]), fine)
    densify(piece, lambda: abs(fields()[-1]), lower)
    return fields()


def cloth(piece, block, draw, *, rim=4, band=12, role=STITCH, lower=BAND, fine=20, wave=24):
    """Cut a top from one outline and a hem and bind both edges."""
    piece.values["edge"], piece.values["hem"] = lay(piece, block, draw, fine, wave)
    finish_edges(piece, {"edge": (rim, role), "hem": (band, lower)})


def shirt(piece, block, draw, *, rim=(6, 6), band=10, role=STITCH, side=STITCH, lower=BAND, fine=20,
          wave=24):
    """Cut a top whose neckline and armholes have bindings of their own."""
    v = piece.values
    v["neck"], v["arm"], v["hem"] = lay(piece, block, draw, fine, wave)
    v["edge"] = both(v["neck"], v["arm"])
    finish_edges(piece, {"arm": (rim[1], side), "hem": (band, lower), "neck": (rim[0], role)})


def finish_edges(piece, edges):
    """Cut the hem first, so that no other edge reaches the seam at the waist, and bind everything afterwards."""
    for key in sorted(edges, key="hem".__ne__):
        piece.cut(piece.values[key], SKIN)
    tidy(piece)
    for key, (width, role) in edges.items():
        if width:
            piece.binding(piece.values[key], width, role)


def fans(faces, point):
    """Group the triangles around a corner by their shared edges."""
    groups = []
    for row in np.flatnonzero((faces == point).any(axis=1)):
        rim = set(faces[row]) - {point}
        touching = [group for group in groups if group[1] & rim]
        groups = [group for group in groups if not group[1] & rim]
        groups.append(([row, *(i for rows, _ in touching for i in rows)], rim.union(*(other for _, other in touching))))
    return sorted((rows for rows, _ in groups), key=len)


def tidy(piece):
    """Take away cloth that hangs on a single corner, since no elastic can follow such an edge."""
    while True:
        cloth_rows = np.flatnonzero(piece.material >= 0)
        faces = piece.faces[cloth_rows]
        starts, count = np.unique(boundary(faces)[:, 0], return_counts=True)
        branches = starts[count > 1]
        if not len(branches):
            return
        for point in branches:
            for rows in fans(faces, point)[:-1]:
                piece.material[cloth_rows[rows]] = SKIN


def front(v, reach=300):
    """Push a field out of the back."""
    return reach * v["back"]


def line(piece, distance, width=2.5, role=STITCH, keep=None):
    """Stitch along the zero of a field, only where keep(values) holds."""
    temporary = -4
    piece.seam(distance, width, temporary)
    rows = piece.material == temporary
    kept = np.ones(len(rows), bool) if keep is None else keep(piece.values)[piece.faces].mean(axis=1) > 0.5
    piece.material[rows] = np.where(kept[rows], role, CLOTH)


def inlay(piece, key, draw, *, fill=BAND, width=2.5, fine=12):
    """Set a shape into the cloth with a stitched edge. A field of draw(values) is positive inside."""
    densify(piece, lambda: abs(draw(piece.values)), fine)
    piece.values[key] = draw(piece.values)
    piece.seam(piece.values[key], width)
    if fill is not None:
        piece.cut(-piece.values[key], fill)


def placket(piece, x, low, high, half):
    """Lay a strip with two stitched edges down the front."""
    inlay(piece, "placket", lambda v: both(half - abs(v["x"] - x), v["y"] - low, high - v["y"]) - front(v), fine=10)


def before(v):
    return v["back"] < 0.5
