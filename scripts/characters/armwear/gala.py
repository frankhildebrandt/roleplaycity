"""Fit three lengths of satin, floral lace and velvet on the two adult arm blocks."""

from functools import partial
from types import SimpleNamespace

import numpy as np

from armwear.hands import open_fingers
from armwear.mesh import WRIST, ring
from complexion import fade
from dresses.shell import unit
from gltf import normals
from layers_mesh import relax
from underwear.finish import garment
from underwear.panels import BAND, CLOTH, Panels, STITCH


def hands(arm):
    """Remove the sports cuff and slim its shell while retaining all fifteen finger joints."""
    model = arm.model
    source = model.gloves
    keep = (source.points[:, 0] * arm.sign > 0) & (source.uv[:, 1] >= -0.0301)
    faces = source.faces[keep[source.faces].all(axis=1)]
    values = dict(points=source.points, weights=source.weights, fabric_uv=source.uv, **source.deltas)
    block = SimpleNamespace(library=model.library, deltas=source.deltas)
    piece = Panels(faces, source.uv[faces], values)
    outward = unit(relax(normals(piece.points, piece.faces), piece.faces, 3))
    piece.values["outer"] = piece.points - 0.00125 * outward
    piece.values["normal"] = normals(piece.values["outer"], piece.faces)
    piece.points[:] -= 0.0038 * outward
    garment(piece, block, "galaGlove" + arm.side)
    open_fingers(piece, model.joints)
    garment(piece, block, "galaOpen" + arm.side)


def grain(length, angle):
    """Mirror the two pattern pieces at their side seams and narrow the grain towards the hand."""
    wrist = fade(1.38, WRIST, length)
    width = 0.041 * np.arcsin(np.sin(angle))
    across = width + wrist * (0.025 * np.sin(angle) - width)
    return np.column_stack((across, (length - 2) * 0.25))


def fit(h):
    """Leave flexion room at the elbow and taper the overlap above the glove."""
    return 3.3 + 2.8 * fade(0.26, 0.05, abs(h - 1)) - 0.65 * fade(1.84, WRIST, h)


def panel(edge, count):
    """Turn a two-millimetre lip, then space the rows evenly through the bending zones."""
    h = np.vstack((edge, edge + 0.008, np.linspace(edge + 0.019, WRIST, count)))
    lift = fit(h)
    lift[1] += 0.9
    role = np.full((len(h) - 1, len(edge)), CLOTH)
    role[0] = STITCH
    return h, lift, role


def satin(s, top):
    """Gather shallow folds towards a short line of pearl buttons on the outer wrist."""
    a = ring(32)
    h, lift, role = panel(top - 0.026 * np.cos(a - 0.2), round((WRIST - top) * 38))
    seam = 0.32
    folds = 0.5 + 0.5 * np.cos(61 * h + 2.8 * np.cos(a - seam) + np.sin(2 * a + 8 * h))
    fullness = 3.9 * np.exp(-((h - 1.78) / 0.14)**2) + 2.6 * np.exp(-((h - 1.04) / 0.17)**2)
    gather = (1 - np.maximum(0, np.cos(a - seam))**9) * fade(top, top + 0.06, h)
    s.panel(h, a, lift + folds**1.5 * fullness * gather * fade(WRIST, 1.88, h), role)
    for level in (1.785, 1.836, 1.887):
        s.stud(level, seam, 3.3, 2.9, base=fit)


def lace(s, top):
    """Trace eight scallops with a narrow raised edge and a second line of fine embroidery."""
    a = ring(48)
    scallop = 0.5 + 0.5 * np.cos(8 * a)
    edge = top + 0.032 * (1 - 2 * scallop**0.55) - 0.017 * np.cos(a)
    h, lift, role = panel(edge, round((WRIST - top) * 24))
    lift += (1 + scallop) * fade(0.076, 0, h - edge)
    role[1] = BAND
    s.panel(h, a, lift, role)


def velvet(s, top):
    """Fold a low asymmetric cuff back on itself, with a single bead at the crossing."""
    a = ring(32)
    edge = top - 0.02 * np.cos(a + 0.6)
    h, lift, role = panel(edge, round((WRIST - top) * 24))
    crease = np.exp(-((h - 1.82) / 0.079)**2) * fade(top, top + 0.045, h)
    lift += crease * (1.4 + 1.3 * np.sin(46 * h + 2.6 * np.sin(a)))
    s.panel(h, a, lift, role)
    depth = 0.041 + 0.028 * np.sin(a - 0.39)
    h = np.linspace(edge + 0.005, edge + depth, 4)
    roll = np.array([[0.5], [2.4], [2.5], [1.8]])
    s.panel(h, a, fit(h) + roll, np.array([CLOTH, CLOTH, BAND])[:, None], thickness=1.6)
    s.stud(top + 0.012, 0.39, 3.5, 5.2, base=fit)


CUTS = tuple(partial(fabric, top=top) for fabric in (satin, lace, velvet) for top in (1.73, 1.105, 0.43))
