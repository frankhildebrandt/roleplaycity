"""Turn the shared edge of needle-shaped triangles, which would fold over on strongly shaped figures."""

import numpy as np


def faces_of(points, faces):
    """Return the area vectors of triangles and their heights above the longest edge, in millimetres."""
    corners = 1000 * points[faces]
    area = np.cross(corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0])
    longest = np.linalg.norm(np.roll(corners, -1, axis=1) - corners, axis=2).max(axis=1)
    return area, np.linalg.norm(area, axis=1) / np.maximum(longest, 1e-9)


def turn(piece, row, owners):
    """Replace the longest edge of one needle by the other diagonal if both new triangles are wider."""
    face = piece.faces[row]
    points = piece.values["outer"][face]
    i = np.linalg.norm(np.roll(points, -1, axis=0) - points, axis=1).argmax()
    a, b, c = face[[i, (i + 1) % 3, (i + 2) % 3]]
    other = owners.get((b, a))
    if other is None or piece.material[other] != piece.material[row]:
        return False
    j = list(piece.faces[other]).index(b)
    d = piece.faces[other][(j + 2) % 3]
    u, v, w = piece.uv[row][[i, (i + 1) % 3, (i + 2) % 3]]
    v2, u2, x = piece.uv[other][[j, (j + 1) % 3, (j + 2) % 3]]
    if (c, d) in owners or (d, c) in owners or not (np.allclose(u, u2) and np.allclose(v, v2)):
        return False
    pair, fresh = [row, other], np.array([[a, d, c], [d, b, c]])
    for surface in (piece.values["outer"], piece.points):
        area, height = faces_of(surface, piece.faces[pair])
        turned, wider = faces_of(surface, fresh)
        if (turned @ area.sum(axis=0) <= 0).any() or wider.min() < 1.5 * height.min():
            return False
    for corner in ((a, b), (b, c), (c, a), (b, a), (a, d), (d, b)):
        del owners[corner]
    piece.faces[pair], piece.uv[pair] = fresh, [[u, x, w], [x, v, w]]
    for n, (p, q, r) in zip(pair, fresh):
        owners.update({(p, q): n, (q, r): n, (r, p): n})
    return True


def smooth(piece, limit=1.2):
    """Repeat until no needle below the limit in millimetres can be widened."""
    owners = {(p, q): n for n, face in enumerate(piece.faces.tolist()) for p, q in zip(face, face[1:] + face[:1])}
    for _ in range(4):
        needles = np.flatnonzero(faces_of(piece.values["outer"], piece.faces)[1] < limit)
        if not sum(turn(piece, row, owners) for row in needles):
            return
