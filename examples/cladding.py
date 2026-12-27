"""Greenware building parts. A finish replaces the face it covers, including on pitched roofs."""

import greenware as gw


FACES = {
    "-y": (0, 1, 5, 4), "+x": (1, 2, 6, 5), "+y": (2, 3, 7, 6),
    "-x": (3, 0, 4, 7), "+z": (4, 5, 6, 7), "-z": (3, 2, 1, 0),
}


def open_box(size, *openings, at=None, turn=None, window=None):
    """Omit entire local faces, or cut a centred rectangular window into the front (-Y)."""
    w, d, h = (length / 2 for length in size)
    points = [(x, y, z) for z in (-h, h) for x, y in ((-w, -d), (w, -d), (w, d), (-w, d))]
    faces = FACES.copy()
    for side in openings:
        del faces[side]
    if window:
        x, z = (length / 2 for length in window)
        if not (0 < x < w and 0 < z < h):
            raise ValueError("Window must fit inside the front face")
        points.extend(((-x, -d, -z), (x, -d, -z), (x, -d, z), (-x, -d, z)))
        outer = faces.pop("-y")
        for i in range(4):
            j = (i + 1) % 4
            faces[i] = (outer[i], outer[j], 8 + j, 8 + i)
    triangles = []
    for a, b, c, e in faces.values():
        triangles.extend(((a, b, c), (a, c, e)))
    return gw.mesh(points, triangles, crease_deg=45, at=at, turn=turn)
