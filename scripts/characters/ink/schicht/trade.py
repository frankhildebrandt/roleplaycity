"""An uneven deal, a burner, paper money and an anonymous delivery."""

from abgrund.ink import ASH, BONE, CHAR, K, SILVER, cut, hatch, rivet
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def measure(p):
    """Tilt a pocket balance between a brass weight and a curled leaf."""
    p.ring(127, 48, 23, 8, K)
    p.ring(127, 48, 17, 3, HONEY)
    p.solid("M119 62 L135 62 136 101 129 118 140 175 164 203 93 203 114 177 125 116 118 107", K)
    p.line("M127 131 L121 180 M118 184 L108 198", 3, HONEY)
    cut(p, "M92 205 L165 205 180 215 174 223 76 223 76 213", HONEY, 5)
    p.solid("M82 220 L122 210 164 210 159 213 118 216", RUST)
    p.line("M49 103 Q72 82 109 88 L145 78 Q168 56 203 62", 9, K)
    p.line("M59 96 Q79 84 108 90 M152 76 Q169 62 193 62", 2, CREAM)
    rivet(p, 127, 84, 16)
    for x, y in ((50, 103), (203, 62)):
        q = p.at(x, y)
        q.line("M-36 66 L0 0 34 66 M0 6 L-2 63", 3, K)
        cut(q, "M-37 63 L36 63 Q6 119 -37 63", HONEY, 5)
        q.solid("M-26 67 L29 67 21 75 -4 73 12 82 -8 80", RUST)
        q.dot(0, 0, 7, K)
        q.dot(0, 0, 3, CREAM)
    p.ring(49, 135, 8, 6, K)
    cut(p, "M30 163 L37 141 61 141 68 163", K)
    p.line("M41 146 L38 156 M47 146 L51 146", 3, CREAM)
    cut(p, "M185 123 Q176 98 227 91 Q223 122 185 123", SEA, 4)
    p.line("M178 125 Q193 112 214 103", 3, K)
    p.line("M193 108 L207 101", 2, FOAM)
    for q in p.sides():
        q.spark(73, 40, 13, K)
        stipple(q, "M95 114 Q73 149 98 181", 6, 1.8)


def phone(p):
    """Put a watchful eye behind the cracked glass of a ringing prepaid handset."""
    q = p.at(127, 129, 13)
    cut(q, "M-52 -78 Q-66 -111 -40 -109 L-25 -108 -20 -86", CHAR, 5)
    cut(q, "M-58 -72 Q-61 -98 5 -96 Q56 -96 54 -63 Q46 2 54 51 Q64 106 21 109 "
        "L-33 106 Q-61 99 -55 67 Q-46 -7 -58 -72", NAVY, 7)
    q.solid("M-46 -79 Q-48 -90 26 -90 Q-31 -86 -40 -72 L-45 0 -49 -53 M-49 61 L-34 91 8 103 "
            "L-31 99 -44 90 M41 -76 L35 -34 40 36 49 83 48 7", ASH)
    q.line("M-17 -80 L15 -80", 6, K)
    cut(q, "M-42 -61 Q4 -68 39 -62 L38 -3 Q-4 4 -40 -2", FOAM, 5)
    q.solid("M-33 -31 Q2 -66 32 -33 Q-3 2 -33 -31", K)
    q.dot(-1, -32, 12, FOAM)
    q.dot(-1, -32, 8, K)
    q.dot(3, -36, 3, CREAM)
    q.line("M-38 -53 L-24 -41 -23 -51 -12 -40 M36 -13 L20 -10 23 -26 15 -18 9 -23", 3, K)
    for side, ink in ((-1, SEA), (1, VERMILION)):
        t = q.at(30*side, 12, -14*side)
        t.line("M-8 0 L8 0", 13, K)
        t.line("M-6 0 L6 0", 7, ink)
    rivet(q, 0, 13, 14)
    for x in (-26, 0, 26):
        for y in range(35, 91, 17):
            t = q.at(x, y-abs(x)*.09)
            t.line("M-6 0 L6 0", 14, K)
            t.line("M-6 0 L6 0", 9, SILVER)
            t.dot(-2, 0, 2, K)
    for t in p.sides():
        t.line("M52 62 Q23 82 36 119 M34 51 Q2 79 17 121", 5, K)
        t.solid("M18 146 L37 157 19 167 41 185 35 169 53 162", K)
    p.line("M197 218 L227 209 M192 229 L211 224", 4, K)


def money(p):
    """Fan banknotes into a flower and curl one corner over the bundle."""
    q = p.at(132, 185, -8)
    for i, angle in enumerate((-43, -21, 0, 21, 43)):
        t = q.at(0, 0, angle, .8 if i in (0, 4) else 1)
        cut(t, "M-26 28 L-31 -144 30 -144 26 28", SILVER if i%2 else BONE, 5)
        t.line("M-21 -121 Q-12 -122 -12 -134 L12 -134 Q12 -123 21 -123 "
               "L19 -62 Q11 -58 10 -53 L-16 -54 -21 -63 Z", 3, K)
        t.dot(0, -103, 14, K)
        t.ring(0, -103, 9, 2.5, BONE)
        t.solid("M-4 -99 L0 -109 5 -100", BONE)
        t.line("M-12 -81 L12 -81 M-9 -74 L9 -74", 3, K)
        hatch(t, "M-25 -45 L13 -47", 5, 24)
        t.solid("M-25 -13 L-5 -54 -10 -10", CHAR)
    for t in p.sides():
        t.solid("M52 172 Q31 174 30 157 Q63 137 101 170 L110 214 Q71 225 40 207 Q85 204 69 190", K)
        t.line("M50 156 Q77 156 95 179 M61 210 L93 198", 3, BONE)
    cut(q, "M-63 -32 Q0 -53 63 -28 L59 5 Q3 -9 -56 8", CHAR, 6)
    q.line("M-51 -25 Q-1 -42 53 -24 M-48 -3 Q4 -17 55 -4", 3, SILVER)
    q.solid("M-41 -18 Q-3 -31 36 -20 L-11 -16 -25 -11", BONE)
    q.solid("M-48 11 L-24 0 30 1 57 8 45 37 -9 33 -26 43", K)
    q.line("M-36 17 L-24 32 M-17 13 L-7 29 M0 10 L3 24 M16 11 L18 26 M36 14 L32 28", 3, BONE)
    p.spark(37, 45, 16, K)
    p.spark(214, 27, 11, K)


def courier(p):
    """Spread cut-paper wings behind an envelope with a dripping wax seal."""
    for q in p.sides():
        q.solid("M115 120 C77 102 37 110 13 25 Q40 52 73 56 Q115 65 124 105 "
                "M91 125 Q34 122 20 79 Q49 101 84 96 M76 148 Q40 147 17 114 L90 128 "
                "M72 168 Q43 176 27 148 L67 143", K)
        q.solid("M27 50 Q55 69 78 69 Q98 76 109 88 Q55 72 43 73 "
                "M44 79 Q70 81 92 96 Q62 97 44 79 M44 105 L85 109 71 116", 0)
        hatch(q, "M44 57 Q90 70 109 91", 5, 9, K)
        q.line("M59 177 L34 195 M64 189 L53 207 M107 58 L91 30", 4, K)
    cut(p, "M61 113 L129 70 195 113 198 174 58 174", SILVER, 6)
    p.solid("M62 112 L126 87 189 112 129 158", K)
    cut(p, "M61 111 L129 126 197 109 195 176 59 176", BONE, 5)
    p.line("M64 171 L111 136 M146 135 L191 172 M64 112 L122 145 194 111", 4, K)
    p.solid("M65 121 L106 142 89 146 M153 142 L189 127 182 139 M92 166 L111 151 153 169", ASH)
    cut(p, "M106 138 Q111 116 128 121 Q143 114 151 137 L147 167 153 197 Q143 211 139 193 "
        "L136 163 129 170 128 221 Q121 241 115 224 L116 178 Q106 192 104 172", RUST, 5)
    p.dot(128, 141, 20, VERMILION)
    p.ring(128, 141, 16, 3, RUST)
    p.dot(128, 137, 6, K)
    p.solid("M127 137 L122 153 134 153", K)
    p.line("M111 138 Q113 128 122 126 M122 178 L122 207", 3, CREAM)
    p.dot(98, 200, 5, K)
    p.dot(155, 219, 4, K)
    p.spark(131, 41, 20, K)


SHEET = [
    ("Aufs Gramm", 113, measure), ("Zweitnummer", 104, phone),
    ("Scheinblüte", 145, money), ("Schmuggelpost", 239, courier),
]
