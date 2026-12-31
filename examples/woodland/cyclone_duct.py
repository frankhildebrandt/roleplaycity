"""Developed UVs for the round parts of the collector and its return through the west pitch."""

from math import atan2, pi, tau

import greenware as gw
import numpy as np
from greenware.geom import rounded_path

from examples.woodland import cyclone_metal as metal


def skin(m, paint, rings, rows, normals=None):
    """Split only the UVs at the back. Compute tangents across the wrap before duplicating it."""
    points = np.asarray(rings)
    if normals is None:
        around = np.roll(points, -1, axis=1)-np.roll(points, 1, axis=1)
        normals = np.cross(around, np.gradient(points, axis=0))
        normals /= np.linalg.norm(normals, axis=2, keepdims=True)
    count, sides, _ = points.shape
    columns = np.linspace(metal.MARGIN, paint.width-1-metal.MARGIN, sides+1)
    uv = np.stack(np.meshgrid(columns, rows), axis=-1)/(np.array(paint.size)-1)
    a = (np.arange(count-1)[:, None]*(sides+1)+np.arange(sides)).ravel()
    b = a+sides+1
    faces = np.vstack((np.column_stack((a, a+1, b)), np.column_stack((b, a+1, b+1))))
    cut = np.arange(sides+1)%sides
    m.put(paint, gw.mesh(points[:, cut].reshape(-1, 3), faces, uv0=uv.reshape(-1, 2),
                         normals=normals[:, cut].reshape(-1, 3)))


def lid(m, paint, ring, row, scale, bottom=False):
    """Close a horizontal rim with a flat normal independent of the wall's normals."""
    xy = ring[:, :2]-ring[:, :2].mean(axis=0)
    uv = ((paint.width/2, row)+xy*scale)/(np.array(paint.size)-1)
    faces = [(0, i, i+1) for i in range(1, len(ring)-1)]
    m.put(paint, gw.mesh(ring, np.fliplr(faces) if bottom else faces, uv0=uv))


def boot(m, angle):
    """Seat the flashing on the 225 mm upper face, between two standing seams of the west roof."""
    slope = (6.61-5.07)/(7.96-2.18)
    eave = 11.2-7.96
    height = 5.07+(4.49-eave)*slope+.1125*np.hypot(1, slope)
    sections = [(.374, 0), (.366, .036), (.273, .075), (.234, .185)]
    rings = []
    for radius, rise in sections if m.near else sections[::3]:
        x = radius*np.sin(angle)
        rings.append(np.column_stack((4.49+x, radius*np.cos(angle), height+slope*x+rise)))
    rows = (495, 506, 514, 518) if m.near else (495, 518)
    skin(m, metal.duct(), rings[::-1], rows)


def clamp(m, centre, axis, radial, socket=False):
    """Turn both lips into the duct so the pressed band meets its wall all around."""
    section = [(-.15, .316), (.014, .316), (.068, .239)] if socket else [
        (-.062, .239), (-.038, .273), (.038, .273), (.062, .239)]
    if not m.fine and not socket:
        section = [(-.062, .239), (0, .273), (.062, .239)]
    rings = [centre+step*axis+radius*radial for step, radius in section]
    rows = (478, 491, 500) if socket else np.linspace(437, 453, len(rings))
    skin(m, metal.duct(), rings, rows)


def duct(m):
    """Keep the original centreline and give the elbows circular sections normal to the tangent."""
    sides = (14, 8, 6)[m.lod]
    angle = np.arange(sides)*tau/sides
    steps = 3-m.lod
    path = rounded_path([(1.44, 0, 8.96), (2.67, 0, 8.96), (4.49, 0, 5.95),
                         (4.49, 0, 4.16)], .64, steps=max(2, steps))
    if not m.near:
        path = path[[0, 1, 3, 4, 6, 7]]
    tilt = atan2(8.96-5.95, 4.49-2.67)
    pitch = np.r_[0, np.linspace(0, tilt, steps+1), np.linspace(tilt, pi/2, steps+1), pi/2]
    tangent = np.column_stack((np.cos(pitch), np.zeros_like(pitch), -np.sin(pitch)))
    across = np.cross(tangent, (0, 1, 0))
    radial = across[:, None]*np.sin(angle)[None, :, None]+np.cos(angle)[:, None]*(0, 1, 0)
    rings = path[:, None]+.246*radial
    length = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]
    skin(m, metal.duct(), rings, length/length[-1]*(metal.duct().height-1), radial)
    lid(m, metal.duct(), rings[-1], 590, 99)
    if m.near:
        clamp(m, (1.645, 0, 8.96), tangent[0], radial[0], True)
        i = steps+1
        clamp(m, (path[i]+path[i+1])/2, tangent[i], radial[i])
        if m.fine:
            clamp(m, path[1]-.08*tangent[0], tangent[0], radial[0])
    boot(m, angle)
