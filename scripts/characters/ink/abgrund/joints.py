"""Kneecaps, elbow points and other centres of rotation."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, K, MINT, PINK, RED, SILVER, TEAL, VIOLET, cut, hatch, rivet


def gearbox(p):
    for i in range(13):
        t = p.at(128, 128, i*360/13)
        t.solid("M-18 -81 L-13 -111 12 -111 19 -79", K)
        t.solid("M-10 -90 L-7 -105 8 -105 10 -99 0 -99", ASH)
    p.dot(128, 128, 91, K)
    p.ring(128, 128, 80, 14, CHAR)
    p.ring(128, 128, 76, 3.5, SILVER)
    for i in range(7):
        t = p.at(128, 128, i*360/7)
        t.solid("M-22 -62 Q0 -71 22 -62 L11 -42 -11 -42", 0)
        t.line("M-21 -57 L-13 -40 9 -39", 2.7, ASH)
        rivet(t, 0, -80, 8)
    p.ring(128, 128, 31, 8, SILVER)
    p.dot(128, 128, 20, 0)
    p.solid("M156 16 L140 53 162 44 156 72 176 61 153 89 156 65 134 72 137 52 "
            "M63 193 L54 222 41 194 43 171 38 183 32 156", 0)
    p.line("M192 160 L199 147 M195 168 L205 145 M171 194 L179 189", 3, BONE)


def fracture(p):
    """Shards reveal a single eye at the joint centre."""
    for angle, scale in ((0, .94), (34, .84), (70, 1), (102, .8), (134, .98), (173, .89),
                         (206, .96), (248, .81), (277, 1.02), (319, .96)):
        q = p.at(128, 128, angle, scale)
        q.solid("M-27 -30 L-23 -81 -3 -59 15 -113 32 -83 20 -64 26 -41 8 -25", K)
        q.solid("M-20 -44 L-16 -71 -5 -52 14 -95 8 -59 19 -52 10 -37", 0)
        q.solid("M2 -58 L16 -88 0 -31 -9 -39 M25 -75 L23 -61 14 -45", ASH)
        q.line("M-16 -54 L-11 -50 M16 -88 L9 -63", 3, BONE)
    p.solid("M35 135 L84 88 122 95 158 77 165 100 216 122 189 135 151 172 114 162 "
            "L76 171 80 153", K)
    p.solid("M57 132 Q125 67 197 127 Q124 183 57 132", BONE)
    p.solid("M64 128 Q120 81 190 123 Q132 98 68 140", ASH)
    p.dot(128, 127, 33, K)
    p.dot(128, 127, 27, RED)
    for i in range(24):
        t = p.at(128, 127, i*15)
        t.line(f"M0 16 L0 {19+i%6}", 2.8, FIRE)
    p.dot(128, 127, 15, K)
    p.dot(119, 118, 7, BONE)
    p.solid("M136 73 L123 102 139 94 109 122 126 102 114 107 "
            "M72 136 L99 146 86 155 102 158 98 172 104 154 94 154 110 145", K)


def nightshade(p):
    for i in range(9):
        q = p.at(128, 128, i*40)
        q.solid("M-10 -44 L-11 -95 16 -113 7 -90 24 -97 24 -78 9 -55", K)
        q.line("M-2 -92 L8 -98 M-3 -86 L-3 -66", 3, TEAL)
    for i in range(7):
        q = p.at(128, 128, i*360/7-9)
        cut(q, "M0 -9 Q-57 -46 -38 -83 L-20 -93 4 -80 21 -94 Q56 -61 0 -9", VIOLET, 5)
        q.solid("M-31 -66 L-30 -79 -8 -77 3 -63 23 -82 27 -63 3 -27 "
                "M-32 -54 L-10 -39 -16 -53", PINK)
        q.solid("M-24 -78 L-15 -60 7 -33 -11 -66 M9 -42 L16 -71 20 -51", K)
    p.dot(128, 128, 49, K)
    for i in range(15):
        q = p.at(128, 128, i*24)
        q.solid("M-8 -44 L0 -18 7 -43", MINT)
        q.solid("M-3 -46 L0 -29 4 -42", TEAL)
    p.dot(128, 128, 13, 0)


def web(p):
    """Uneven tension and a missing sector keep the spiderweb asymmetric."""
    spokes = ((39, 43), (108, 14), (186, 30), (227, 67), (236, 147),
              (209, 217), (129, 239), (73, 209), (26, 155), (15, 96))
    for x, y in spokes:
        p.line(f"M{x} {y} L131 133", 5, K)
        p.dot(x, y, 5, K)
    for i, ((x, y), (a, b)) in enumerate(zip(spokes, spokes[1:]+spokes[:1])):
        for j in range(2 if i == 3 else 4):
            q = p.at(131, 133, scale=.29+.21*j)
            q.line(f"M{x-131} {y-133} Q{(x+a-262)*.35} {(y+b-266)*.35} {a-131} {b-133}",
                   8-j, K)
    p.solid("M85 114 Q142 135 148 72 Q141 132 190 148 Q133 122 130 183 Q129 132 83 165", K)
    p.line("M204 140 L203 174", 3, K)
    p.dot(131, 133, 16, 0)
    for x, y, r in ((55, 85, 6), (83, 163, 9), (178, 61, 8), (203, 174, 6), (117, 207, 7)):
        p.dot(x, y, r, K)
        p.dot(x-1, y+1, r*.55, SILVER)
        p.dot(x-2, y-2, r*.3, BONE)


def patella(p):
    """The central opening sits where the cap protrudes while bending."""
    p.solid("M71 30 L99 52 118 16 127 43 159 14 160 60 193 28 186 74 223 73 196 124 "
            "L232 151 193 171 210 214 169 196 163 233 137 216 110 245 88 214 "
            "L39 224 65 173 25 161 53 119 28 74 77 84", K)
    for q in p.sides():
        q.solid("M62 87 L80 95 68 52 102 94 91 40 127 65 129 104 101 116 100 154 "
                "L71 188 85 155 44 153 79 133 65 117 51 84 M96 171 L130 151 "
                "L130 189 102 228 104 194 71 206", CHAR)
        cut(q, "M98 54 L121 67 127 95 115 119 92 141 68 126 74 102 98 95", SILVER, 4)
        q.solid("M104 71 L105 102 81 107 79 119 110 105 115 88 M78 124 L87 116 95 125", BONE)
        q.solid("M90 140 L114 147 130 162 121 201 104 215 107 173 98 163 83 187", SILVER)
        q.line("M92 150 L109 157 118 180 M101 91 L109 72", 3, BONE)
        hatch(q, "M74 165 L62 174 M83 129 L93 135", 4, 9)
    cut(p, "M89 123 L113 89 147 88 168 115 158 150 126 172 98 154", ASH, 7)
    p.solid("M102 126 L128 97 146 102 128 117 116 143 M131 153 L147 124 157 129 151 143", BONE)
    p.solid("M100 104 L131 118 113 128 141 157 122 130 144 116 115 110", K)
    p.line("M58 127 L49 139 M49 127 L40 142 M180 88 L194 75 M186 94 L201 86", 3, K)


SHEET = [
    ("Lagerschaden", 165, gearbox), ("Splitterblick", 150, fracture), ("Schlundblüte", 185, nightshade),
    ("Netzriss", 135, web), ("Kniescheibe", 205, patella),
]
