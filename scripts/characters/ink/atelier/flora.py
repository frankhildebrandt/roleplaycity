"""Broad blooms, fine stems and drifting seeds for the botanical sheet."""

from math import cos, radians, sin

from riot import K, W, Y, patch

PLUM, PINK, BLUSH = "#92204c", "#e1507a", "#f7b7ae"
MOSS, LEAF, MINT = "#175547", "#3a9671", "#9fd976"
LILAC, IRIS = "#b69df4", "#65449c"


def leaf(p, tone=LEAF):
    patch(p, "M0 0 Q-38 -32 0 -81 Q36 -37 0 0", tone, 4)
    p.solid("M0 -2 Q-6 -25 0 -69 Q23 -35 0 -2", MOSS)
    p.line("M0 -4 L0 -60 M0 -22 L12 -40 M0 -35 L-10 -52", 3, K)


def peony(p):
    for x, y, angle, scale in ((84, 105, -54, 1), (76, 158, -123, .93), (160, 162, 134, 1.24),
                               (173, 100, 54, .96), (114, 167, 193, .93)):
        leaf(p.at(x, y, angle, scale))
    for i, angle in enumerate((-50, 2, 55, 116, 179, 242)):
        q = p.at(127, 117, angle, 1-.08*(i%3))
        patch(q, "M0 0 Q-53 15 -59 -33 Q-66 -65 -44 -75 Q-37 -104 -7 -92 "
              "C16 -114 66 -87 58 -54 Q63 -30 37 -17", PLUM, 4)
        q.solid("M-53 -45 Q-60 -66 -40 -68 Q-33 -95 -10 -85 Q25 -102 48 -68 L20 -75 "
                "Q2 -70 -23 -50", PINK)
        q.line("M-38 -66 Q-33 -81 -14 -79 M-7 -81 L9 -85", 3, BLUSH)
    for i in range(5):
        q = p.at(126, 118, 72*i+25)
        patch(q, "M-50 -5 Q-72 -59 -29 -57 Q-9 -83 23 -56 Q59 -58 51 -17 "
              "Q-1 -48 -50 -5", PINK, 4)
        q.line("M-47 -40 Q-41 -52 -27 -50 Q-15 -68 7 -57", 4, BLUSH)
        for t in q.along("M-31 -28 Q-1 -48 32 -32", 9):
            t.line("M0 0 L3 -9", 2.5, PLUM)
    p.dot(126, 118, 41, K)
    for i in range(8):
        q = p.at(126, 118, i*45)
        q.solid("M0 -33 Q19 -33 17 -16 Q14 -23 -1 -26", PINK)
        q.dot(0, -17, 4, Y)
    p.spark(126, 118, 10, BLUSH)


def blossom(p):
    """Sweep a cherry branch diagonally, breaking away into drifting petals."""
    p.solid("M16 215 Q79 193 111 126 L95 73 113 88 122 119 Q158 52 231 17 "
            "Q184 57 160 93 L212 68 159 111 117 170 187 160 167 144 227 167 "
            "Q131 169 89 204", K)
    p.line("M161 84 L164 49 M86 152 L62 120", 5, K)
    p.line("M76 190 L121 144 M109 94 L117 131 M147 108 L177 92", 3, MOSS)
    for x, y, angle, size in ((86, 149, -48, .8), (147, 155, 141, .74), (166, 56, -19, .51)):
        leaf(p.at(x, y, angle, size))
    for x, y, angle, size in ((80, 160, -15, 1.11), (107, 81, 11, .77),
                              (207, 63, 24, .81), (174, 148, 40, .9)):
        q = p.at(x, y, angle, size)
        for i in range(5):
            t = q.at(0, 0, i*72)
            patch(t, "M0 0 C-31 -24 -15 -44 0 -33 C20 -46 28 -19 0 0", BLUSH, 3.8)
            t.solid("M0 0 L-8 -21 0 -14 10 -24", PINK)
            t.dot(4, -13, 2, K)
        q.dot(0, 0, 8, K)
        q.dot(0, 0, 4, Y)
    for x, y, angle in ((36, 78, -8), (157, 237, 24), (63, 58, 38), (218, 210, 14)):
        q = p.at(x, y, angle)
        patch(q, "M0 0 Q-20 -17 -7 -28 L0 -22 5 -31 Q19 -18 0 0", PINK, 3)


def orchid(p):
    """Three cupped petals sit above the paired, folded labellum."""
    p.solid("M116 139 Q208 169 229 102 C259 194 136 170 111 239 Q125 203 139 194 "
            "Q49 231 24 171 Q82 210 116 139", K)
    p.line("M76 193 Q112 197 132 166 M160 178 Q199 171 216 160", 4, LEAF)
    patch(p, "M127 125 C37 42 129 -35 170 46 Q184 86 127 125", IRIS)
    p.solid("M106 36 Q149 6 161 56 L150 98 144 53 131 103 120 60 112 90", LILAC)
    for q in p.sides():
        patch(q, "M128 121 C98 21 -10 19 20 116 Q34 165 123 135", LILAC, 5)
        q.solid("M116 117 Q66 76 41 74 L82 104 39 96 84 120 41 122 Q86 146 116 117", IRIS)
        q.line("M28 103 Q21 59 65 64 M43 119 L65 126", 4, W)
        patch(q, "M128 120 Q70 123 54 175 Q105 188 130 146", PLUM, 5)
        q.solid("M108 139 Q92 154 66 169 Q76 154 108 139", PINK)
    patch(p, "M128 104 C92 80 80 130 118 140 C74 198 180 198 138 140 C176 132 164 83 128 104", BLUSH, 5)
    p.solid("M106 117 Q128 100 149 117 L136 125 128 144 120 124", Y)
    for x, y in ((116, 118), (128, 125), (140, 118), (128, 160), (120, 166), (136, 166)):
        p.dot(x, y, 3, K)


def lavender(p):
    for x, y, angle, size in ((141, 239, -26, .85), (120, 235, 21, .94), (102, 237, 3, 1.04)):
        q = p.at(x, y, angle, size)
        q.line("M0 0 Q8 -95 0 -188", 4.5, K)
        q.solid("M4 -44 Q-25 -60 -27 -112 Q-12 -103 4 -44 M4 -24 Q35 -39 31 -78 Q21 -65 4 -24", K)
        for i in range(6):
            t = q.at(2, -105-i*15, -32 if i%2 else 32, 1.1-.06*i)
            patch(t, "M0 0 Q-15 -20 0 -35 Q17 -19 0 0", IRIS, 4)
            t.line("M-2 -13 L0 -24", 4, LILAC)
        q.solid("M0 -178 Q-23 -196 0 -212 Q21 -193 0 -178", K)
        q.dot(0, -197, 5, LILAC)


def dandelion(p):
    def seed(q, length):
        q.line(f"M0 0 L0 {-length}", 2.5, K)
        q.solid("M0 5 Q-7 -3 0 -14 Q7 -3 0 5", K)
        t = q.at(0, -length)
        for angle in (-64, -33, 0, 33, 64):
            r = t.at(0, 0, angle)
            r.line("M0 0 L0 -15", 2.3, K)
            r.dot(0, -15, 2, K)

    p.solid("M42 233 Q115 160 93 86 Q132 154 60 239", K)
    p.solid("M61 215 Q56 180 23 160 Q17 194 61 215 M73 209 L97 166 98 182 140 151 "
            "L115 194 107 188", K)
    for i in range(11):
        q = p.at(92, 91, 61+i*26).at(0, -10)
        seed(q, 43+i%3*4)
    p.dot(92, 91, 18, K)
    for i in range(8):
        a = radians(i*45)
        p.dot(92+11*cos(a), 91+11*sin(a), 2.7, 0)
    for x, y, angle, length in ((130, 65, 31, 32), (178, 78, 70, 38), (159, 100, 91, 41),
                                (181, 183, 42, 38), (167, 213, 71, 23), (183, 38, 63, 23)):
        seed(p.at(x, y, angle), length)


def calla(p):
    for x, y, angle, scale in ((129, 231, -24, .81), (101, 238, 25, .92), (122, 241, -1, 1.04)):
        q = p.at(x, y, angle, scale)
        q.line("M0 0 Q16 -77 0 -109", 6, K)
        patch(q, "M0 -88 C13 -130 -69 -149 -28 -216 Q-15 -190 32 -178 "
              "C57 -154 9 -125 0 -88", W, 4)
        q.solid("M-26 -197 Q-38 -155 2 -143 Q25 -142 28 -171 Q7 -163 -26 -197", MOSS)
        q.line("M-7 -138 L-10 -184", 12, K)
        q.line("M-7 -138 L-10 -184", 5, Y)
        q.solid("M-34 -169 C-12 -144 28 -160 40 -167 L6 -101 C2 -136 -27 -131 -34 -169", K)
        q.solid("M-22 -154 Q10 -140 33 -160 L8 -115 Q9 -137 -22 -154", W)
    p.solid("M104 228 Q94 164 30 134 Q61 210 104 228 M135 230 Q211 212 220 121 Q164 138 135 230", MOSS)
    p.line("M100 222 L40 144 M143 222 Q168 184 207 142", 4, K)


def berries(p):
    stem = "M200 225 Q76 179 56 34 M76 98 Q125 110 167 78 M88 123 Q60 119 56 164 M165 92 L210 119"
    p.line(stem, 6, K)
    for x, y, angle, size in ((88, 123, -30, 1.35), (86, 108, 34, 1.35), (97, 104, 78, 1.4),
                              (103, 148, -116, 1.1), (132, 181, 202, .84), (175, 102, 39, .87)):
        q = p.at(x, y, angle, size)
        leaf(q)
        for t in q.along("M0 -12 L0 -53", 10):
            t.line("M0 0 L12 -8", 1.6, MINT)
    for x, y, scale in ((152, 143, 1.17), (56, 179, .9), (212, 134, .86)):
        q = p.at(x, y, scale=scale)
        for row, count in enumerate((2, 3, 4, 3, 2)):
            for i in range(count):
                t = q.at((i-(count-1)/2)*15, row*13-18)
                t.dot(0, 0, 11, K)
                t.dot(0, 0, 8, PLUM)
                t.dot(-2, -3, 3, BLUSH)
        q.solid("M-29 -19 L-6 -38 -3 -48 3 -39 31 -21 8 -25 0 -9 -7 -28", K)


def cone(p):
    p = p.at(0, 4)
    branch = "M18 45 Q96 84 187 42"
    p.line(branch + " M120 59 L147 95", 6, K)
    for i, t in enumerate(p.along(branch, 12, 26)):
        q = t.at(0, 0, 4+7*i)
        q.solid("M0 0 Q-13 -23 -6 -46 Q3 -30 0 0", K)
        if i < 6:
            q.solid("M0 0 Q-11 34 -3 56 Q2 41 0 0", K)
    p = p.at(139, 148, 18)
    p.solid("M0 -67 C93 -71 58 76 0 95 C-58 76 -93 -71 0 -67", K)
    for row, count in enumerate((1, 2, 3, 4, 3, 4, 3, 2)):
        for i in range(count):
            q = p.at(27*(i-(count-1)/2), 80-row*18, 8*(i-count*.5))
            q.solid("M0 4 Q-27 -12 -13 -24 L0 -19 13 -24 Q24 -13 0 4", K)
            q.line("M-13 -14 L0 -4 13 -14", 3.8, 0)
            q.dot(0, -13, 2.5, 0)


def mushrooms(p):
    for x, y, angle, scale, hue in ((132, 207, 9, 1.1, PINK), (82, 220, -17, .67, PLUM)):
        q = p.at(x, y, angle, scale)
        patch(q, "M-16 -96 L18 -96 Q5 -33 32 0 Q4 22 -28 0 Q0 -42 -16 -96", W)
        q.solid("M-10 -80 L15 -80 20 -49 5 -61 -6 -49 -21 -52 M-8 -43 L-3 -18 -19 0", K)
        patch(q, "M-74 -89 Q-87 -116 0 -166 Q78 -141 74 -87 Q-12 -57 -74 -89", hue, 6)
        q.solid("M-68 -90 Q0 -121 70 -91 Q0 -68 -68 -90", K)
        for t in q.along("M-53 -91 Q3 -104 55 -91", 9):
            t.line("M0 0 L3 7", 3, BLUSH)
        for a, b, r in ((-8, -148, 8), (24, -127, 12), (-24, -115, 8), (-47, -111, 4), (47, -113, 6)):
            q.dot(a, b, r, W)
    p.solid("M20 233 L30 216 50 226 41 202 86 228 121 195 113 225 163 209 149 224 196 175 190 205 "
            "232 192 208 225 237 218 212 237", K)
    p.spark(64, 46, 14, K)
    p.spark(224, 153, 9, K)


def cactus(p):
    patch(p, "M112 202 L104 155 Q40 176 29 105 Q19 76 43 75 Q64 78 65 100 Q67 128 103 116 "
          "L100 56 Q108 13 145 38 Q159 50 149 126 Q186 138 187 98 Q185 56 221 80 "
          "Q244 105 205 151 Q192 171 152 165 L158 204", LEAF)
    p.line("M124 44 L129 197 M111 68 L114 147 M138 72 L140 168 M45 85 Q45 149 94 136 "
           "M165 149 Q212 150 207 95", 4, MOSS)
    for x, y in ((98, 68), (150, 88), (181, 129), (212, 139), (105, 173), (52, 141), (205, 87)):
        p.at(x, y, x+y).solid("M-14 -7 L11 4 -14 0 M-1 14 L3 -10 6 0", K)
    patch(p, "M64 182 Q130 200 195 182 L170 236 84 236", "#cf5a34")
    p.line("M89 201 L103 221 120 203 139 222 155 204 171 217", 5, W)
    patch(p, "M96 51 Q83 39 85 22 L109 35 127 12 141 38 169 25 Q169 57 142 58 L111 57", PINK, 5)
    p.line("M128 32 L128 48", 4, Y)


SHEET = [
    ("Pfingstrose", peony), ("Kirschzweig", blossom), ("Orchidee", orchid), ("Lavendel", lavender),
    ("Pusteblume", dandelion), ("Calla", calla), ("Brombeere", berries), ("Kiefernzapfen", cone),
    ("Fliegenpilze", mushrooms), ("Blütenkaktus", cactus),
]
