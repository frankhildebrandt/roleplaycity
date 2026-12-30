"""Draw outlines, straps and windows as smooth lines in millimetres and cut them exactly out of the torso."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from layers_mesh import boundary
from underwear.panels import CLOTH, SKIN

FRONT, BACK = 0, 1
FAR = 400


class Line(NamedTuple):
    """One strap, seam or tape. Mirrored lines repeat on the other half of the body, and a
    halter narrows to its tip behind the neck."""
    points: tuple
    width: float
    side: int = FRONT
    mirror: bool = True
    tip: float = 0


def smooth(points, closed=False, rounds=3):
    """Round the corners of a control polygon. A repeated point keeps its corner sharp."""
    line = np.array(points, float)
    for _ in range(rounds):
        after = np.roll(line, -1, axis=0) if closed else line[1:]
        before = line if closed else line[:-1]
        inner = np.stack((0.75 * before + 0.25 * after, 0.25 * before + 0.75 * after), axis=1).reshape(-1, 2)
        line = inner if closed else np.vstack((line[:1], inner[1:-1], line[-1:]))
    return line[np.append(True, np.linalg.norm(np.diff(line, axis=0), axis=1) > 1e-6)]


def whole(points):
    """Complete a half that starts at the centre with its mirror image."""
    if points[0][0] < 0:
        return points
    return [(-x, y) for x, y in points[:0:-1]] + list(points)


def near(line, x, y, slant=1):
    """Return the distance to an open line and the side of it on which each point lies. The slant is the share of a
    sideways step that the front view still shows where the body turns away."""
    place = np.column_stack((x, y))[:, None]
    start, along = line[:-1], np.diff(line, axis=0)
    share = np.clip(np.sum((place - start) * along, axis=2) / np.sum(along**2, axis=1), 0, 1)
    offset = place - start - share[:, :, None] * along
    distance = np.hypot(offset[:, :, 0] / np.reshape(slant, (-1, 1)), offset[:, :, 1])
    row, best = np.arange(len(x)), distance.argmin(axis=1)
    turn = along[best, 0] * offset[row, best, 1] - along[best, 1] * offset[row, best, 0]
    return distance[row, best], np.where(turn < 0, -1, 1)


def inside(ring, x, y):
    """Return the signed distance to a closed outline, positive within."""
    a, b = ring, np.roll(ring, -1, axis=0)
    crossing = (a[:, 1] > y[:, None]) != (b[:, 1] > y[:, None])
    slope = (b[:, 0] - a[:, 0]) / np.where(b[:, 1] == a[:, 1], 1, b[:, 1] - a[:, 1])
    within = (crossing & (x[:, None] < a[:, 0] + slope * (y[:, None] - a[:, 1]))).sum(axis=1) % 2 == 1
    return np.where(within, 1, -1) * near(np.vstack((ring, ring[:1])), x, y)[0]


def panel(top, hem, x, y):
    """Measure a panel between its upper edge and its hem, which both run past the side of the body."""
    return inside(np.vstack((smooth(whole(top)), smooth(whole(hem))[::-1])), x, y)


def join(*fields, radius=4):
    """Unite overlapping pieces of cloth and fill the corners between them."""
    peak = np.max(fields, axis=0)
    return peak + radius * np.log(sum(np.exp((field - peak) / radius) for field in fields))


def copies(lines):
    """Repeat every mirrored line on the other half."""
    for line in lines:
        yield line
        if line.mirror:
            yield line._replace(points=tuple((-x, y) for x, y in line.points))


def refine(piece, chosen):
    """Split every chosen triangle into four and close its neighbours. The outer border of the block stays as it is."""
    faces = piece.faces
    a, b = np.sort(np.stack((faces, np.roll(faces, -1, axis=1))), axis=0)
    keys = a * len(piece.points) + b
    rim = np.sort(boundary(faces), axis=1) @ [len(piece.points), 1]
    marked = np.setdiff1d(keys[chosen], rim)
    ends = np.column_stack(np.divmod(marked, len(piece.points)))
    size = len(piece.points)
    for name, data in piece.values.items():
        piece.values[name] = np.concatenate((data, data[ends].mean(axis=1)))
    split = np.isin(keys, marked)
    middle = size + np.searchsorted(marked, keys)
    plain = ~split.any(axis=1)
    rows, uvs, labels = [faces[plain]], [piece.uv[plain]], [piece.material[plain]]
    for row in np.flatnonzero(~plain):
        corner, uv = faces[row], piece.uv[row]
        ring, chart, halves = [], [], []
        for i in range(3):
            ring.append(corner[i])
            chart.append(uv[i])
            if split[row, i]:
                halves.append(len(ring))
                ring.append(middle[row, i])
                chart.append((uv[i] + uv[(i + 1) % 3]) / 2)
        fans = triangles(len(ring), halves)
        rows.append(np.array(ring)[fans])
        uvs.append(np.array(chart)[fans])
        labels.append(np.full(len(fans), piece.material[row]))
    piece.faces, piece.uv, piece.material = np.vstack(rows), np.concatenate(uvs), np.concatenate(labels)


def triangles(count, halves):
    """List the triangles of a face whose corners and split points run around it."""
    if count == 6:
        return [(0, 1, 5), (1, 2, 3), (3, 4, 5), (1, 3, 5)]
    first = halves[0]
    if count == 4:
        return [(first, (first + 1) % 4, (first + 2) % 4), (first, (first + 2) % 4, (first + 3) % 4)]
    start = next(i for i in halves if (i + 2) % 5 in halves)
    a, b, c, d, e = ((start + i) % 5 for i in range(5))
    return [(a, b, c), (a, c, e), (c, d, e)]


def place(piece):
    """Return the pattern coordinates and the slant of the cloth towards the side."""
    x, _, z = piece.values["normal"].T
    return piece.values["x"], piece.values["y"], np.maximum(0.3, abs(z) / np.hypot(x, z))


def beyond(piece, side):
    """Push away everything on the other side of the body. Front and back overlap briefly on the shoulder."""
    return FAR * fade(0.5, 0.7, abs(side - piece.values["back"]))


def crease(piece, line, role=CLOTH, reach=13):
    """Run an edge of the mesh along the middle of a line, so that narrow tapes keep an even width."""
    path, apart = smooth(line.points), -7
    distance, side = near(path, *place(piece))
    distance = distance + beyond(piece, line.side)
    close = (distance[piece.faces].min(axis=1) < reach) & (piece.material == role)
    piece.material[close] = apart
    piece.cut(distance * side, apart - 1, apart)
    piece.material[piece.material <= apart] = role


def tape(piece, line):
    """Measure how far a tape reaches beyond each point, positive on the tape."""
    distance, _ = near(smooth(line.points), *place(piece))
    return line.width / 2 - distance - beyond(piece, line.side)


def sides(piece, front, back):
    """Blend the front pattern into the back pattern below the arm and on the shoulder."""
    weight = piece.values["back"]
    return front + weight * (back - front)


def girth(line, x):
    """Return half the width of a strap."""
    if not line.tip:
        return line.width / 2
    return line.tip + (line.width / 2 - line.tip) * fade(14, 60, abs(x))


def straps(piece, lines, side):
    v = piece.values
    return [girth(line, v["x"]) - near(smooth(line.points), v["x"], v["y"])[0]
            for line in lines if line.side == side]


def holes(piece, cut):
    """Measure the distance to the nearest window, negative within."""
    v, found = piece.values, [np.full(len(piece.points), float(FAR))]
    for window in copies(cut.windows):
        found.append(beyond(piece, window.side) - inside(smooth(window.points, closed=True), v["x"], v["y"]))
    return np.min(found, axis=0)


def measure(piece, cut):
    """Store the distances to the hem, the windows, the bare panels and the whole outline."""
    v, lines = piece.values, list(copies(cut.straps))
    x, y = v["x"], v["y"]
    v["window"] = holes(piece, cut)
    front, back = (np.minimum(panel(top, hem, x, y), v["window"])
                   for top, hem in ((cut.top, cut.hem), (cut.rear, cut.tail)))
    v["body"] = sides(piece, front, back)
    v["edge"] = sides(piece, join(front, *straps(piece, lines, FRONT)), join(back, *straps(piece, lines, BACK)))
    v["hem"] = sides(piece, *(near(smooth(whole(line)), *place(piece))[0] for line in (cut.hem, cut.tail)))


def coordinates(piece, block):
    x, y, z = piece.points.T
    piece.values.update(x=x * 175 / block.width, y=(y - block.shoulder) * 1000, back=fade(-0.055, 0.005, z))


def outlined(piece, cut):
    """Choose the cloth of the front, the straps on the shoulder and narrow or curved cloth on the back. The middle of
    a high back and single straps below the shoulder stay coarse."""
    body, back, edge, y = (piece.values[key][piece.faces] for key in ("body", "back", "edge", "y"))
    shoulder = (edge.max(axis=1) > -11) & (y.max(axis=1) > 44)
    shoulder |= (edge.max(axis=1) > -11) & cut.slim
    return shoulder | (body.max(axis=1) > -8) & ((back.min(axis=1) < 0.6) | (body.min(axis=1) < 26))


def moulded(piece, cut):
    """Choose the folded cups, or the shaped edges of a front without folds, for a second refinement."""
    v, cup = piece.values, cut.cup
    cups = np.hypot((abs(v["x"]) - cup.x) / cup.wide, (v["y"] - cup.y) / cup.high) < 0.92
    wanted = (v["back"] < 0.4) & (v["edge"] > -4) & (cups if cup.relief else v["edge"] < 5)
    return wanted[piece.faces].all(axis=1)


def carve(piece, block, cut):
    """Refine the mesh along the pattern and cut everything outside it back to the skin."""
    coordinates(piece, block)
    for wanted in (outlined, moulded)[:1 + cut.fine]:
        measure(piece, cut)
        refine(piece, wanted(piece, cut))
    for line in copies(cut.straps):
        crease(piece, line)
    measure(piece, cut)
    piece.cut(piece.values["edge"], SKIN)
    heal(piece)
    measure(piece, cut)


def heal(piece):
    """Close the skin around single points in which two cut edges meet, because an elastic cannot pass them."""
    while True:
        start, count = np.unique(boundary(piece.faces[piece.material >= CLOTH])[:, 0], return_counts=True)
        touching = np.isin(piece.faces, start[count > 1]).any(axis=1) & (piece.material == SKIN)
        if not touching.any():
            return
        piece.material[touching] = CLOTH
