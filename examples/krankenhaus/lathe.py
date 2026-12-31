"""Revolved profiles for the glazed vase and the brass desk bell."""

from math import cos, sin, tau


def patch(m, key, vertices, faces, pixels, smooth=True):
    """Map points on a 128 px sheet, measured from its top left."""
    for index, face in enumerate(faces, len(m.faces)):
        m.prints[index] = [(pixels[i][0] / 128, 1 - pixels[i][1] / 128) for i in face]
        if smooth:
            m.smooth_faces.add(index)
    m.part(key, vertices, faces)


def revolve(m, key, profile, sides):
    """Follow (height in mm, radius in mm, sheet row) around one uninterrupted turn."""
    angles = [i * tau / sides for i in range(sides)]
    points = [(r * cos(a) / 1000, r * sin(a) / 1000, h / 1000) for h, r, _ in profile for a in angles]
    start = len(m.faces)
    m.extrusion(key, points, sides, True)
    rows = [1 - row / 128 for _, _, row in profile]
    m.prints[start] = [(.5, rows[0])] * sides
    m.prints[start + 1] = [(.5, rows[-1])] * sides
    for j, (v, w) in enumerate(zip(rows, rows[1:])):
        for i in range(sides):
            left, right = i / sides, (i + 1) / sides
            m.prints[start + 2 + j * sides + i] = [(left, v), (right, v), (right, w), (left, w)]
