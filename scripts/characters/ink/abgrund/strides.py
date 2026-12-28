"""Long pieces with most of their mass above the knee."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, MINT, OIL, RED, SILVER, TEAL, cut, hatch, rivet


def centipede(p):
    """Fit pairs of hooked legs to the tangent of an S-shaped spine."""
    path = "M125 48 C72 93 178 107 136 153 Q99 189 132 219"
    rings = list(p.along(path, 10))
    for i, t in reversed(list(enumerate(rings))):
        for side in (-1, 1):
            q = t.at(0, 0, -90, 1-.022*i, flip=side > 0)
            q.solid("M8 1 L21 0 25 7 35 14 25 12 18 5 8 8", K)
            q.line("M14 4 L20 3 26 10", 2, RED)
        q = t.at(0, 0, scale=1-.02*i)
        cut(q, "M-8 -10 L-3 -16 8 -14 11 0 8 14 -3 16 -8 10", CHAR, 3)
        q.solid("M2 -12 L8 0 2 12 3 2 -4 0 3 -2", RED)
        q.line("M-4 -9 L-2 -2 M-4 9 L-2 2", 2, SILVER)
    for q in p.sides():
        q.solid("M128 66 L107 49 98 33 104 15 108 31 116 36 114 20 122 30 130 29", K)
        q.solid("M104 34 L116 41 125 35 128 53 119 57", RED)
        q.line("M109 40 L119 48", 3, GOLD)
    p.solid("M120 210 Q134 226 119 244 L136 229 144 239 138 216", K)
    p.line("M128 38 L127 57", 3, K)


def spire(p):
    """Stack arches, fractured windows and debris in a falling cathedral."""
    p.dot(124, 77, 42, K)
    p.dot(124, 77, 38, SILVER)
    p.solid("M86 96 L94 54 100 79 105 63 108 25 114 46 122 14 132 62 144 34 "
            "L149 78 163 45 158 110 171 97 158 134 165 147 144 172 148 196 "
            "L129 241 115 205 119 188 102 166 93 122 83 105", K)
    p.solid("M97 86 L113 72 122 29 128 67 138 57 143 84 163 61 147 99 129 84 "
            "L111 100 M103 130 L118 108 134 101 152 114 132 109 118 130 112 155", CHAR)
    for x, y, h in ((99, 85, 24), (109, 71, 27), (119, 54, 31), (135, 70, 32), (148, 87, 28)):
        t = p.at(x, y)
        t.solid(f"M-3 {h} L-3 0 1 -10 4 0 3 {h} 0 {h-8}", BONE)
    p.dot(125, 102, 20, K)
    p.ring(125, 102, 15, 3, SILVER)
    for i in range(7):
        p.at(125, 102, 360*i/7).solid("M-3 -10 L0 -13 3 -10 0 -3", BONE)
    p.solid("M112 156 Q111 130 127 123 Q146 130 143 160 L136 171 137 144 "
            "Q129 122 120 144 L122 175 M121 185 L128 198 139 175 128 213", SILVER)
    p.line("M122 146 L124 167 M130 138 L131 158 M143 134 L150 124", 2.5, ASH)
    p.solid("M95 158 L105 169 105 183 M145 184 L155 161 153 180 M118 237 L107 202 118 219 "
            "M156 27 L162 20 166 18 164 25 M89 38 L98 35 89 47", K)


def fathoms(p):
    p.solid("M95 41 Q112 14 142 30 L168 60 162 95 150 102 160 160 145 179 143 224 "
            "L130 245 114 196 118 168 90 114 104 94 87 76", K)
    p.line("M112 37 L110 19 127 15 134 32 M151 50 Q175 55 162 87 Q132 111 157 146 "
           "Q175 163 146 202 M92 72 Q76 106 101 134 Q128 154 99 180", 7, K)
    p.line("M155 51 Q175 55 162 87 Q132 111 157 146 Q175 163 146 202 "
           "M92 72 Q76 106 101 134 Q128 154 99 180", 2.5, TEAL)
    p.dot(128, 62, 39, K)
    p.dot(128, 62, 34, TEAL)
    p.ring(128, 62, 26, 7, K)
    p.dot(128, 62, 24, OIL)
    p.solid("M109 67 Q118 38 139 45 L147 63 139 77 132 72 122 80", MINT)
    p.solid("M112 53 L123 54 120 63 112 61 M128 55 L142 50 138 61 131 63 M126 61 L130 69 121 69", K)
    p.line("M106 68 L151 68 M124 37 L122 84 M142 43 L139 80", 3, K)
    for i in range(10):
        rivet(p.at(128, 62, i*36), 0, -31, 4)
    cut(p, "M100 89 L132 98 154 89 150 109 113 116", OIL)
    p.line("M109 100 L133 106 148 100 M126 121 L134 178", 3, MINT)
    for x, y, side in ((124, 128, True), (129, 139, False), (125, 158, True), (142, 175, False)):
        q = p.at(x, y, 22, flip=side)
        q.solid("M0 0 Q28 -23 23 14 L18 3 9 14 16 -3", TEAL)
        q.dot(16, 0, 3, MINT)
    p.solid("M114 177 L132 193 141 168 132 229 128 200 M88 145 L109 166 104 151", OIL)
    p.line("M124 190 L130 212 M136 188 L137 182", 2.5, MINT)
    for x, y, r in ((94, 29, 6), (153, 20, 4), (166, 35, 7), (101, 194, 4)):
        p.ring(x, y, r, 3, K)


def banshee(p):
    """Leave a narrow strip of bare skin between the trailing locks."""
    p.solid("M96 112 Q76 78 91 45 Q96 11 134 12 Q175 21 164 71 L170 126 "
            "L154 106 Q179 159 137 188 Q118 202 136 244 Q96 213 120 176 "
            "L110 185 Q122 156 112 140 Q109 178 92 181 Q111 141 96 87", K)
    cut(p, "M105 44 Q131 16 153 50 L146 80 133 102 116 98 100 72", BONE, 3)
    p.solid("M102 57 L119 60 115 67 120 84 111 68 101 63 M131 58 L149 53 145 64 137 66 "
            "L134 79 131 69 M125 60 L130 72 120 74 M116 85 Q129 67 137 86 Q136 107 123 99", K)
    p.line("M107 61 L114 63 M136 61 L142 59 M123 84 Q129 80 133 84", 2, SILVER)
    p.solid("M104 28 L133 19 146 23 106 55 116 38 93 61 M118 29 L156 33 163 65 139 48", K)
    p.solid("M93 93 Q87 34 119 23 Q86 18 93 93 M148 37 Q164 56 153 88 L145 143 "
            "L164 92 158 107 M106 89 Q152 148 125 185 Q141 130 104 114 M141 114 "
            "Q148 166 129 197 L149 158 151 133 M116 185 Q99 219 125 232 L112 211", ASH)
    p.line("M91 81 Q86 39 106 30 M154 42 Q162 67 148 106 M103 100 Q129 142 118 164 "
           "M150 154 Q120 194 129 216", 2.6, BONE)
    p.solid("M98 140 Q99 199 115 205 Q84 181 98 140 M150 161 Q133 204 154 235 Q120 216 150 161", K)


def viper(p):
    path = "M127 51 C44 121 188 90 148 148 C96 206 90 159 134 133 Q155 119 144 184"
    p.solid("M131 161 C169 210 104 209 128 245 Q87 222 133 187 L127 166", K)
    p.line(path, 30, K)
    p.line(path, 23, GOLD)
    for t in p.along(path, 13, 3):
        t.solid("M-6 -12 L1 -4 5 -10 9 -3 8 8 0 3 -7 8", K)
        t.line("M-4 -1 L3 1 M-3 9 L1 10", 2, RED)
    p.line("M145 149 Q127 172 112 174", 27, K)
    p.line("M143 152 Q126 174 112 174", 19, GOLD)
    hatch(p, "M145 147 Q128 165 114 166", 6, 14)
    cut(p, "M115 73 L94 35 112 18 134 15 167 33 155 61 136 80", GOLD, 5)
    p.solid("M100 32 L119 44 131 40 158 31 154 56 149 48 138 76 115 61 "
            "M110 27 L124 24 135 34 126 36", K)
    p.solid("M116 54 L142 49 134 70 122 65 M108 40 L118 44 116 49 M140 44 L151 39 148 45", FIRE)
    p.solid("M111 47 L121 49 123 67 M138 47 L147 45 138 64", BONE)
    p.line("M128 60 Q151 72 155 89 L164 94 M155 89 L153 102", 3, RED)
    p.line("M135 199 Q115 222 121 231", 3, FIRE)


SHEET = [
    ("Tausendfüßler", 940, centipede), ("Kathedralsturz", 910, spire), ("Tauchertod", 965, fathoms),
    ("Klagegeist", 895, banshee), ("Giftbiss", 870, viper),
]
