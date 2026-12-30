"""Klint left and right arm patterns, measured along the hinged skin chart."""

import numpy as np

from armwear.mesh import WRIST, ease, ring
from underwear.panels import BAND, BUTTON, CLOTH, LACE, SKIN, STITCH

TURNED = 2


def panel(s, start, end, rows, *, angles=24, lift=0, twist=0, trim=BAND):
    """Sew a fitted panel, allowing shaped ends and a spun seam around the elbow."""
    a = ring(angles)
    h = np.linspace(*np.broadcast_arrays(start, end, a)[:2], rows)
    role = np.full((rows-1, angles), CLOTH)
    role[[0, -1]] = trim
    role[:, 0] = STITCH
    s.panel(h, a + twist*(h-start), ease(h)+lift, role, thickness=TURNED)


def tape(s, start, end, role=CLOTH, *, rise=0, rows=2, angle=None, thickness=None):
    """Seat a raised band in the cloth beneath. Directly on the arm it needs its own turned edge."""
    angle = ring() if angle is None else angle
    length = np.linspace(*np.broadcast_arrays(start, end, angle)[:2], rows)
    s.panel(length, angle, ease(length)+rise, role, lace=np.linspace(0, 1, rows)[:, None],
            thickness=thickness or rise+1)


def french(s):
    panel(s, 1.53, WRIST, 9)
    tape(s, 1.65, 1.92, rise=3, rows=6)
    for angle in (.25, .65):
        s.stud(1.78, angle, 6, 8)


def ledger(s):
    a = ring()
    panel(s, 1.27+.11*np.sin(a), 1.87-.05*np.sin(a), 13, trim=STITCH)
    for level in (1.51, 1.58):
        tape(s, level-.08*np.sin(a), level+.027-.08*np.sin(a), BAND, rise=2)
    s.stud(1.64, .5, 5)


def pearls(s):
    panel(s, .61-.15*np.cos(ring()), WRIST, 27, twist=1.8)
    for t in np.linspace(0, 1, 10):
        s.stud(1.18+.67*t, -1.2+3.1*t, 5.2-2*t)


def waterfall(s):
    a = ring(36)
    tape(s, 1.16, 1.44, rows=6, thickness=TURNED)
    for i in range(2):
        t = np.linspace(0, 1, 10)[:, None]
        h = 1.32-i*.11 + t*(.49-.11*i+.12*np.cos(3*a))
        fold = t**2 * (17+14*i+6*np.cos(9*a))
        s.panel(h, a, ease(h)+fold+3, LACE, lace=t, thickness=TURNED, fall=(8+3*i)*t**1.5)


def deco(s):
    a = ring(32)
    wave = .098*abs(np.sin(2*a))
    panel(s, .83+wave, 1.81+wave, 21, angles=32)
    for i in range(3):
        h = 1.35+i*.13+wave
        tape(s, h, h+.062, STITCH, rise=2+i, angle=a)
    s.stud(1.7, 0, 8, 8)


def cage(s):
    a = ring(32)
    h = np.linspace(1.12, WRIST, 16)[:, None]
    role = np.full((15, 32), CLOTH)
    role[2:-2] = SKIN
    role[2:-2, ::4] = BAND
    role[7] = STITCH
    s.panel(h, a+2.7*h, ease(h)+2, role, thickness=TURNED)


def fins(s):
    panel(s, 1.27, 1.89, 11)
    for i in range(4):
        h = 1.32+i*.134+np.linspace(0, .11, 5)[:, None]
        a = np.linspace(-.75, 1.65, 11)
        lift = np.linspace(2, 20, 5)[:, None]*np.cos((a-.45)*1.25)
        s.panel(h, a, ease(h)+lift, BAND, closed=False, thickness=TURNED, fall=np.linspace(0, 3, 5)[:, None])


def patch(s):
    panel(s, .91, WRIST, 21)
    for h, center, width in ((1.24, .26, .85), (1.55, 1.22, .61), (1.72, -.47, .54)):
        a = np.linspace(-width, width, 9)
        t = np.linspace(h-.11, h+.11, 6)[:, None] + .04*a
        role = np.full((5, 8), BAND)
        role[[0, -1]] = STITCH
        role[:, [0, -1]] = STITCH
        s.panel(t, a+center, ease(t)+3, role, closed=False)


def zips(s):
    panel(s, 1.13, WRIST, 17)
    for i in range(12):
        s.stud(1.21+.055*i, .4+(i%2-.5)*.24, 3.8, 3)
    tape(s, 1.78, 1.88, STITCH, rise=4)
    s.stud(1.82, .4, 7, 9)


def rib(s):
    a = ring(48)
    h = np.linspace(1.28, 1.92, 15)[:, None]
    s.panel(h, a, ease(h)+3+2.3*np.cos(16*a), thickness=TURNED)
    for start in (1.25, 1.84):
        tape(s, start, start+.095, BAND, rise=6, rows=3, thickness=TURNED+1)


def twist(s):
    a = ring()
    for side in (-1, 1):
        h = 1.58 + side*(.16*np.sin(a)+.008)
        tape(s, h-.093, h+.093, rise=3+side*2, rows=5, thickness=TURNED)
    for angle in (0, np.pi):
        s.stud(1.58, angle, 8, 9)


def turn(s):
    h = np.linspace(1.01, 1.78, 17)[:, None]
    s.panel(h, ring(), ease(h)+2+np.cos(h*52), thickness=TURNED)
    for i in range(3):
        t = np.linspace(0, np.pi, 6)[:, None]
        h = 1.71+.071*i+.07*t/np.pi
        s.panel(h, ring(), ease(h)+4+4*np.sin(t), BAND if i==1 else CLOTH, thickness=TURNED)


def goal(s):
    panel(s, .72, 1.39, 15)
    a = np.linspace(-1.22, 1.22, 13)
    for i in range(4):
        t = np.linspace(0, 1, 6)[:, None]
        h = .83+.121*i+.11*t+.05*a*a
        s.panel(h, a, ease(h)+2+10*np.cos(a)*np.sin(np.pi*t), BAND, closed=False)


def sprint(s):
    a = ring(32)
    h = np.linspace(.53+.06*np.sin(a), 1.88, 30)
    role = np.zeros((29, 32), int)
    role[:, 12:20] = BAND
    role[2:26:2, 13:20:2] = SKIN
    role[:, [10, 21]] = STITCH
    role[[0, -1]] = BAND
    s.panel(h, a+.78*np.cos(h*3.1), ease(h), role, thickness=TURNED)


def court(s):
    panel(s, 1.51, 1.92, 9, lift=3)
    for i in range(3):
        a = ring()
        h = 1.59+.097*i+.06*np.sin(2*a)
        tape(s, h, h+.052, BAND, rise=5)


def weld(s):
    a = ring()
    h = np.linspace(1.04-.12*np.cos(a), WRIST, 17)
    lift = 4+13*np.exp(-((h-1.11)/.18)**2)
    s.panel(h, a, ease(h)+lift, thickness=3)
    tape(s, 1.54, 1.68, BAND, rise=7, rows=4)
    s.stud(1.61, .4, 8, 12)


def press(s):
    panel(s, 1.08, 1.92, 17)
    for i in range(5):
        h = np.linspace(1.1+i*.15, 1.26+i*.15, 5)[:, None]
        tier = np.linspace(0, 1, 5)[:, None]
        s.panel(h, ring(), ease(h)+1+8*tier, BAND, thickness=3, fall=4*tier)
        s.stud(h[2, 0], .37, 5, 9)


def reflect(s):
    panel(s, .65, 1.74, 20, lift=1)
    for i in range(3):
        h = .76+i*.34+.09*np.cos(ring())
        tape(s, h, h+.088, BUTTON, rise=3, rows=3)
    tape(s, 1.68, 1.85, BAND, rise=2, rows=4)


def scallops(s):
    a = ring(40)
    hem = 1.8+.13*np.abs(np.cos(5*a))
    panel(s, 1.32, hem, 13, angles=40)
    tape(s, hem-.09, hem, LACE, rise=2, rows=4, angle=a)
    for angle in a[::4]:
        s.stud(1.77, angle, 3.6)


def mod(s):
    a = ring(28)
    h = np.linspace(.84, 1.88, 22)[:, None]
    i, j = np.indices((21, 28))
    role = np.where((i//3+j//4)%2, CLOTH, BAND)
    lift = np.sin(np.linspace(0, 3*np.pi, 22)[:, None])**2
    s.panel(h, a, ease(h)+7*lift, role, thickness=TURNED)


def crochet(s):
    a = ring(36)
    h = np.linspace(1.09, 1.83, 17)[:, None]
    i, j = np.indices((16, 36))
    eye = ((i+1)%5-2)**2 + ((j+1)%6-3)**2
    s.panel(h, a, ease(h)+1, np.where(eye<3, SKIN, LACE), lace=(h-1.09)/.74, thickness=TURNED)
    tape(s, 1.79, 1.88, rise=3)


def petals(s):
    a = ring(40)
    panel(s, 1.42, 1.66, 6, angles=40)
    t = np.linspace(0, 1, 9)[:, None]
    h = 1.62+t*(.21+.095*np.cos(5*a))
    s.panel(h, a, ease(h)+2+t**2*(16+5*np.cos(5*a)), LACE, lace=t, thickness=TURNED, fall=7*t**2)


def orbit(s):
    for i in range(5):
        h = .46+i*.298+.079*np.sin(ring()+i*1.25)
        tape(s, h, h+.126, BAND if i%2 else CLOTH, rise=i+2, rows=4, thickness=TURNED)
    t = np.linspace(.51, 1.78, 29)[:, None]
    s.panel(t, np.linspace(-.15, .15, 4)+t*4, ease(t)+9, STITCH, closed=False, thickness=3)


def prism(s):
    a = ring(24)
    h = np.linspace(1.1+.1*np.cos(3*a), WRIST, 17)
    i, j = np.indices(h.shape)
    height = np.where((i%4==2) & (j%4==2), 27, 3)
    s.panel(h, a, ease(h)+height, np.where(j[:-1]%4<2, BAND, CLOTH), thickness=TURNED)


CUTS = (french, ledger, pearls, waterfall, deco, cage, fins, patch, zips, rib, twist, turn,
        goal, sprint, court, weld, press, reflect, scallops, mod, crochet, petals, orbit, prism)
