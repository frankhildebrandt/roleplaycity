"""Broad blackout pieces reserve uninked skin for the fine linework."""

from atelier import tribal
from atelier.seam import finish_band
from blackout import INK


def scales(p):
    """Stagger seven scales around the sleeve and dip the lower edge at the centre."""
    p.solid("M8 22 L248 22 248 177 224 177 128 235 32 177 8 177", INK)
    p.line("M8 33 L248 33 M8 166 L32 166 128 222 224 166 248 166", 4, 0)
    for row in range(4):
        for x in range(32-16*(row%2), 241, 32):
            q = p.at(x, 58+28*row)
            q.line("M-16 0 Q0 3 0 18 Q0 3 16 0", 4, 0)
            q.solid("M-8 -7 L0 -1 8 -7 0 -15", 0)
    p.solid("M50 168 L128 187 206 168 128 212", 0)
    p.solid("M87 180 L128 192 169 180 128 205", INK)
    finish_band(p)


def pines(p):
    p.solid("M8 69 L248 69 248 190 8 190", INK)
    p.dot(93, 107, 28, 0)
    p.dot(105, 101, 22, INK)
    for x, y, radius in ((154, 97, 8), (129, 117, 5), (37, 103, 9), (195, 91, 4), (220, 108, 6)):
        p.spark(x, y, radius, 0)
    for x, y, size in ((30, 144, .48), (51, 109, .98), (78, 142, .54), (101, 135, .68),
                       (130, 148, .45), (155, 115, .91), (187, 137, .58), (215, 118, .92)):
        q = p.at(x, y, scale=size)
        q.solid("M0 0 L-12 25 -6 22 -18 44 -10 40 -22 58 -3 55 -3 71 3 71 3 55 "
                "22 58 10 40 18 44 6 22 12 25", 0)
    p.solid("M8 176 L30 176 Q63 168 122 178 Q177 166 226 176 L248 176 248 184 226 184 "
            "Q177 174 119 186 Q53 176 30 184 L8 184", 0)
    p.line("M8 57 L248 57 M8 201 L248 201", 4, INK)
    finish_band(p)


def rift(p):
    p.solid("M16 14 L240 14 240 242 16 242", INK)
    p.solid("M177 12 L107 92 137 93 47 176 98 157 38 245 78 245 160 136 120 148 183 75 140 70 203 12 "
            "M39 153 L102 80 153 13 92 69 M97 244 L196 143 158 194 155 243", 0)
    p.line("M240 36 L209 102 137 175 M55 107 L86 52 M13 209 L44 186", 4, 0)
    for x, y, r in ((49, 49, 21), (33, 82, 8), (209, 195, 21), (168, 218, 9), (217, 153, 7)):
        p.spark(x, y, r, 0)


def canopy(p):
    """Cut broad veins through a single oversized split leaf."""
    p.solid("M39 230 Q41 149 18 102 Q3 31 98 28 Q123 30 151 68 Q129 16 204 15 "
            "Q251 54 239 138 C232 207 135 255 39 230", INK)
    p.solid("M37 233 Q119 154 164 43 Q122 180 52 235 M74 193 Q80 146 12 107 "
            "Q72 125 82 182 M112 143 Q106 77 56 48 Q97 54 117 124 "
            "M151 86 Q217 77 231 30 Q218 85 155 96 M118 144 Q213 127 246 95 "
            "Q210 143 121 152 M82 188 Q157 170 236 159 Q177 186 78 199", 0)
    for x, y, angle, r in ((61, 190, -20, .8), (89, 143, -34, 1.1), (122, 94, -15, .81),
                           (167, 107, 62, .81), (123, 165, 75, 1), (94, 210, 72, .89)):
        p.at(x, y, angle, r).solid("M0 0 C-20 -19 0 -49 5 -33 Q10 -9 0 0", 0)


SHEET = tribal.SHEET + [
    ("Schuppenpanzer", scales), ("Nachtwald", pines), ("Sternkluft", rift), ("Blattschnitt", canopy),
]
