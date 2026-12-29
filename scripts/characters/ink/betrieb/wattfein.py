"""Lost laundry and the tools kept by the night shift at Wattfein."""

from abgrund.ink import ASH, BONE, K, SILVER, cut, hatch, rivet
from betrieb.marks import blanket, glint
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def peg(p):
    """Hang a patched cloth heart from the notched jaws of a wooden spring peg."""
    p.line("M15 81 Q118 137 242 76", 7, K)
    p.line("M22 81 Q62 103 110 105 M153 103 Q188 99 230 79", 2, BONE)
    cut(p, "M125 132 C94 68 18 105 53 162 Q71 194 138 235 "
        "C150 216 230 146 199 110 Q166 75 125 132", VERMILION, 7)
    p.solid("M53 125 Q52 163 137 202 Q180 174 200 126 Q207 159 137 229 "
            "Q46 171 53 125 M99 106 Q119 112 124 146 L105 126", RUST)
    p.line("M61 133 Q60 114 83 112 M69 153 L66 147 M153 117 Q166 104 179 110", 5, CREAM)
    q = p.at(145, 169, -23)
    cut(q, "M-30 -25 L23 -28 30 17 20 24 -26 26", SEA, 4)
    blanket(q, "M-24 -20 L18 -22 24 16 15 19 -21 20 Z", FOAM)
    q.spark(0, -1, 10, CREAM)
    q = p.at(125, 78, 16)
    cut(q, "M-26 -53 L-10 -58 2 -12 12 -61 27 -57 18 35 21 55 -20 55 -16 34", HONEY, 5)
    q.solid("M-19 -50 L-13 -50 -4 5 -10 1 M14 -55 L21 -53 12 3 8 0 M-12 23 L-5 36 -14 48", CREAM)
    q.solid("M-7 -26 L3 -9 12 -46 8 19 2 25 3 54 -4 54 -2 23 -6 15", K)
    q.dot(0, 30, 7, K)
    q.line("M-19 9 L14 -9 M-2 2 L18 9", 6, K)
    q.dot(0, 1, 14, K)
    q.ring(0, 1, 8, 4, SILVER)
    p.line("M72 78 L53 60 M86 65 L79 40 M199 183 L218 172 M191 198 L217 195", 5, K)
    glint(p, 198, 51, 15, -12)
    glint(p, 45, 196, 11, 12)


def iron(p):
    """Cut highlights into a cast-iron sole and curl the steam back over its handle."""
    p.solid("M59 143 C9 129 61 88 34 67 C82 87 36 117 59 143 "
            "M72 130 C45 89 98 72 69 44 C116 61 70 95 72 130 "
            "M93 60 C61 22 141 21 145 45 Q116 28 93 60", K)
    stipple(p, "M38 138 Q19 117 31 96 M64 94 Q79 64 54 46 M97 23 Q138 6 168 39", 7, 2)
    p.solid("M20 200 L173 177 236 191 213 201 238 206 151 217 169 221 52 233 83 220 21 220 55 210", K)
    p.line("M39 215 L176 201 M125 224 L195 215", 3, 0)
    q = p.at(127, 169, -7)
    q.line("M-45 -16 L-33 -67 Q-33 -81 -14 -82 L52 -82 Q78 -83 77 -65 L82 -10", 15, K)
    q.line("M-46 -29 L-35 -69 M56 -85 Q75 -85 75 -67 L77 -38", 3, BONE)
    cut(q, "M-31 -95 L-25 -99 Q9 -92 43 -100 L51 -95 52 -72 Q19 -64 -29 -69", SILVER, 6)
    q.solid("M-27 -83 Q-9 -81 46 -88 L46 -77 Q26 -71 -26 -73", K)
    q.line("M-19 -91 L27 -92 M-20 -77 Q2 -75 29 -80", 3, BONE)
    cut(q, "M-105 -4 Q-34 -58 77 -37 L98 -25 94 24 70 33 Q-57 33 -105 14", ASH, 7)
    q.solid("M-96 2 Q-15 -25 94 -20 L89 21 70 28 -12 27 -95 13 "
            "M-79 -12 Q-35 -34 22 -36 L0 -30 -45 -22", K)
    q.solid("M-82 1 Q-29 -17 14 -14 L-25 5 0 2 -11 11 -81 6 M54 -10 L78 -13 63 17 40 17", SILVER)
    q.line("M-90 11 Q-19 23 71 21 L86 16 M-75 -6 Q-9 -29 79 -24 M-24 -33 L9 -38", 3.5, BONE)
    hatch(q, "M-56 -2 L-9 -9 M56 -8 L73 -10", 6, 12)
    rivet(q, 23, 0, 10)
    p.line("M203 81 L223 57 M212 102 L236 90 M29 170 L13 164", 5, K)
    glint(p, 178, 39, 15)


def porthole(p):
    """Float a paper ferry in the wash behind the metal rim of the drum."""
    p.dot(127, 138, 98, K)
    p.dot(127, 138, 91, SEA)
    p.ring(127, 138, 87, 5, FOAM)
    p.dot(127, 138, 79, K)
    p.dot(127, 138, 73, NAVY)
    p.solid("M62 112 Q84 59 147 71 Q86 78 79 120 M149 72 Q183 80 192 113 Q177 87 147 86", SEA)
    p.line("M65 109 Q78 77 112 70", 3, FOAM)
    cut(p, "M20 116 L43 113 46 165 22 163", SILVER, 5)
    p.line("M29 123 L30 154 M38 128 L39 142", 4, K)
    cut(p, "M208 109 L234 117 234 155 208 167 Q197 135 208 109", BONE, 5)
    p.solid("M214 121 L228 125 228 150 215 154", K)
    p.line("M126 119 L126 79", 5, K)
    cut(p, "M124 78 L166 87 125 98", VERMILION, 3)
    cut(p, "M62 125 L103 137 126 100 149 128 191 112 159 169 98 177", CREAM, 5)
    p.solid("M73 133 L103 144 121 162 95 161 M126 109 L125 138 146 130 M140 151 L181 122 156 168", HONEY)
    p.line("M72 129 L125 148 183 117 M126 102 L125 148", 4, K)
    p.solid("M56 146 Q76 135 98 154 Q125 175 149 153 Q184 127 199 146 "
            "C196 175 166 211 128 211 Q73 209 56 146", SEA)
    p.solid("M56 143 Q79 133 102 153 Q129 171 152 148 Q184 127 199 143 Q177 139 168 159 "
            "Q183 153 197 155 Q177 160 166 173 Q137 195 103 173 Q79 149 56 152", K)
    p.solid("M63 145 Q80 137 105 159 Q132 176 157 151 Q168 142 184 142 "
            "Q166 148 155 167 L163 165 Q135 190 96 161 Q84 149 63 145", FOAM)
    p.line("M84 178 Q109 206 148 198 M156 195 L171 186", 4, FOAM)
    for x, y, r in ((48, 65, 14), (74, 30, 11), (106, 19, 5), (153, 31, 6), (210, 63, 9)):
        p.dot(x, y, r+3, K)
        p.dot(x, y, r-2, FOAM)
        if r > 8:
            p.dot(x-3, y-3, 3, BONE)
    glint(p, 184, 37, 12, 12)


def sock(p):
    """Aim a single striped sock through a broken orbit, with the loose yarn trailing."""
    p.solid("M122 44 Q173 33 222 13 L185 45 234 30 188 78 138 104", K)
    p.solid("M159 61 L189 38 181 54 219 39 186 66 172 64 160 83", HONEY)
    p.line("M194 88 L229 60 M208 97 L237 78 M53 128 Q30 104 62 77 Q74 67 95 59", 4, K)
    stipple(p, "M41 83 Q53 50 119 28 M186 167 Q244 127 215 111", 7, 2)
    q = p.at(133, 129, 18)
    cut(q, "M-21 -69 L55 -67 53 36 Q53 57 29 62 L-40 106 C-84 131 -113 75 -77 54 "
        "L-20 9", FOAM, 6)
    q.solid("M30 -64 L52 -63 49 40 26 58 -41 99 -65 104 -80 88 -51 81 17 32 "
            "M-18 17 L-15 -21 -7 4 22 12", SEA)
    q.solid("M-18 -47 Q24 -38 52 -48 L52 -29 Q21 -21 -18 -29 "
            "M-17 -12 Q12 -3 50 -11 L50 7 Q24 18 -17 6 M-31 23 L0 74 -14 83 -44 34", NAVY)
    cut(q, "M-28 -86 Q15 -78 62 -87 L61 -55 Q26 -42 -26 -54", CREAM, 6)
    for t in q.along("M-18 -78 Q24 -72 55 -79", 10):
        t.line("M0 0 L0 17", 4, RUST)
    cut(q, "M-74 52 Q-49 61 -39 105 C-86 132 -116 75 -74 52", VERMILION, 5)
    cut(q, "M50 17 Q7 16 15 71 L37 57 Q56 52 50 17", VERMILION, 5)
    q.solid("M-93 76 Q-73 104 -49 90 L-46 103 Q-87 119 -93 76 M23 62 L49 32 45 47", RUST)
    q.line("M-86 79 Q-85 67 -76 64 M21 43 Q22 28 38 25", 4, CREAM)
    p.line("M25 141 C3 188 236 161 228 111", 6, K)
    p.line("M53 161 Q95 170 151 156", 2.5, CREAM)
    p.line("M100 217 C164 196 175 229 147 231 C125 231 127 194 190 198", 4, K)
    glint(p, 65, 55, 17)
    glint(p, 205, 182, 12, -16)


SHEET = [
    ("Klammerherz", 108, peg), ("Wolkeneisen", 146, iron),
    ("Trommelsee", 116, porthole), ("Sockenkomet", 87, sock),
]
