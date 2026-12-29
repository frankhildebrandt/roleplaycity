"""Kielfalte. Neoprene booties, hiking straps, open webbing and a draining kayak shoe."""

from math import cos, pi

import numpy as np

from footwear import ACCENT, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.breeze_parts.bands import instep, padded
from footwear.breeze_parts.trail import guard
from footwear.shoe import ease
from footwear.summer_parts.straps import band, sling
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import sole
from footwear.track_parts.trim import pull
from footwear.track_parts.upper import follow

from .trim import belt, heel_loop, rivet, zipper
from .upper import Upper


class SplitToe(Upper):
    """Continue both sides of the forefoot around a shared cleft beside the big toe."""

    def closed(self, stations, end):
        if end < 0:
            return super().closed(stations, end)
        s = self.s
        rows = [[self.arch(z, a) for a in range(-90, 91, 15)] for z in stations if z <= 214]
        s.grid(MAIN, rows)
        divide = rows[-1][5][0]
        for side, start in ((-1, rows[-1][:6]), (1, rows[-1][5:])):
            cap = [start]
            angles = np.linspace(0, pi, len(start))
            for z in (222, 230, 238, 246, 254, 261, 266, 269):
                split = divide + (3 + side * 1.4) * ease((z - 240) / 29)
                edge = 0.94 * s.edge(z, side)
                x = (edge + split) / 2 - abs(edge - split) * np.cos(angles) / 2
                depth = (32 if side == -1 else 35) - 25 * ease((z - 224) / 49)
                y = s.bed(z) - 0.6 + depth * np.sin(angles)**0.78
                t = ease((z - 214) / 23)
                row = np.column_stack((x, y, np.full_like(x, z)))
                row[:, :2] += (1 - t) * (np.asarray(start)[:, :2] - row[:, :2])
                cap.append(row)
            s.grid(SHADE, cap)
            self.end(SHADE, cap[-1], 1)
            if side == 1:
                s.tube(ACCENT, np.array([row[1] for row in cap]) + [0, 1.1, 0], 2, 5)


def split_toe(s):
    """Seal the split neoprene upper to a thin sole and strap the arch to the board."""
    s.sole(height=6, width=0.998, toe=1, rim=SOLE)
    u = SplitToe(s, 97, 122, 34)
    shaft = Sleeve(s, [(116, 3), (138, 4), (158, 5), (183, 5), (206, 6), (225, 5)],
                   lambda a: 4 * cos(a))
    strap = belt(u, 151, 34, ACCENT, -14)
    band(s, SOLE, lambda a, d, h: strap(a, d, 3 + h), range(12, 72, 8), 27, 4)
    shaft.band(SHADE, (196, 0), (200, 3), (220, 4), (225, 0))
    shaft.band(ACCENT, (204, 2), (206, 4.5), (211, 4.5), (213, 2))
    for side in (-1, 1):
        trace = [(97, 160), (116, 140), (138, 88), (158, 68), (183, 46), (206, 41)]
        s.tube(ACCENT, [shaft.at(y, a * side, 1.8) for y, a in follow(trace)], 2.2, 5)
    heel_loop(shaft, SHADE)


def dinghy(s):
    """Rib the hiking pad across the instep and close the boot along the inside leg."""
    sole(s, 13, 3, 1.044, 5, [(0, 7), (10, 0), (77, 0), (114, 5), (151, 0)],
         rubber=LIGHT, rim=SHADE)
    u = Upper(s, 105, 121, 41)
    shaft = Sleeve(s, [(123, 5), (143, 6), (170, 6), (196, 8), (225, 9), (255, 10), (275, 9)],
                   lambda a: 10 * cos(a))
    u.cap(SOLE, 236, 43, thread=None)
    pad = belt(u, 161, 68, SHADE, 3, 5)
    for z in range(-24, 28, 12):
        s.tube(SOLE, [pad(a, z, 5) for a in range(-56, 57, 14)], 2.8, 5)
    heel = [(105, 56, 147), (123, 78, 162), (143, 96, 168),
            (170, 128, 183), (196, 153, 182), (225, 168, 180)]
    shaft.panel(ACCENT, list(follow(heel)), columns=7, lift=2.6)
    zipper(s, lambda y, d, h: shaft.at(y, -84 + d, h), shaft.levels[:-1], SHADE)
    shaft.band(ACCENT, (231, 0), (235, 5), (258, 5), (262, 1))
    shaft.panel(SHADE, [(235, 38, 89), (246, 28, 99), (258, 35, 91)], lift=7)
    shaft.band(SOLE, (264, 0), (267, 2), (275, 2))


def paddle(s):
    """Cross two wide diagonal straps beneath a side release and a closed rubber toe."""
    sole(s, 23, 8, 1.10, 8, [(0, 4), (8, 0), (73, 0), (100, 8), (121, 7), (151, 0),
                             (198, 0), (204, 5), (212, 0)], rim=SHADE, belt=ACCENT)
    guard(s, 223, SOLE)
    rear = sling(s, 64, 124, 36, MAIN)
    padded(s, SHADE, lambda t, d, h: rear(t, d, 3.2 + h), np.linspace(-1, 1, 13), 27, 6)
    for side in (-1, 1):
        def web(t, d, h):
            lift = 6 * ease((0.58 - abs(t)) / 0.32) if side > 0 else 0
            return instep(s, t, 172 + side * 51 * t + d, 0.8 + h + lift)

        padded(s, MAIN, web, np.linspace(-1, 1, 25), 27, 5.5)
        band(s, ACCENT, lambda t, d, h: web(t, d, 5 + h), np.linspace(-1, 1, 25), 8, 2)
    band(s, SOLE, lambda t, d, h: web(t, d, 6 + h), np.linspace(0.35, 0.58, 6), 32, 6)
    for t in (0.41, 0.51):
        s.tube(ACCENT, [web(t, d, 12) for d in (-8, 0, 8)], 1.8, 5)


def kayak(s):
    """Sink oval scuppers into a wraparound rand below an angled strap and keeper."""
    sole(s, 12, 0, 1.03, 1, [(0, 3), (6, 0), (85, 0), (130, 3), (152, 0)], rubber=SOLE, rim=LIGHT)
    u = Upper(s, 84, 121, 31, scoop=18, back=13)
    u.roll(ACCENT, 3.5)
    pull(s, 94, SHADE, width=19, back=7)
    u.panel(SHADE, [(4, 33, 89), (15, 23, 89), (32, 43, 89), (76, 64, 89),
                    (118, 71, 89), (150, 64, 89), (194, 59, 89), (225, 46, 89)])
    u.cap(SHADE, 238, 43, thread=None)
    for side in (-1, 1):
        for z in (29, 54, 80, 196, 216):
            ring = [u.at(z + 7 * np.cos(a), 78 + 5.5 * np.sin(a), side, 3) for a in np.arange(8)*pi/4]
            s.loft(SOLE, [np.asarray(ring) - [side * 3, 0, 0], ring])
    strap = belt(u, 149, 33, ACCENT, 19, 4)
    band(s, SOLE, lambda d, a, h: strap(43 + a, d, 3 + h), (-20, 0, 20), 11, 4)
    rivet(s, lambda h: strap(43, 0, h), 3.7, METAL, 9)
    s.tube(THREAD, [strap(a, -10, 4) for a in range(-88, 89, 11)], 1.3, 4)
    for side in (-1, 1):
        run = [(9, 22), (15, 23), (32, 43), (76, 64), (109, 70), (149 + 14 * side, 67)]
        thread = [u.at(z, a, side, 2.5) for z, a in follow(run)]
        thread[-1] = u.at(*run[-1], side, 0)
        s.tube(THREAD, thread, 1.4, 5)
