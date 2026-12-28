"""Smaller vertical pieces, still readable below the elbow."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, RED, SILVER, cut, hatch, rivet


def machine(p):
    """Two wire coils, a cantilever and an exposed needle housing."""
    p.line("M117 66 C50 43 27 116 83 145 Q123 169 99 206", 12, K)
    p.line("M117 66 C50 43 27 116 83 145 Q123 169 99 206", 4, SILVER)
    q = p.at(130, 105, 26)
    q.solid("M-64 -34 L-59 -67 69 -68 69 -51 52 -43 64 28 41 45 14 46 12 104 "
            "L-6 125 -21 99 -20 44 -62 35", K)
    q.solid("M-50 -54 L42 -55 42 23 -48 24", 0)
    q.line("M-61 -52 L-13 -50 31 -51 M47 -43 L54 17 42 34 -43 29", 4, ASH)
    for x in (-34, 13):
        t = q.at(x, -10)
        cut(t, "M-19 -34 L18 -34 22 -21 17 25 10 34 -14 33 -21 26", CHAR, 5)
        for i in range(-4, 5):
            y = i*6
            t.line(f"M-15 {y+3} L14 {y-2}", 3, SILVER)
        t.line("M-8 -20 L-10 24", 3, BONE)
    rivet(q, 45, -55, 10)
    rivet(q, -55, -52, 9)
    rivet(q, 40, 30, 8)
    q.line("M-1 35 L-1 146", 5, K)
    cut(q, "M-21 45 L16 46 18 98 6 115 -7 115 -18 102", ASH)
    for y in range(53, 105, 8):
        q.line(f"M-17 {y} L14 {y}", 4.5, K)
    q.line("M-7 54 L-7 102 M-1 115 L0 124", 3.5, BONE)
    p.solid("M64 226 Q48 245 65 245 Q82 245 64 226", K)
    p.spark(185, 164, 15, K)
    p.spark(74, 46, 11, K)


def lighter(p):
    p.solid("M86 100 Q59 58 112 22 Q108 55 124 49 Q135 35 128 12 "
            "Q185 40 158 85 L186 68 Q183 89 161 112", K)
    p.solid("M107 111 Q70 71 102 44 L103 67 Q132 51 138 29 Q175 60 136 96 L165 87 "
            "L143 111", FIRE)
    p.solid("M129 110 Q88 82 128 60 L120 83 146 59 134 89", GOLD)
    q = p.at(117, 168, -11)
    cut(q, "M-36 -61 L42 -61 41 -24 -34 -19", ASH)
    for x in range(-26, 34, 12):
        q.dot(x, -49, 4, K)
        q.dot(x, -36, 4, BONE)
    cut(q, "M39 -32 L73 -92 99 -68 68 -14 48 -8", RED, 5)
    q.line("M57 -47 L75 -76 86 -68", 4, FIRE)
    cut(q, "M-48 -31 L45 -33 46 60 36 70 -40 67 -49 57", RED, 6)
    q.line("M-39 -25 L-38 56 34 62 M-24 -22 L30 -24", 4, FIRE)
    q.solid("M-29 12 Q-24 -20 3 -14 L26 -3 32 17 18 27 12 49 -6 53 -19 33", K)
    q.solid("M-22 8 L-6 -5 16 0 23 19 10 27 5 41 -9 36 -19 19", SILVER)
    q.solid("M-18 7 L-3 13 -10 19 M4 13 L19 7 11 19 M-1 15 L4 25 -6 24", K)
    hatch(q, "M-11 28 L9 32", 5, 15)
    rivet(q, 46, -31, 8)


def fray(p):
    """Wind alternating strands across the same torn length of hemp."""
    p.solid("M73 40 L95 22 102 15 119 42 Q176 72 182 111 Q190 147 138 162 "
            "L117 132 144 115 131 86 83 59", K)
    paths = ("M96 32 C139 57 219 125 129 148 Q62 174 76 112 Q93 68 142 106 "
             "Q168 135 111 203", "M83 183 Q158 142 178 63")
    for path in paths:
        p.line(path, 39, K)
        p.line(path, 28, ASH)
        for t in p.along(path, 11):
            t.solid("M-7 -15 Q16 0 8 15 L2 15 Q9 -4 -13 -14", K)
            t.solid("M-10 -10 Q6 -2 0 9 L-4 3", BONE)
    p.solid("M79 32 L53 15 65 37 45 26 74 61 48 59 72 74 96 53 "
            "M88 188 L64 188 38 216 72 205 68 228 97 202 M117 192 L136 221 123 217 "
            "L114 243 106 209 87 234 95 192 M164 70 L148 29 173 51 177 14 188 43 207 22 "
            "L198 67 219 51 200 82", K)
    p.line("M73 47 L92 49 M101 206 L96 215 M120 198 L123 208 M168 53 L179 73 "
           "M187 58 L197 39 M73 194 L53 208", 3, SILVER)
    p.line("M139 87 Q114 122 90 140", 37, K)
    p.line("M139 87 Q114 122 90 140", 24, ASH)
    for t in p.along("M139 87 Q114 122 90 140", 11):
        t.solid("M-7 -13 Q13 -4 5 13 L0 13 Q7 -3 -12 -13", K)
        t.line("M-4 -5 L-1 1", 3, BONE)


def boar(p):
    for q in p.sides():
        q.solid("M129 12 L97 38 93 23 80 59 48 38 55 78 71 97 50 128 69 123 58 157 "
                "L99 168 90 197 117 208 129 244", K)
        q.solid("M129 28 L105 49 103 38 93 73 58 53 73 82 99 95 69 101 81 120 74 137 "
                "L96 131 103 179 122 195 129 202", CHAR)
        q.solid("M127 43 L104 76 118 68 107 93 79 88 108 114 130 106 "
                "M72 148 L90 128 96 151 M89 69 L71 66 77 80 M105 162 L129 197 128 168", ASH)
        q.solid("M75 91 L124 107 101 133 81 112 98 117 M126 61 L120 85 130 108", K)
        q.solid("M89 103 L111 111 102 116", GOLD)
        q.dot(103, 111, 3, K)
        cut(q, "M113 172 Q66 193 38 122 Q45 195 110 194", BONE, 5)
        q.line("M53 159 Q66 181 94 185", 3, SILVER)
        q.line("M113 178 L99 158 M120 212 L125 222", 3, ASH)
    cut(p, "M89 139 L108 119 139 118 165 136 157 167 133 177 108 171 94 161", ASH, 5)
    p.solid("M105 130 L119 141 116 158 105 156 99 143 M137 136 L151 130 155 144 144 161 135 154", K)
    p.line("M116 130 L136 129 M109 163 L122 169", 3, SILVER)


def eclipse(p):
    """A pale, scaled serpent threads through a heavy black crescent."""
    p.solid("M182 16 C21 28 26 237 191 206 C78 152 108 53 182 16", K)
    p.solid("M108 60 Q44 134 125 184 Q75 133 108 60 M102 66 L148 34 119 48", ASH)
    p.line("M57 94 Q79 27 154 15 M105 207 Q146 227 187 208", 3, K)
    path = "M167 98 C216 57 78 79 61 122 C30 203 186 121 166 171 Q161 200 126 222"
    p.solid("M114 217 Q135 219 156 196 Q152 238 85 242", K)
    p.solid("M119 223 Q140 221 147 207 Q144 228 104 237", SILVER)
    p.line(path, 23, K)
    p.line(path, 15, SILVER)
    for q in p.along(path, 10):
        q.solid("M-3 -8 L4 -3 1 4 3 8 -4 6 0 -2", K)
        q.dot(-3, -3, 1.8, BONE)
    p.solid("M75 73 Q53 100 74 139 L115 125 123 68 Q98 107 108 113 L88 120", K)
    p.line("M83 74 Q71 91 80 121", 3, ASH)
    cut(p, "M181 76 L196 90 182 110 152 126 134 121 137 101 156 86", BONE)
    p.solid("M141 100 L156 99 146 108 M150 119 L165 108 171 119 M166 92 L178 81 171 104", K)
    p.line("M138 121 L121 133 109 129 M121 133 L115 144", 3, K)
    p.spark(146, 60, 14, K)
    p.spark(65, 75, 12, K)
    p.spark(96, 142, 13, BONE)


SHEET = [
    ("Nadelwerk", 215, machine), ("Glut im Blech", 200, lighter), ("Seilriss", 225, fray),
    ("Keiler", 240, boar), ("Mondhäutung", 265, eclipse),
]
