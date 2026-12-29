"""One performance, a rescue, a fight and a fresh coat at the Sprühwerft."""

from abgrund.ink import ASH, BONE, K, SILVER, cut, hatch, rivet
from schicht.inks import CREAM, HONEY, ICE, NAVY, PLUM, PUNCH, RUST, SEA, VERMILION, stipple


def fern(p):
    """Cut pairs of tapering leaflets along a curved rachis, ending in a fiddlehead."""
    stem = "M98 206 Q17 157 45 58 C54 19 96 24 83 48 Q74 61 66 44"
    p.line(stem, 6, K)
    for i, leaf in enumerate(p.along("M91 200 Q27 151 42 79", 16)):
        scale = 1-abs(3-i)*.075
        leaf.at(0, 0, scale=scale).solid("M-4 0 Q16 -43 34 -30 Q31 -22 22 -17 L25 -16 5 -1 "
                                         "M1 1 Q11 17 20 14 L12 7 16 7 7 0", K)
    p.solid("M45 67 Q4 44 31 16 L34 40 39 34 M61 35 Q67 10 101 14 Q83 31 61 35", K)
    p.dot(70, 43, 5, K)


def mask(p):
    """Use one unbroken cheek line to carry a laugh into a grieving half-mask."""
    fern(p)
    cut(p, "M53 62 Q90 53 131 73 Q164 48 216 55 "
        "C218 154 182 192 137 214 Q67 193 53 62", BONE, 7)
    p.solid("M55 64 Q95 56 131 73 L118 105 132 140 126 148 140 162 133 209 Q63 172 55 64", K)
    p.solid("M136 77 Q171 50 211 59 Q212 119 188 150 L188 135 171 146 "
            "C198 109 197 80 136 77 M150 129 L139 98 133 131 146 140 141 148 156 143", SILVER)
    p.solid("M66 79 Q96 68 117 100 Q93 82 66 79 "
            "M72 106 Q91 79 114 108 Q98 125 72 106 "
            "M79 127 Q98 127 113 117 Q103 130 113 134 "
            "M91 139 Q120 162 141 144 L145 158 Q116 194 91 139", BONE)
    p.solid("M145 99 Q154 69 189 80 Q162 81 145 99 "
            "M143 111 Q183 84 190 118 Q172 104 153 126 "
            "M153 109 L181 102 172 122 156 122 "
            "M131 153 Q168 131 175 164 Q149 152 134 181 L126 169 "
            "M139 191 Q159 168 166 171 Q146 188 139 200", K)
    p.line("M75 106 Q96 101 106 111 M106 157 Q123 166 132 157", 3, K)
    p.line("M144 156 L158 151 M147 116 L163 108", 3, BONE)
    hatch(p, "M202 81 Q198 100 195 113", 6, 11)
    hatch(p, "M104 175 L79 131", 6, 7, BONE)
    cut(p, "M184 121 C181 135 170 142 175 151 C183 163 197 152 191 139", VERMILION, 4)
    p.dot(181, 145, 3.5, BONE)
    p.line("M195 192 L211 190 M188 203 L210 213 M178 212 L187 230", 5, K)
    p.solid("M97 220 Q144 219 153 232 Q113 239 70 220", K)
    stipple(p, "M169 39 Q197 24 222 40 M224 143 Q219 173 198 180", 9, 2.7)
    p.spark(129, 36, 18, K)
    p.spark(227, 108, 13, K)


def crag(p):
    """Frame a moonlit ridge and three spruce silhouettes inside a screwgate."""
    p.dot(157, 83, 27, K)
    p.dot(157, 83, 21, HONEY)
    p.solid("M56 126 L96 88 109 101 130 57 161 108 176 91 202 128 "
            "L172 177 144 205 87 174", K)
    p.solid("M75 116 L95 98 91 113 99 108 94 124 102 117 86 136 "
            "M98 137 L131 69 128 93 138 88 128 109 134 108 106 158 115 131 "
            "M135 82 L161 117 151 114 155 127 139 111 145 112 "
            "M160 131 L177 100 175 116 188 123 172 121 175 128 "
            "M95 176 Q152 134 193 125 L153 198 139 211 118 201", BONE)
    p.solid("M95 143 L106 118 105 132 M138 133 L155 147 126 157 134 144", SILVER)
    for x, y, scale in ((126,189,.5), (141,180,.7), (159,169,.5)):
        tree = p.at(x, y, scale=scale)
        tree.solid("M-4 12 L-3 -8 -19 -5 -8 -25 -15 -21 -5 -39 -10 -37 0 -60 "
                   "L11 -36 5 -39 15 -21 8 -25 18 -5 3 -8 3 12", K)
    p.solid("M91 177 Q131 191 179 158 L158 211 131 224 104 206", K)
    contour = "M51 119 C25 65 139 0 187 35 Q226 62 192 137 L162 202 Q144 242 98 204 L69 166"
    p.line(contour, 29, K)
    p.line(contour, 16, ASH)
    p.line("M46 109 Q42 69 119 34 Q157 17 181 33 M200 102 L190 131 159 200 "
           "M146 215 Q123 223 97 198", 5, BONE)
    p.line("M65 72 Q80 56 103 47 M165 36 Q213 47 196 98 M112 209 L130 211", 3, K)
    gate = p.at(63, 144, -25)
    cut(gate, "M-9 -46 L9 -44 9 44 -10 44", SILVER, 5)
    gate.line("M-4 -39 L-4 36", 4, BONE)
    cut(gate, "M-16 -23 L16 -23 14 26 -16 26", VERMILION, 6)
    gate.solid("M4 -20 L13 -20 11 22 3 22", RUST)
    gate.line("M-10 -16 L-10 19", 4, HONEY)
    for y in range(-13, 23, 8):
        gate.line(f"M-12 {y} L12 {y-2}", 3, K)
    rivet(gate, 0, 37, 7)
    p.line("M29 70 L16 60 M44 54 L29 37 M58 39 L53 22 M205 172 L234 165 M202 186 L225 191", 5, K)
    stipple(p, "M34 180 Q57 223 96 233", 9, 2.5)


def glove(p):
    """Hang a single lace-up glove across the ropes after the last bell."""
    for y in (97, 128, 159):
        cord = f"M20 {y} Q121 {y+42} 235 {y-23}"
        p.line(cord, 12, K)
        p.line(cord, 3.5, CREAM)
    p.solid("M58 84 L13 48 52 57 45 18 77 47 101 14 112 74 "
            "M170 63 L196 21 198 47 236 28 204 72", K)
    p.solid("M69 72 L40 61 63 68 55 37 81 59 M186 59 L216 44 199 63", HONEY)
    q = p.at(123, 123, 22)
    cut(q, "M-40 44 L-53 12 C-74 -23 -76 -69 -37 -88 Q28 -113 57 -68 "
        "Q72 -44 56 -14 C36 5 38 32 37 52", VERMILION, 7)
    q.solid("M-61 -38 Q-44 -63 4 -56 L43 -70 Q64 -52 50 -26 "
            "Q29 -38 17 -19 L5 4 -31 17 -45 11 -41 27 -54 8 "
            "M-32 19 Q14 39 29 1 L35 48 -34 48", RUST)
    q.solid("M-57 -35 Q-18 -51 22 -41 L32 -54 33 -39 Q59 -54 51 -17 "
            "L20 -6 21 15 Q-9 24 -34 14 L3 7 -3 1 Q12 -6 13 -26 Q-3 -38 -57 -35", K)
    q.line("M-51 -56 Q-44 -80 -7 -83 M5 -83 L19 -81 M-43 -27 Q-48 -15 -40 -3", 5, CREAM)
    q.line("M-34 -16 Q-15 -12 0 -18 M-25 -8 L-13 -7", 3, K)
    q.line("M-37 -25 Q-19 -20 -10 -23", 3, VERMILION)
    cut(q, "M27 27 Q14 10 25 -17 C33 -42 62 -51 72 -32 C83 -9 52 4 52 24 "
        "Q51 49 24 53 L-2 42", VERMILION, 6)
    q.solid("M26 -9 C20 15 50 9 66 -10 L55 4 45 34 31 44 20 41 16 22", RUST)
    q.line("M39 -19 Q43 -31 55 -32 M38 12 L31 8", 5, CREAM)
    q.line("M22 9 Q25 25 4 38 M-33 25 L-9 32", 4, K)
    cut(q, "M-47 39 Q3 30 47 42 L42 86 Q-6 101 -46 85", K, 6)
    q.solid("M-39 44 L-19 42 -20 85 -38 81 M17 42 L39 46 37 82 17 86", RUST)
    q.line("M-36 49 L-27 47 -28 67 M24 78 L32 76", 4, VERMILION)
    for y in (45, 59, 73):
        q.line(f"M-12 {y} L11 {y+11} M11 {y} L-12 {y+11}", 4.5, CREAM)
    lace = "M90 197 C59 188 38 232 63 230 C85 229 66 182 34 198 L17 213"
    p.line(lace, 10, K)
    p.line(lace, 3, HONEY)
    p.line("M167 177 L196 181 M156 190 L181 207 M154 211 L159 234", 6, K)


def suckers(p, path, spacing, radius):
    """Keep the ink lip of each suction cup clear of its neighbours."""
    for cup in p.along(path, spacing):
        cup.dot(0, 0, radius+2, K)
        cup.dot(0, 0, radius, CREAM)
        cup.dot(1, 0, radius*.57, PLUM)


def tentacle(p):
    """Loop a paint-stained ninth arm behind the tin, then across its label."""
    cut(p, "M163 164 C209 158 200 102 221 95 Q242 85 240 106 "
        "C223 101 237 155 201 189 L162 215", PLUM, 6)
    p.solid("M189 180 Q219 166 221 115 Q226 148 217 162 L198 184", PUNCH)
    suckers(p, "M208 147 Q209 126 222 107", 14, 5)
    q = p.at(132, 134, 17)
    cut(q, "M-46 -37 Q-47 -67 -20 -73 L-20 -82 18 -82 19 -73 Q48 -66 46 -37", SILVER, 6)
    q.solid("M2 -74 Q18 -65 18 -44 L43 -44 Q41 -64 17 -70 L12 -76", ASH)
    q.line("M-33 -54 Q-29 -64 -13 -67", 5, BONE)
    cut(q, "M-16 -84 L-15 -104 Q-1 -108 15 -104 L16 -82", ICE, 5)
    q.dot(-8, -94, 6, K)
    cut(q, "M-46 -45 Q0 -53 46 -45 L46 71 Q4 85 -46 78", SEA, 6)
    q.solid("M-38 -43 L-23 -45 -23 76 -39 72 M-18 -44 L-11 -44 -12 74 -19 72", ICE)
    q.solid("M22 -44 L42 -43 43 70 21 74", NAVY)
    for y in (-45, 76):
        cut(q, f"M-49 {y-5} Q0 {y+1} 49 {y-5} L49 {y+5} Q2 {y+13} -49 {y+5}", SILVER, 5)
    q.solid("M-29 -24 L16 -32 2 -15 34 -20 1 4 7 -7 -20 2 -10 -12 -32 -8", K)
    p.solid("M147 40 L44 16 71 33 18 38 56 50 29 74 105 53 89 47", K)
    p.solid("M130 40 L63 28 86 39 39 40 77 46 60 58 99 46 89 41", PUNCH)
    for x, y, r in ((26,22,6), (19,64,5), (68,72,5), (80,63,3), (105,23,4), (121,29,2.5), (84,85,5)):
        p.dot(x, y, r, K)
    cut(p, "M200 177 Q221 209 199 235 Q175 196 116 190 "
        "C7 183 -1 90 55 87 C97 86 87 129 63 125 Q78 106 54 108 "
        "C26 121 69 151 121 144 Q189 138 200 177", PUNCH, 7)
    p.solid("M29 115 Q31 179 126 170 Q194 169 201 222 Q183 194 127 186 Q29 179 29 115 "
            "M50 98 Q73 89 80 110 Q70 97 50 100", PLUM)
    p.line("M94 155 Q144 148 170 160 M37 110 Q39 100 48 97 M175 164 L185 172", 5, "#ffb8ce")
    suckers(p, "M195 208 C156 166 92 197 49 154", 20, 8)
    suckers(p, "M41 145 Q28 122 42 110", 13, 5)
    p.dot(52, 104, 3.5, CREAM)
    p.line("M203 51 L216 27 M213 63 L235 51 M42 183 L21 189 M48 196 L33 215", 5, K)


SHEET = [
    ("Doppelrolle", 162, mask), ("Gratfänger", 126, crag),
    ("Nach dem Gong", 104, glove), ("Neunter Arm", 248, tentacle),
]
