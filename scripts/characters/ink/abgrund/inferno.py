"""Furnaces, ruined towers and creatures spanning both shoulder blades."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, MINT, OIL, PINK, RED, SILVER, TEAL, VIOLET, cut, hatch, rivet


def boiler(p):
    """Expose a cast-iron firebox between bands of steel ribs."""
    for q in p.sides():
        q.solid("M129 29 L92 45 78 21 29 38 38 89 47 81 53 131 78 123 75 182 "
                "L99 214 103 184 129 244", K)
        cut(q, "M31 40 L82 26 97 60 79 75 50 89", ASH)
        q.line("M38 43 L80 31 M43 51 L81 41 M50 76 L81 57", 4, K)
        rivet(q, 55, 60, 10)
        q.line("M75 91 L75 149 100 191 M89 71 L104 38", 7, RED)
        q.line("M82 97 L83 144 98 169", 3, GOLD)
        for i in range(4):
            t = q.at(46+i*7, 86+i*23, -10-i*7, 1-.08*i)
            cut(t, "M0 0 L31 -7 68 20 57 42 23 13 3 19", CHAR)
            t.solid("M6 4 L30 -3 59 20 27 6", SILVER)
            rivet(t, 12, 9)
    p.solid("M103 54 L111 13 145 13 153 54 146 159 128 220 107 164", K)
    for i in range(5):
        p.line(f"M118 {21+8*i} L138 {21+8*i}", 4, ASH)
    for r, ink in ((59, K), (54, ASH), (48, K), (40, RED)):
        p.dot(128, 110, r, ink)
    for i in range(12):
        rivet(p.at(128, 110, i*30), 0, -51, 4)
    p.solid("M106 137 Q88 122 105 85 Q109 101 117 107 Q112 84 138 73 Q129 95 150 102 "
            "L154 90 Q178 135 137 148", FIRE)
    p.solid("M119 143 Q106 134 122 108 L129 120 135 99 Q156 133 134 144", GOLD)
    for i in (-2, -1, 0, 1, 2):
        p.at(128+15*i, 110).line("M0 -43 L0 43", 4, K)
    p.solid("M116 176 L128 187 140 176 128 224", RED)


def oracle(p):
    """A watcher in a black sun held by two long, jointed hands."""
    for i in range(20):
        q = p.at(128, 105, i*18, 1 if i%2 else .86)
        q.solid("M-7 -57 L0 -95 7 -57", K)
    p.dot(128, 105, 71, K)
    p.ring(128, 105, 64, 3, BONE)
    p.solid("M67 102 Q127 37 189 103 Q128 166 67 102", BONE)
    p.dot(128, 102, 32, K)
    p.ring(128, 102, 25, 8, ASH)
    for i in range(32):
        p.at(128, 102, i*11.25).line(f"M0 16 L0 {22+i%5}", 2, BONE)
    p.dot(117, 92, 6, BONE)
    p.solid("M74 111 Q134 152 183 111 L159 140 144 159 128 148 111 164", K)
    for q in p.sides():
        q.solid("M129 196 L115 238 78 209 48 164 25 86 44 43 57 38 51 84 69 143 96 162 "
                "L84 130 102 139", K)
        for i in range(3):
            t = q.at(30+i*12, 92+i*31, -8-13*i, 1-i*.15)
            cut(t, "M-3 -8 L15 -46 25 -57 21 -20 12 0 16 31 44 67 15 50 4 29", ASH)
            t.line("M7 -6 L15 -28 M10 23 L12 31 27 46", 3, BONE)
            t.solid("M10 -28 L25 -58 23 -34 M1 5 L13 -5 11 8", K)
        cut(q, "M78 144 Q117 137 121 196 L117 222 80 192 55 161 65 144 98 179", CHAR)
        q.line("M78 166 L111 197 99 161", 4, BONE)
        q.solid("M109 139 Q132 154 113 165 Q103 160 109 139", BONE)
        q.line("M78 195 L97 214 M53 193 L68 205", 3, K)
    p.solid("M128 162 L140 200 128 239 116 200", K)
    p.solid("M128 183 L133 200 128 215 123 200", BONE)


def fiend(p):
    """Tusks stand in front of the mouth while horns trail behind the brow."""
    for q in p.sides():
        q.solid("M129 65 L87 37 93 66 Q43 54 43 14 Q18 61 47 96 L27 82 34 119 58 146 "
                "L29 155 59 182 54 198 88 196 85 213 129 244", K)
        q.solid("M41 34 Q45 65 82 71 L61 103 Q31 81 41 34", GOLD)
        q.solid("M49 66 L69 81 59 86 65 94 M37 96 L59 114 54 132", FIRE)
        q.solid("M129 81 L100 56 105 89 49 73 70 111 61 140 79 163 97 206 129 229", RED)
        q.solid("M123 129 Q86 78 57 87 Q67 102 76 129 L100 135 76 144 112 157 "
                "L96 161 128 176 129 147", K)
        q.solid("M78 109 L109 122 Q86 138 78 109", GOLD)
        q.dot(94, 121, 4, K)
        q.line("M67 84 L97 96 117 116 M108 74 L123 94 M87 145 L109 149", 4, FIRE)
        q.solid("M54 157 L84 178 62 173 72 186 M89 202 L122 232 106 209", FIRE)
    p.solid("M128 101 L139 141 128 148 117 141 M106 207 L113 194 143 194 149 207 128 217", K)
    p.solid("M77 164 Q128 143 179 164 L155 201 104 201", K)
    for q in p.sides():
        cut(q, "M94 193 Q63 168 75 138 Q85 163 109 167", BONE, 4)
        q.solid("M103 190 L85 168 98 171 M106 163 L122 160 117 175 M107 197 L116 180 121 198", GOLD)
    p.line("M124 164 L132 164 M124 192 L132 192", 5, BONE)
    p.solid("M128 51 L141 73 128 92 115 73", K)
    p.solid("M128 65 L132 74 128 83 124 74", GOLD)


def king(p):
    """Set a corroded crown above a jaw disappearing into a ruined city."""
    p.solid("M35 69 Q122 21 221 66 L193 79 211 140 182 122 193 186 159 174 158 215 "
            "L126 242 99 212 76 219 82 157 39 187 52 117 30 134", K)
    cut(p, "M52 56 L93 77 84 27 113 60 128 12 144 56 173 26 164 75 209 43 "
        "L181 109 75 106", TEAL, 6)
    p.solid("M78 77 L102 91 93 51 123 91 119 58 129 35 134 85 162 44 147 91 185 70 "
            "L173 94 82 93", OIL)
    p.line("M73 87 Q124 104 183 87", 5, MINT)
    cut(p, "M75 100 L117 92 178 101 176 138 155 145 144 181 116 189 93 168 90 140", SILVER)
    for q in p.sides():
        q.solid("M78 106 L120 107 116 129 98 135 84 126 M84 136 L99 139 108 154 88 145", K)
        q.line("M94 114 L113 117", 4, MINT)
        q.line("M84 109 L108 105 M79 98 L112 96", 3, ASH)
        q.solid("M49 168 L55 105 66 137 73 113 94 187 82 160 79 201 67 173 64 154", TEAL)
        q.line("M62 145 L63 154 M72 155 L74 172", 3, MINT)
    p.solid("M128 118 L139 144 127 138 116 146 M84 153 L161 163 145 184 104 192", K)
    hatch(p, "M105 150 Q125 160 150 151", 6, 21)
    for x, y in ((98, 183), (155, 175), (128, 161)):
        q = p.at(x, y)
        q.solid("M-10 23 L-10 0 0 -19 10 0 10 23", OIL)
        q.line("M-3 3 L-3 18 M4 3 L4 14", 3, MINT)
    p.line("M116 191 L126 222 141 194", 4, TEAL)


def fall(p):
    """A small falling figure against a vortex of long loose feathers."""
    p.ring(128, 114, 77, 4, K)
    p.dot(128, 114, 65, VIOLET)
    p.dot(128, 118, 47, PINK)
    for q in p.sides():
        q.solid("M129 145 C74 44 40 77 33 12 Q6 85 51 156 L32 139 Q39 187 103 224 "
                "L84 188 126 245", K)
        for i in range(6):
            t = q.at(52+8*i, 92+i*20, -32+i*3, 1-i*.073)
            t.solid("M0 0 Q-29 -29 -1 -72 Q-9 -32 4 -27 L-2 -39 7 -31 9 -51 Q17 -18 0 0", ASH)
            t.solid("M-6 -36 L0 -2 -1 -41 5 -19 0 -8", BONE)
        q.solid("M72 191 L98 199 118 224 112 205 124 220 L112 190 96 174", VIOLET)
        q.line("M57 170 L78 193 M90 154 L88 126", 2.8, BONE)
    p.solid("M61 94 L102 118 92 76 124 48 161 66 153 94 195 79 175 148 145 162 "
            "L129 198 116 171 76 153", PINK)
    p.solid("M76 111 L119 136 153 129 181 97 173 132 140 186 112 173", BONE)
    p.solid("M114 96 L105 65 108 34 99 26 101 18 115 22 118 63 126 80 "
            "L136 60 158 47 163 34 170 36 168 54 144 72 138 100 "
            "Q134 111 142 126 L151 120 161 105 158 95 164 90 170 102 "
            "L167 115 146 141 134 144 134 154 121 154 121 144 "
            "L105 141 87 121 82 123 77 107 84 103 91 113 108 128 115 128 "
            "Q120 111 114 96", K)
    p.dot(127, 158, 12, K)
    p.solid("M116 154 L123 177 127 168 133 176 138 159 M147 162 L169 144 154 170", K)
    p.line("M115 136 L135 139 M124 115 L121 101 M135 83 L139 71", 3, ASH)
    p.line("M118 96 L136 96 M109 34 L116 35 M153 51 L158 57", 2.5, BONE)
    p.solid("M128 183 L135 214 128 238 121 213", K)


SHEET = [
    ("Kernschmelze", 535, boiler), ("Das Orakel", 545, oracle), ("Höllenschlund", 565, fiend),
    ("Salzkönig", 560, king), ("Sturzflug", 520, fall),
]
