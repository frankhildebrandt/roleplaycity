"""Nearfield cabinets with a rolled surround, paper cone and flared rear port."""

from itertools import pairwise
from math import tau

import greenware as gw
import numpy as np

from examples.restaurant.model import Model, take_face

from .casing import BACK, CASE, CONE, PLATE
from .finishes import BLACK, MINT, RUBBER, SILVER, SLATE, STEEL, front, mount

THROAT = "#090D12"
WIDTH, DEPTH, HEIGHT = .247, .207, .38
FACE, CENTRE = DEPTH/2, .024+HEIGHT/2


def baffle(m, shell, side, ring):
    """Fan each quarter of the hole to its own corner, leaving the cabinet bevel intact."""
    face = shell.positions[take_face(shell, 1, side)].reshape(-1, 3)
    w, _, h = np.ptp(face, axis=0)
    corners = [(-side*x*w/2, side*FACE, CENTRE+z*h/2) for x, z in ((1, 1), (-1, 1), (-1, -1), (1, -1))]
    points = np.vstack((corners, ring))
    uv = .5 + (points[:, (0, 2)]-(0, CENTRE))*(-side/WIDTH, -1/HEIGHT)
    n = len(ring)
    faces = [((j-1)%4, j, 4+j*n//4) for j in range(4)]
    faces += [(i*4//n, 4+(i+1)%n, 4+i) for i in range(n)]
    m.put(BACK if side > 0 else CASE, gw.mesh(points, faces, uv0=uv))


def turned(m, z, count, profile, *, rear=False, x=0, shell=None):
    """Join open rings. Each row gives radius, axial distance and finish from the previous ring."""
    side = 1 if rear else -1
    angle = np.arange(count)*tau/count
    radial = np.column_stack((-side*np.cos(angle), np.zeros(count), np.sin(angle)))
    axial = np.array((0, side, 0))
    centre = (x, 0, z)
    r, d, _ = profile[0]
    ring = centre + radial*r + axial*d
    if shell is not None:
        baffle(m, shell, side, ring)
    pairs = [(i, (i+1)%count) for i in range(count)]
    for (r, d, _), (s, e, paint) in pairwise(profile):
        if s == 0:
            points = np.vstack((ring, centre + axial*e))
            faces = [(i, j, count) for i, j in pairs]
            normals = None
        else:
            inner = centre + radial*s + axial*e
            points = np.vstack((ring, inner))
            normal = (radial*(e-d) + axial*(r-s)) / np.hypot(e-d, r-s)
            normals = np.tile(normal, (2, 1))
            faces = [t for i, j in pairs for t in ((i, j, j+count), (i, j+count, i+count))]
            ring = inner
        uv = .5 + (points[:, (0, 2)]-(x, z))*(5, -5) if paint == CONE else None
        m.put(paint, gw.mesh(points, faces, normals=normals, uv0=uv))


def drivers(m, shell):
    """Keep the cone below the front face and the dome clear of the cabinet at every distance."""
    woofer = [(.1, FACE, None)]
    if m.fine:
        woofer += [(.091, .112, SLATE), (.086, .119, RUBBER),
                   (.081, .12, RUBBER), (.077, .112, RUBBER)]
    elif m.near:
        woofer += [(.078, .117, RUBBER)]
    if m.near:
        woofer += [(.032, .084, CONE), (.022, .099, BLACK), (0, .105, BLACK)]
    else:
        woofer += [(0, .08, CONE)]
    turned(m, .161, (28, 12, 8)[m.lod], woofer, shell=shell)
    if m.near:
        turned(m, .312, 16 if m.fine else 8, [
            (.047, FACE, None), (.043, .113, RUBBER), (.021, .105, BLACK), (0, .119, SILVER)])
        m.box(MINT, (0, -.105, .052), (.033, .005, .006))


def rear_panel(m, shell):
    """The port and terminals collapse into the print on the two distant levels."""
    if not m.fine:
        front(m, shell, BACK, rear=True)
        return
    turned(m, .286, 24, [
        (.046, FACE, None), (.044, .108, BLACK), (.037, .109, SLATE),
        (.033, .103, BLACK), (.03, .065, RUBBER), (0, .065, THROAT)], rear=True, shell=shell)
    plate = m.box(STEEL, (0, .106, .125), (.122, .007, .111), .002)
    front(m, plate, PLATE, rear=True)
    for x in (-.03, .03):
        turned(m, .14, 8, [
            (.013, .1095, None), (.0115, .116, STEEL), (.006, .116, SILVER),
            (.004, .11, BLACK), (0, .11, THROAT)], rear=True, x=x)


def cabinet(box):
    """Keep the eased edges inside the old 18 mm chamfer, clear of the view onto the record."""
    case = gw.box(WIDTH, DEPTH, HEIGHT, at=(0, 0, CENTRE))
    if not box.fine:
        return box.put(CASE, case)
    shell = box.put(CASE, gw.bevel(case, .022, segments=2))
    curved = np.max(abs(shell.normals), axis=1) < 1
    shell.positions[curved] -= .0047*shell.normals[curved]
    return shell


def speaker(m, x, y):
    """Toe both monitors in on the original isolation pads."""
    box = Model(m.lod)
    pad = box.box(RUBBER, (0, 0, .012), (.223, .18, .024), .0105)
    take_face(pad, 2, -1)
    take_face(pad, 2, 1)
    shell = cabinet(box)
    drivers(box, shell)
    rear_panel(box, shell)
    mount(m, box, (x, y, .946), yaw=-12 if x > 0 else 12)
