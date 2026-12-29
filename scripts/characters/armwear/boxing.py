"""Build a curved, laced boxing mitten around the closed hand in animation/hands.lua."""

import numpy as np

from armwear.faustwerk import palm
from armwear.mesh import WRIST, ring
from complexion import fade
from footwear.geometry import Geometry, strips
from gltf import normals
from layers_mesh import boundary
from underwear.finish import export
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

LINING = 6


def cuff(s):
    """Wrap the wrist, binding the tongue with alternating cross laces on the palm side."""
    a = ring(32)
    rows = np.array([1.62, 1.63, 1.65, 1.67, 1.71, 1.75, 1.79, 1.83, 1.87, 1.89, 1.91, WRIST])[:, None]
    height = np.array([7, 11, 12, 11, 11, 11, 11, 11, 11, 12, 11, 7])[:, None]
    role = np.full((len(rows)-1, len(a)), CLOTH)
    role[:, :2], role[:, -2:] = LINING, LINING
    role[[1, -2]] = BAND
    role[[2, -3]] = STITCH
    s.panel(rows, a, height, role)
    u = np.linspace(-1, 1, 8)
    for i in range(4):
        for sign in (-1, 1):
            h = 1.682 + 0.051*i + 0.022*sign*u + np.array([[-0.007], [0.007]])
            rise = 12.5 + (1.7 + sign) * (1-u**2)
            s.panel(h, np.pi+0.37*u, rise, BUTTON, closed=False, thickness=3)
    v = np.linspace(-1, 1, 6)[:, None]
    angle = 0.57 * u * (1 - 0.10*v**4)
    h = 1.777 + 0.076 * v * (1 - 0.14*u**4)
    badge = np.full((5, 7), LINING)
    badge[1:-1, (1, 3, 5)] = BUTTON
    s.panel(h, angle, 12.6 + 1.3*(1-u*u)*(1-v*v), badge, closed=False, thickness=3)


def cushion(g):
    """Round the knuckles over a tucked grip with a narrower piped heel at the wrist."""
    a = ring(32)

    def signed(x):
        return np.sign(x) * abs(x)**0.82

    x, y = signed(np.sin(a)), -signed(np.cos(a))
    rings = []
    for z, width, depth, offset in (
        (-36, 34, 28, -3), (-32, 39, 32, -3), (-24, 42, 34, -2), (-14, 42, 34, -1),
        (0, 40, 33, -1), (12, 41, 34, -1), (25, 45, 37, -2), (42, 50, 39, -3),
        (56, 55, 39, -4), (63, 57, 39, -4), (68, 58, 42, -7), (80, 60, 49, -11),
        (96, 61, 52, -13), (112, 60, 53, -14), (126, 57, 50, -15), (137, 50, 43, -15),
        (145, 39, 33, -15), (150, 25, 20, -15), (152, 11, 8, -15), (152.5, 5, 4, -15),
    ):
        rings.append(np.c_[x*width, offset+y*depth, z+0.083*x*width*fade(50, 110, z)])
    g.loft(CLOTH, rings)
    for i in (10, 22):
        g.tube(STITCH, [row[i] for row in rings[1:11]], 1.65)
    g.tube(LINING, rings[9][10:23], 2.4)
    g.tube(BUTTON, np.vstack((rings[3], rings[3][0])), 1.8)
    return rings


def crest(g, rings):
    """Sew three wraps onto a tapered patch following the curved back of the hand."""
    back = np.array(rings)[5:13, np.arange(4, -5, -1)]
    u = np.linspace(-1, 1, 9)

    def facing(x, z, lift, role):
        x, z = np.broadcast_arrays(x, z)
        depth = []
        for col, level in zip(x.ravel(), z.ravel(), strict=True):
            profile = [np.interp(col, row[:, 0], row[:, 1]) for row in back]
            depth.append(np.interp(level, back[:, 4, 2], profile) + lift)
        outer = np.c_[x.ravel(), depth, z.ravel()]
        faces = strips(*x.shape, False)[:, ::-1]
        a, b = boundary(faces).T
        n = len(outer)
        sides = np.vstack((np.c_[b, a, n+a], np.c_[b, n+a, n+b]))
        g.mesh(role, np.vstack((outer, outer-[0, 1.25, 0])), np.vstack((faces, n+faces[:, ::-1], sides)))

    v = np.linspace(-1, 1, 9)[:, None]
    facing(28*u*(1-0.20*v*v), 57+20*v*(1-0.22*u*u)+3*u, 0.9, LINING)
    for i, width in enumerate((16, 11, 6)):
        x = width*u + 3*i-2
        facing(x, 49+8*i+0.17*x+np.array([[-2.2], [2.2]]), 1.8, BUTTON)


def thumb(g):
    """Protect the thumb on the outside of the curled fingers, turned across the palm."""
    a = ring(16)
    rings = []
    for x, y, z, width, depth, bend in (
        (27, -10, 13, 12, 12, 0), (33, -13, 24, 19, 17, 0), (39, -19, 38, 22, 23, 0.03),
        (43, -26, 53, 23, 25, 0.16), (43, -34, 65, 23, 26, 0.37),
        (38, -41, 77, 22, 24, 0.62), (29, -49, 87, 21, 22, 0.87),
        (18, -54, 95, 19, 18, 1.08), (8, -55, 99, 14, 14, 1.2), (2, -55, 101, 7, 7, 1.28),
    ):
        u, v = width*np.cos(a), depth*np.sin(a)
        rings.append(np.c_[x+u*np.cos(bend), y+v, z+u*np.sin(bend)])
    g.loft(CLOTH, rings)
    g.tube(BAND, [row[5] for row in rings[1:]], 1.7)


def mitten(arm):
    """Let the padded shell rotate with the wrist and gradually anchor the heel to the forearm."""
    g = Geometry()
    rings = cushion(g)
    crest(g, rings)
    thumb(g)
    local = np.vstack([patch for _, patch, _ in g.patches])
    faces, roles, start = [], [], 0
    for role, patch, indices in g.patches:
        faces.append(indices + start)
        roles.append(np.full(len(indices), role))
        start += len(patch)
    faces = np.vstack(faces)
    roles = np.concatenate(roles)
    row, col = np.divmod(faces.max(axis=1), len(rings[0]))
    roles[(row >= 4) & (row <= 9) & (col > 10) & (col <= 22)] = BUTTON
    if arm.sign < 0:
        faces = faces[:, ::-1]
    wrist, frame = palm(arm)
    points = wrist + local @ frame
    x, y, z = local.T
    weights = np.zeros((len(points), len(arm.model.joints)))
    hand = fade(-31, 18, z)
    for bone, level in (("lowerarm", 1-hand), ("hand", hand)):
        weights[:, list(arm.model.joints).index(bone+"_"+arm.side.lower())] = level
    _, _, _, deltas = arm.sample(np.full(len(z), 1.92), np.arctan2(x, y))
    targets = {k: v * (1-hand[:, None]) for k, v in deltas.items() if v.any()}
    uv = np.c_[x/1000, z/1000]
    export(arm.model, "boxGlove"+arm.side, faces, roles, points, weights, targets,
           normals(points, faces), np.zeros(len(points)), fabric_uv=uv)
