"""Neoprene forearm and a separate analogue depth gauge with a marked bezel."""

import numpy as np

from armwear.mesh import WRIST, ring
from armwear.wash import GRIP, MINT
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def dial(s):
    """Project the flat dial and needle onto a tangent of the sleeve, above the watch position."""
    def place(x, y, height, role, **options):
        radius = 35 + np.asarray(height)
        distance = np.hypot(radius, x) - 35
        return s.panel(1.515 + y/250, 0.1+np.arctan2(x, radius), distance, role, **options)

    phi = ring(32)
    radius = np.array([[28], [28], [26], [22], [21], [20], [15], [6], [3]])
    height = np.array([[9], [17], [20], [20], [19], [17], [17], [17], [19]])
    roles = np.array([GRIP, BUTTON, GRIP, MINT, GRIP, GRIP, GRIP, BUTTON])[:, None]
    rim = place(radius*np.cos(phi), radius*np.sin(phi), height, roles, thickness=3)[-1]
    if s.arm.sign < 0:
        rim = rim[::-1]
    cap = np.c_[rim[2:], rim[1:-1], np.full(len(rim)-2, rim[0])]
    s.faces.append(cap)
    s.roles.append(np.full(len(cap), BUTTON))

    def marker(angle, start, end, width, lift, color):
        r = np.linspace(start, end, 3)[:, None]
        u = np.array([-width, width])
        c, t = np.cos(angle), np.sin(angle)
        place(r*c+u*t, r*t-u*c, lift, color, closed=False, thickness=2.2)

    for i, angle in enumerate(np.linspace(-0.3, np.pi+0.3, 13)):
        marker(angle, 13 if i % 3 == 0 else 15, 18, 1, 18.5, MINT if i < 10 else BUTTON)
    marker(0.94, -6, 14, 1.5, 20.4, MINT)


def diver(s):
    """Bind the beaded opening, taper the rubber bellows and mount a gauge on a wide band."""
    a = ring()
    edge = 1.334-0.014*np.cos(a)
    h = np.vstack((edge, edge+0.013, edge+0.035, np.linspace(1.4+0*a, 1.73, 8),
                   np.linspace(1.75+0*a, WRIST, 14)))
    lift = 5.3+2.6*np.cos(2.6*(h-1.32))**2
    lift[1] += 2.2
    lift[-12:-2:3] += 2.7
    roles = np.full((len(h)-1, 1), CLOTH)
    roles[0:2], roles[2], roles[-4:], roles[-5] = GRIP, MINT, GRIP, STITCH
    s.panel(h, a, lift, roles)
    s.band(1.46, 1.57, GRIP, rows=4, rise=6)
    s.band(1.472, 1.49, BAND, rise=6.9)
    dial(s)
