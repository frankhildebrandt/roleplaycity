"""Tools remembered by their burn marks, scratches and oil stains."""

from abgrund.ink import ASH, BONE, CHAR, K, SILVER, cut, hatch, rivet
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def ignition(p):
    """Twist the ignition lead round the ceramic and break it into a fork of sparks."""
    p.line("M162 52 C190 55 203 116 142 122 Q60 132 64 169 Q67 192 98 180", 16, K)
    p.line("M162 52 C190 55 203 116 142 122 Q60 132 64 169 Q67 192 98 180", 7, VERMILION)
    q = p.at(127, 114, 18)
    cut(q, "M-9 -102 L9 -102 12 -92 8 -84 8 -75 15 -72 15 -11 23 0 "
        "L17 71 8 71 7 80 -7 80 -9 71 -16 71 -23 -1 -15 -10 -15 -74 -7 -76 -7 -86 -12 -92", BONE, 5)
    q.solid("M-12 -79 L12 -79 12 -98 5 -86 -11 -91 M1 -72 L14 -72 16 -18 -7 -10 "
            "M-16 32 L19 22 17 70 -14 70", ASH)
    for y in range(-65, -22, 10):
        q.line(f"M-16 {y} L16 {y}", 9, K)
        q.line(f"M-12 {y-2} L2 {y-2}", 3, BONE)
    cut(q, "M-29 -11 L-15 -16 11 -16 26 -11 26 15 36 20 36 26 -36 26 -36 20 -29 14", CHAR, 5)
    q.solid("M-13 -13 L8 -13 8 11 -13 11 M-31 20 L12 18 2 23 -31 23", SILVER)
    q.solid("M-10 -12 L-3 -12 -6 9 -10 8 M17 -10 L22 -9 22 11 17 11", BONE)
    for y in range(35, 69, 8):
        q.line(f"M-20 {y} L20 {y-6}", 5, K)
        q.line(f"M-15 {y-1} L-7 {y-2}", 2, BONE)
    q.line("M18 65 L18 84 7 88", 6, K)
    q.solid("M-2 82 L1 101 -12 96 -9 132 -28 86 -14 91 -21 71 "
            "M-34 61 L-81 89 -68 71 -83 73 -48 60 -54 69 M43 37 L73 10 69 25 88 12 70 48 68 35", K)
    q.solid("M-8 92 L-14 102 -12 114 -22 91 M-47 64 L-68 80 -57 66 M52 36 L68 20 61 34", HONEY)
    q.spark(-51, -60, 16, K)
    q.spark(41, 79, 11, K)
    q.line("M-48 -27 L-64 -44 M40 -21 L54 -32 M40 -13 L66 -16", 4, K)


def vice(p):
    """Hold a wild poppy between the jaws of a scarred iron bench vice."""
    p.line("M127 139 Q123 101 147 56", 6, K)
    p.solid("M131 110 Q81 105 74 75 Q110 72 131 110 M138 89 Q171 40 200 65 Q178 88 138 89", K)
    p.line("M90 84 L117 99 M152 80 L181 68", 3, BONE)
    for degree in range(0, 360, 72):
        q = p.at(141, 49, degree-21)
        cut(q, "M-7 2 C-33 -19 -20 -39 -7 -35 Q4 -46 15 -32 Q26 -16 6 1", VERMILION, 3.5)
        q.solid("M-7 -4 L-11 -24 -2 -12 6 -26 5 -6", RUST)
        q.line("M-15 -24 Q-14 -32 -8 -31", 2, CREAM)
    p.dot(141, 49, 12, K)
    stipple(p, "M129 47 C130 29 159 32 156 53 Q149 67 132 57", 5, 2, HONEY)
    cut(p, "M39 116 L124 116 124 141 88 147 96 161 141 161 153 142 131 135 "
        "L131 111 195 111 192 128 238 128 217 146 197 148 Q196 179 161 190 "
        "L168 202 186 207 186 221 78 221 78 209 101 201 104 189 62 183 49 143 39 138", ASH, 5)
    p.solid("M41 128 L123 128 123 140 87 148 95 161 153 160 167 145 160 135 132 130 133 121 "
            "L192 122 190 135 208 136 180 143 169 178 140 192 161 201 105 201 114 186 71 175 61 141 "
            "M79 216 L184 211 184 220 79 220", K)
    p.line("M67 136 L71 160 84 166 M112 174 L141 174 M171 151 L166 166 "
           "M48 120 L111 120 M144 115 L184 115 M101 207 L150 207", 4, BONE)
    hatch(p, "M98 171 L149 171 M47 120 L110 120 M153 115 L189 115", 6, 8, SILVER)
    p.line("M23 170 L80 170", 13, K)
    p.line("M36 129 L26 227", 9, K)
    p.line("M34 140 L27 219", 3, BONE)
    for x, y, r in ((26, 227, 9), (36, 129, 9), (32, 170, 15), (114, 211, 5), (154, 211, 5)):
        rivet(p, x, y, r)
    p.solid("M202 81 L228 58 209 90 M205 99 L233 87 226 100 M66 52 L41 33 47 52 27 50 58 69 52 55", K)


def oil(p):
    """Reserve bare skin for the finger loop, the dent and the reflected light."""
    q = p.at(127, 125, -17)
    q.line("M-24 -6 C-96 -55 -139 47 -53 49", 21, K)
    q.line("M-24 -6 C-96 -55 -139 47 -53 49", 6, 0)
    q.solid("M-70 84 Q-75 24 -35 -3 L-26 -21 -12 -21 -12 -53 -24 -53 -24 -66 26 -66 "
            "L26 -53 13 -53 13 -21 32 -21 34 -5 46 7 97 -49 126 -40 129 -25 99 -31 "
            "L66 41 73 83 Q6 112 -70 84", K)
    q.solid("M-49 57 Q-46 14 -21 6 L-31 57 M-17 57 L-13 25 -9 33 -3 2 2 57 "
            "M44 21 L96 -40 70 2 57 11 53 24 M-17 -63 L10 -63 15 -59 -17 -59", 0)
    q.line("M-59 80 Q2 99 62 80 M-39 64 Q4 73 51 59 M-21 -12 L18 -12", 4, 0)
    q.solid("M12 30 L43 1 36 31 23 25 M15 54 L24 33 36 41", 0)
    hatch(q, "M-50 72 Q-24 79 9 80", 6, 7, SILVER)
    p.solid("M237 71 C236 86 209 103 225 115 C246 125 245 106 237 71", K)
    p.line("M227 104 L230 95", 3, BONE)
    p.dot(231, 130, 5, K)
    p.line("M51 79 L40 55 M64 72 L64 47 M35 88 L19 78", 5, K)


def arc(p):
    """Reflected heat blooms in the viewing slot of a tilted welding shield."""
    for q in p.sides():
        q.solid("M121 177 L50 239 70 205 14 216 75 174 38 183 17 173 79 152 "
                "M56 77 L14 61 29 81 15 90 60 105", K)
        q.solid("M74 182 L39 207 72 197 64 218 101 179 M50 168 L89 151 76 169", VERMILION)
        q.line("M74 227 L104 199 M42 128 L15 116 M34 154 L18 159", 4, K)
        q.dot(24, 132, 4, K)
        q.dot(96, 233, 4, K)
    q = p.at(129, 119, -12)
    cut(q, "M-78 -30 Q-82 -94 -22 -100 Q50 -103 68 -64 L82 -29 61 48 23 88 -33 84 -67 34", NAVY, 8)
    q.solid("M-63 -56 Q-39 -111 39 -80 L-9 -80 -34 -63 M-68 12 L-44 35 -17 71 -32 70 "
            "M61 1 L42 39 19 75 -7 73 26 47", SEA)
    q.line("M-43 -80 Q-5 -103 39 -79 M-53 34 L-39 56 M36 62 L50 43", 3, FOAM)
    cut(q, "M-63 -58 L65 -48 55 19 -57 12", ASH, 6)
    cut(q, "M-53 -47 L53 -39 46 8 -47 1", SEA, 6)
    q.solid("M-49 -43 L5 -39 -33 -1 -44 -2 M17 -37 L28 -37 -11 1 -21 0", FOAM)
    q.solid("M27 -35 L48 -34 44 5 5 3", NAVY)
    q.spark(16, -12, 21, CREAM)
    for x, y in ((-75, -16), (74, -7)):
        rivet(q, x, y, 13)
    for y in (28, 38, 48):
        q.line(f"M-20 {y} L22 {y+3}", 6, K)
        q.line(f"M-16 {y-3} L9 {y-1}", 2, HONEY)
    p.spark(185, 164, 26, HONEY)
    p.spark(52, 33, 13, K)


SHEET = [
    ("Zündfunke", 162, ignition), ("Eiserner Mohn", 158, vice), ("Öldurst", 76, oil), ("Lichtbogen", 123, arc),
]
