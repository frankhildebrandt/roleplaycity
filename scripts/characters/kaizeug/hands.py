"""Articulated palms, with the same tailoring on short and full fingers."""

import numpy as np

from armwear.faustwerk import palm
from armwear.hands import fitted, open_fingers
from armwear.wash import GRIP, MINT, fingertips
from dresses.shell import unit
from gltf import normals
from kaizeug.back import Back
from underwear.finish import garment
from underwear.panels import BAND, BUTTON, CLOTH, SKIN, STITCH


def opening(piece, distance):
    """Turn a dark leather binding around a through-cut on the back of the hand."""
    v = piece.values
    v["edge"] = np.maximum(distance, 1 - v["palm"][:, 1])
    piece.cut(v["edge"], SKIN)
    piece.binding(v["edge"], 2.2, BAND)


def driver(piece, back):
    """Split only the knuckle row to round the four holes and retain the narrow leather bridges."""
    for level in (83, 92):
        _, y, z = piece.values["palm"].T
        piece.cut(np.where((y > 1) & (abs(z - level) < 19), z - level, 0), CLOTH)
    x, _, z = piece.values["palm"].T
    opening(piece, np.hypot(x, (z-35)*1.13) - 25)
    for x0, z0 in ((-30, 86), (-11, 86), (10, 89), (28, 88)):
        x, _, z = piece.values["palm"].T
        opening(piece, np.hypot(x-x0, (z-z0)*0.9) - 7.9)


def valet(piece, back):
    """Taper three hand-sewn points from the wrist towards the knuckles."""
    u = np.linspace(-1, 1, 5)
    v = np.linspace(0, 1, 13)[:, None]
    for i in (-1, 0, 1):
        x = i*(8+10*v) + u*(0.6+1.3*np.sin(np.pi*v))
        z = 8 + (88-11*abs(i))*v
        back.panel(x, z, 0.4+1.5*(1-u*u)*np.sin(np.pi*v)**0.4, STITCH)


def punk(piece, back):
    """Frame a single diamond opening between two studded leather bars."""
    x, _, z = piece.values["palm"].T
    opening(piece, abs(x) + 0.62*abs(z-43) - 18)
    u, v = np.linspace(-1, 1, 5), np.linspace(-1, 1, 5)[:, None]
    for x in (-23, -8, 8, 23):
        back.panel(x+5*u*(1-0.18*v**2), 88+6*v*(1-0.18*u**2), 1+4*(1-abs(u))*(1-abs(v)), BUTTON)


def guard(piece, back):
    """Continue the wrist splint over the heel of the hand, with an inset reinforcement."""
    u, v = np.linspace(-1, 1, 9), np.linspace(-1, 1, 12)[:, None]
    back.panel(24*u*(1-0.15*v**4), 25+49*v*(1-0.08*u**4), 3+4*(1-u*u), GRIP)
    back.panel(7*u, 24+40*v*(1-0.1*u**2), 7.6+1.8*(1-u*u), BAND)


def workshop(piece, back):
    """Separate the flexible rubber blocks at the four knuckles and protect the tendons."""
    x, y, z = piece.values["palm"].T
    piece.cut(np.maximum(y+6, 8-z), GRIP)
    u, v = np.linspace(-1, 1, 7), np.linspace(-1, 1, 5)[:, None]
    for i in range(4):
        x = -24 + 16*i
        for j in range(3):
            z = 67 + j*13 - 0.007*x*x
            back.panel(x+6.6*u*(1-0.13*v*v), z+5*v, 2+3.4*(1-v**4)*(1-u**4), GRIP)
    for i in range(3):
        back.panel(19*u, 16+11*i+3*v+6*u*u, 1.5+2*(1-v*v), BAND)


def diver(piece, back):
    """Wrap the tip coating around each finger and add two raised signal chevrons."""
    piece.cut(piece.values["dip"], GRIP)
    u, v = np.linspace(-1, 1, 9), np.array([[-1], [0], [1]])
    for i in range(2):
        back.panel(22*u, 35+16*i+4*v-13*abs(u), 1.5-0.6*v*v, MINT)


CUTS = (driver, valet, punk, guard, workshop, diver)


def bake(arm):
    """Cut open fingers first. The wrist and knuckle openings are independent of that choice."""
    wrist, frame = palm(arm)
    for design in CUTS:
        for ending in ("Glove", "Open"):
            piece, block = fitted(arm)
            v = piece.values
            v["palm"] = (piece.points - wrist) @ np.linalg.inv(frame)
            thickness = -0.0011 if design == valet else 0.00025
            if design == diver:
                v["dip"] = fingertips(piece, arm)
                thickness = (0.0005 + 0.0006*np.clip(-v["dip"]/5, 0, 1))[:, None]
            outward = unit(normals(piece.points, piece.faces))
            v["outer"] = piece.points + thickness*outward
            v["normal"] = normals(v["outer"], piece.faces)
            piece.points[:] -= 0.0036*outward
            if ending == "Open":
                open_fingers(piece, arm.model.joints)
            back = Back()
            design(piece, back)
            back.sew(piece, arm)
            garment(piece, block, design.__name__ + ending + arm.side)
