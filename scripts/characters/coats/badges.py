"""Original sewn crew emblems. Each chest badge repeats the larger motif on the back."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH


class Badge:
    def __init__(self, panel, x, y, scale=1):
        self.panel, self.origin, self.scale = panel, [x, y], scale

    def place(self, points):
        return self.origin + np.array(points) * self.scale

    def stripe(self, points, width, role=BAND, lift=9):
        self.panel.tape(self.place(points), width * self.scale, role, lift)

    def fill(self, rows, role=BAND, lift=8):
        """Stitch across the two ends of each horizontal line in the pattern."""
        y, left, right = np.array(rows).T
        a = self.place(np.column_stack((left, y)))
        b = self.place(np.column_stack((right, y)))
        columns = max(3, 1 + int(np.ceil(abs(left - right).max() * self.scale / 24)))
        self.panel.patch(a, b, role, lift, columns)

    def dot(self, x, y, r, lift=12):
        self.panel.stud(*self.place((x, y)), self.scale * r, lift)


def wave(badge):
    """Curl the crest over a small sun and leave three falling beads of spray."""
    badge.fill([(-82, -19, 21), (-74, -45, 50), (-54, -62, 68), (-46, -70, 31),
                (-30, -76, 11), (-8, -85, 5), (11, -96, 14), (24, -109, 43), (39, -122, 99)])
    badge.stripe([(-92, 12), (-67, -11), (-45, -43), (-16, -58), (17, -63)], 8, CLOTH, 13)
    badge.dot(62, -6, 24)
    badge.dot(89, -43, 9)
    badge.dot(106, -27, 6)
    badge.dot(105, -3, 4)
    for level in (54, 80):
        x = np.linspace(-110, 110, 13)
        badge.stripe(np.column_stack((x, level + 9 * np.sin(x * 0.054))), 12, BAND)


def moth(badge):
    """Set a small dark eye into each scalloped forewing and taper the hindwings."""
    for side in (-1, 1):
        wing = [(-77, 105, 121), (-64, 75, 120), (-44, 41, 113), (-18, 12, 107), (4, 17, 83), (15, 26, 51)]
        tail = [(16, 22, 65), (30, 18, 86), (55, 33, 75), (76, 58, 68), (103, 71, 76)]
        for rows in (wing, tail):
            badge.fill([(y, a * side, b * side) for y, a, b in rows])
        badge.stripe([(32 * side, -6), (72 * side, -33), (97 * side, -55)], 11, CLOTH, 13)
        badge.dot(75 * side, -24, 13, 16)
        badge.stripe([(5 * side, -34), (18 * side, -60), (44 * side, -78)], 7, BUTTON)
    badge.fill([(-38, -7, 7), (-14, -12, 12), (15, -9, 9), (57, -3, 3)], BUTTON)
    badge.dot(0, -40, 10)


def record(badge):
    """Cut interrupted grooves around the spindle and guide a needle in from the right."""
    for radius, start, end, width in ((88, 14, 286, 19), (61, 58, 269, 8), (41, 125, 322, 6)):
        t = np.linspace(start, end, 23 if badge.scale == 1 else 15) * np.pi / 180
        badge.stripe(np.column_stack((radius * np.cos(t), radius * np.sin(t))), width)
    badge.dot(0, 0, 19)
    badge.stripe([(114, -90), (93, -20), (56, 13)], 12, BUTTON)
    badge.stripe([(66, 3), (40, 25)], 25)
    badge.dot(114, -90, 11)
    if badge.scale == 1:
        for x, height in zip([-94, -70, -47, -23, 0, 23, 47, 70, 94], [28, 54, 21, 33, 65, 20, 33, 43, 19]):
            badge.stripe([(x, 145 - height), (x, 145)], 12, STITCH)


def fox(badge):
    """Fold two pointed ears over angular cheek pieces and leave the eyes in negative space."""
    for side in (-1, 1):
        ear = [(-104, 83, 87), (-72, 54, 95), (-41, 23, 104), (-8, 41, 108)]
        cheek = [(-51, 3, 46), (-28, 5, 65), (-3, 16, 118), (18, 22, 88), (56, 10, 52), (92, 4, 10)]
        for rows in (ear, cheek):
            badge.fill([(y, a * side, b * side) for y, a, b in rows])
        badge.stripe([(side * 58, -45), (side * 81, -74)], 10, CLOTH, 15)
        badge.stripe([(side * 26, 23), (side * 72, -3)], 13, CLOTH, 15)
        badge.dot(47 * side, 8, 6, 19)
    badge.fill([(65, -19, 19), (84, -12, 12), (98, -3, 3)], BUTTON, 13)


MOTIFS = {"varsity": wave, "moth": moth, "record": record, "fox": fox}
