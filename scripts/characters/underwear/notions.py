"""Small closed fasteners and pinched ribbon loops anchored to the front panel."""

import numpy as np

from gltf import normals
from underwear.panels import BAND, BUTTON


BUTTONS = {
    "wire": (-109,), "longline": (-109, -143, -177, -211), "bandeau": (-112, -148),
    "boxer": (14, -21), "retro": (61, 24, -13), "adhesive": (-138,),
    "henley": (-74, -107, -140),
}
BOWS = {"bralette": -130, "balconette": -94, "lace": 48, "chevron": 18, "tanga": 31}


def sweep(rings, count):
    """Stitch a sequence of elliptical sections together and close both ends."""
    angle = np.arange(count) * (2 * np.pi / count)
    points = [np.column_stack((rx * np.cos(angle), ry * np.sin(angle), np.full(count, z)))
              for z, rx, ry in rings]
    first = np.arange(count)
    last = first + count * (len(rings) - 1)
    a = np.arange(last[0])
    b = a - a % count + (a + 1) % count
    faces = np.vstack((np.column_stack((a, b, a + count)), np.column_stack((b, b + count, a + count)),
                       np.column_stack((first[2:], first[1:-1], np.zeros(count - 2, int))),
                       np.column_stack((last[1:-1], last[2:], np.full(count - 2, last[0])))))
    return np.vstack(points), faces


def fastener(bow):
    """Shape a bevelled button or gather both halves of a satin ribbon under a raised stud."""
    if bow:
        petals = [(-24, 8, 2), (-20, 11, 4), (-11, 7, 3), (0, 3, 1),
                  (11, 7, 3), (20, 11, 4), (24, 8, 2)]
        points, faces = sweep(petals, 8)
        x, y, z = points[:, [2, 0, 1]].T
        yield np.column_stack((x, y + 0.19 * abs(x), z + 2 + 0.22 * abs(x))), faces, BAND
    height = 7 if bow else 3.5
    rim = [(-1, 5, 5), (1, 6.5, 6.5), (height, 5.5, 5.5), (height + 0.6, 3.8, 3.8)]
    points, faces = sweep(rim, 12)
    yield points, faces, BUTTON


def anchor(piece, height, across=0, *, back=False):
    """Intersect the front or back panel at the requested height, or beside its centre, and carry its exact rigging to
    the clasp."""
    faces = piece.faces[piece.material >= 0]
    x = piece.points[:, 0] * 1000 - across
    y = piece.values["y"] - height
    ax, bx, cx = x[faces].T
    ay, by, cy = y[faces].T
    areas = np.column_stack((bx * cy - cx * by, cx * ay - ax * cy, ax * by - bx * ay))
    total = areas.sum(axis=1)
    hits = (abs(total) > 1e-10) & (areas * np.sign(total[:, None]) >= -1e-8).all(axis=1)
    front = piece.values["outer"][faces, 2].mean(axis=1) * (-1 if back else 1)
    row = np.argmin(np.where(hits, front, np.inf))
    assert hits[row] and (back or front[row] < 0)
    return faces[row], areas[row] / total[row]


def attach(piece, style):
    """Bind each small rigid detail to one triangle so changing shape cannot flatten it."""
    bow = style in BOWS
    heights = (BOWS[style],) if bow else BUTTONS.get(style, ())
    for height in heights:
        face, mix = anchor(piece, height)
        v = piece.values
        centre = mix @ v["outer"][face]
        normal = mix @ v["normal"][face]
        normal /= np.linalg.norm(normal)
        across = np.cross([0, 1, 0], normal)
        across /= np.linalg.norm(across)
        frame = np.array([across, np.cross(normal, across), normal])
        for local, faces, role in fastener(bow):
            points = centre + local @ frame * 0.001
            piece.faces = np.vstack((piece.faces, faces + len(piece.points)))
            piece.uv = np.concatenate((piece.uv, np.zeros((len(faces), 3, 2))))
            piece.material = np.append(piece.material, np.full(len(faces), role))
            for key, data in v.items():
                values = np.broadcast_to(mix @ data[face], (len(points), *data.shape[1:]))
                if key in ("points", "outer"):
                    values = points
                elif key == "normal":
                    values = normals(points, faces)
                v[key] = np.concatenate((data, values))
