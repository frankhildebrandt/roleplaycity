"""Gothic club and punk stage pieces in red, silver, electric blue and purple."""

from atelier.seam import finish_band
from riot import B, K, R, W, Y, patch

V, GRAPE, SILVER = "#8437a3", "#491d64", "#aaafc9"


def bite(p):
    p.line("M75 143 L75 210 M94 163 L94 180 M166 162 L166 198", 11, K)
    p.line("M75 144 L75 210 M166 163 L166 198", 4, R)
    p.dot(75, 224, 6, R)
    patch(p, "M14 99 Q54 92 77 57 Q97 32 128 53 Q159 32 179 57 Q202 92 242 99 "
          "Q212 110 169 161 Q128 194 82 160 Q45 115 14 99", R, 7)
    p.solid("M31 100 Q85 89 128 81 Q171 89 225 100 C174 102 171 170 128 150 "
            "C85 170 83 105 31 100", K)
    for q in p.sides():
        q.solid("M89 118 Q109 126 116 144 L99 147 M53 99 L128 86 128 112 Q95 115 53 99", W)
        patch(q, "M73 94 L99 89 86 153", W, 4)
        q.line("M128 85 L128 114 M107 84 L105 110", 3, K)
        q.line("M67 82 L86 65 M97 60 L104 61 M98 154 L117 162", 4, W)


def boot(p):
    p = p.at(124, 128, -13)
    patch(p, "M-85 -105 L13 -105 20 -53 37 -60 40 -32 23 -20 36 13 83 35 Q116 42 100 79 "
          "L-89 76 -86 32 -75 14", GRAPE)
    p.solid("M-77 -98 L-55 -95 -52 5 -33 25 -64 20 -58 47 -80 45 M29 23 L61 37 41 52 -26 46", V)
    patch(p, "M-85 -85 L28 -86 25 -63 -83 -63 M-79 -12 L24 -18 31 5 -83 12", K, 4)
    for y in (-83, -10):
        q = p.at(-55, y)
        patch(q, "M0 0 L28 0 28 17 0 17", SILVER, 4)
        q.line("M6 9 L22 9", 5, K)
    for i in range(5):
        q = p.at(3+i*5, -53+14*i, -14)
        q.line("M-13 0 L18 0", 11, K)
        q.line("M-10 0 L16 0", 4, R)
    patch(p, "M-92 59 L104 64 104 84 78 92 -8 91 -26 79 -46 79 -46 93 -94 93", K)
    p.line("M-81 67 L96 72 M60 39 Q85 39 91 52", 4, SILVER)
    for x in (-76, -62, -5, 12, 29, 46, 63, 80):
        p.line(f"M{x} 83 L{x} 96", 5, 0)
    p.spark(-23, 30, 18, R)


def microphone(p):
    """Loop the lead under an old ribbed stage microphone."""
    p.line("M101 196 C-10 242 82 70 40 77 C-5 80 20 175 97 218 Q152 249 216 204", 8, K)
    p.line("M204 211 L221 198", 16, K)
    p.line("M218 200 L235 188", 6, K)
    p = p.at(144, 113, 24)
    patch(p, "M-14 3 L14 3 12 96 -12 96", SILVER, 5)
    patch(p, "M-52 -53 C-52 -116 53 -116 53 -53 L51 7 Q51 47 0 47 Q-51 47 -51 7", SILVER)
    for y, length in ((-72, 26), (-55, 37), (-38, 38), (-21, 38), (-4, 37), (13, 30)):
        p.line(f"M{-length} {y} L{length} {y}", 10, K)
    p.line("M0 -82 L0 33", 10, W)
    p.line("M-65 -3 Q-64 61 0 61 Q64 61 65 -3", 15, K)
    p.line("M-65 -3 Q-64 61 0 61 Q64 61 65 -3", 5, R)
    for x in (-62, 62):
        p.dot(x, -6, 12, K)
        p.dot(x, -6, 5, Y)


def widow(p):
    for i in range(8):
        q = p.at(128, 113, i*45)
        q.line("M0 -36 L0 -100", 3, K)
        for radius in (55, 80, 95):
            q.at(0, 0, scale=radius/100).line("M0 -100 Q22 -59 71 -71", 3.2, K)
        q.dot(0, -100, 4, K)
    p.line("M128 13 L128 64", 5, K)
    for q in p.sides():
        q.line("M122 112 L77 59 51 24 M119 121 L58 94 18 143 M114 129 L58 143 37 205 "
               "M115 135 L79 170 95 235", 7, K)
        q.line("M58 144 L44 182 M81 170 L87 193", 2.5, SILVER)
        q.solid("M128 104 L100 82 123 117", K)
    p.dot(128, 121, 21, K)
    patch(p, "M128 131 C182 130 188 208 128 234 C68 208 74 130 128 131", GRAPE, 8)
    p.solid("M108 152 L149 152 134 178 148 201 128 214 108 201 122 178", R)
    p.line("M101 163 Q99 176 104 183", 4, W)
    for x in (120, 136):
        p.dot(x, 115, 3.6, R)


def coffin(p):
    p = p.at(128, 128, 14)
    patch(p, "M-43 -104 L43 -104 82 -49 44 108 -44 108 -82 -49", K, 6)
    patch(p, "M-34 -94 L34 -94 69 -46 36 96 -36 96 -69 -46", GRAPE, 5)
    p.line("M-34 -94 L34 -94 69 -46 36 96 -36 96 -69 -46 Z", 4, SILVER)
    p.line("M-10 85 C-105 27 68 27 -3 -48", 7, K)
    p.solid("M-20 23 Q-67 3 -90 8 Q-71 53 -20 23 M9 9 Q37 -21 99 -5 Q65 36 9 9 "
            "M-27 79 L-61 71 -40 63 -79 52 -36 53 M-8 36 L39 17 24 33 51 35 -17 50", K)
    p.line("M-70 18 L-43 25 M30 5 L74 0 M-28 42 L9 19", 3, V)
    patch(p, "M-33 -71 Q-4 -99 29 -68 Q59 -73 49 -38 Q36 -4 0 -7 Q-44 -9 -48 -42 "
          "Q-59 -70 -33 -71", R, 5)
    p.solid("M-22 -63 Q-2 -86 28 -55 Q3 -66 -6 -54 Q13 -59 14 -44 Q27 -40 33 -59 "
            "Q30 -29 -9 -37 Q-33 -38 -39 -57 Q-9 -40 4 -46 Q-6 -54 -19 -48 "
            "M-39 -39 Q-1 -16 37 -39 Q7 1 -39 -39", K)
    p.line("M-38 -61 L-33 -56 M-19 -70 Q-4 -78 8 -69", 3, W)
    p.spark(11, 68, 13, W)


def horns(p):
    """Carpal and finger bones make the concert gesture in a studded cuff."""
    def bone(q, length):
        path = f"M0 0 L0 {-length}"
        q.line(path, 20, K)
        q.line(path, 10, W)
        for y in (0, -length):
            q.dot(0, y, 11, K)
            q.dot(0, y, 7, W)
            q.line(f"M-3 {y} L3 {y}", 3, SILVER)

    p = p.at(128, 134, -9)
    for x, y, angle, reach in ((-56, -18, -18, 30), (55, -23, 13, 39)):
        q = p.at(x, y, angle)
        bone(q, reach)
        bone(q.at(0, -reach-18, angle*.3), 24)
    patch(p, "M-68 -22 L68 -22 45 69 -39 73 -75 56", K)
    for x, angle in ((-37, -17), (-14, -3), (10, 4), (32, 18)):
        bone(p.at(x, 57, angle), 54)
    bone(p.at(-16, -2, -8), 38)
    bone(p.at(17, -4, 6), 37)
    bone(p.at(-89, 21, 56), 42)
    bone(p.at(-40, -8, 77), 55)
    patch(p, "M-57 63 L56 63 58 99 -55 99", R)
    for x in (-34, 0, 34):
        patch(p.at(x, 81), "M0 -11 L11 0 0 11 -11 0", W, 4)
    p.spark(-101, -33, 12, V)
    p.spark(94, 24, 13, V)


def bass(p):
    p = p.at(127, 125, 39)
    patch(p, "M-14 -73 L-22 -107 14 -129 22 -105 12 -74 12 55 -12 55", Y, 5)
    patch(p, "M-12 0 C-75 -29 -52 10 -66 23 Q-95 34 -76 86 C-49 140 70 128 63 58 "
          "Q56 28 31 16 Q21 6 36 -7 Q23 -12 12 2", B, 6)
    p.solid("M-29 17 Q-88 48 -46 96 Q-55 56 -16 53 M17 33 Q24 75 4 100 Q75 79 17 33", K)
    p.line("M-14 -71 L14 -71 M-18 17 L18 17 M-17 42 L17 42 M-22 79 L22 79", 9, K)
    for y in range(-65, 1, 13):
        p.line(f"M-11 {y} L11 {y}", 3, K)
    for i, x in enumerate((-8, -3, 3, 8)):
        p.line(f"M{x} -97 L{x} 78", 2, W)
        p.dot(-22+i*12, -105-i*7, 5, K)
    p.dot(-37, 76, 8, W)
    p.dot(-26, 93, 6, K)


def collar(p):
    p.solid("M7 65 L28 65 C98 65 90 83 128 83 C166 83 158 65 228 65 L249 65 249 127 228 127 "
            "C158 127 166 145 128 145 C90 145 98 127 28 127 L7 127", K)
    p.line("M7 75 L28 75 C98 75 90 93 128 93 C166 93 158 75 228 75 L249 75 "
           "M7 117 L28 117 C98 117 90 135 128 135 C166 135 158 117 228 117 L249 117", 3, V)
    for x, y, angle in ((32, 96, 0), (64, 98, 9), (96, 107, 12), (128, 114, 0),
                        (160, 107, -12), (192, 98, -9), (224, 96, 0)):
        t = p.at(x, y, angle)
        patch(t, "M-12 -4 L1 -15 12 -4 0 17", SILVER, 3)
        t.solid("M-8 -3 L8 -3 0 12", W)
        t.line("M0 -10 L0 10", 2, K)
    for x in (93, 163):
        p.line(f"M{x} 134 L{x} 152", 8, K)
    heart = "M128 154 C96 115 56 160 128 207 C200 160 160 115 128 154"
    p.line(heart, 19, K)
    p.line(heart, 9, R)
    p.line("M89 164 Q87 148 105 149 M139 149 L145 146", 3, W)
    finish_band(p)


def porcelain(p):
    """Split the two halves of a theatrical mask at a sharp fault line."""
    patch(p, "M29 40 Q128 3 227 40 L214 129 Q191 220 128 241 Q69 217 42 129", W, 7)
    p.solid("M132 28 Q182 30 223 42 L211 127 Q186 216 130 236 L152 201 131 166 "
            "L145 130 126 86 143 65", K)
    for i, q in enumerate(p.sides()):
        colour = W if i else K
        q.solid("M53 91 Q88 85 115 113 Q73 131 53 91 M53 81 Q67 46 109 79 Q75 68 53 81", colour)
        q.solid("M70 121 Q85 128 87 160 Q68 151 70 121", R)
        q.dot(80, 107, 5, R)
        q.line("M91 181 Q108 189 128 175", 6, R)
    p.solid("M43 40 L86 64 79 48 109 58 75 38 79 53 M111 127 L120 148 105 157 128 162", K)
    p.line("M94 181 Q128 209 162 181", 4, R)
    p.spark(168, 50, 13, V)
    p.spark(187, 63, 7, SILVER)


def bones(p):
    p = p.at(119, 128, -24, .96)
    patch(p, "M-29 -27 L-3 -87 15 -55 43 -76 47 -27", R, 5)
    p.line("M-53 0 L86 0", 11, K)
    p.line("M-50 0 L86 0", 4, W)
    for x in range(-20, 72, 22):
        for sign in (-1, 1):
            q = p.at(x, 0, 0 if sign == 1 else 180, 1-(x+20)*.006, flip=sign<0)
            q.line("M0 0 L24 45", 13, K)
            q.line("M0 0 L24 45", 5, W)
    patch(p, "M73 0 L113 -49 105 0 120 47", B, 5)
    patch(p, "M-112 -10 Q-93 -71 -30 -42 L-35 47 Q-98 59 -115 12 L-80 5", W)
    p.dot(-69, -12, 21, K)
    p.line("M-78 -21 L-60 -3 M-78 -3 L-60 -21", 6, R)
    p.line("M-82 31 L-82 49 M-67 31 L-67 47 M-52 31 L-52 50", 5, K)
    p.spark(-29, -85, 11, K)


SHEET = [
    ("Vampirkuss", bite), ("Schnürstiefel", boot), ("Rampenlicht", microphone), ("Witwennetz", widow),
    ("Rosensarg", coffin), ("Knochenhand", horns), ("Kellerbass", bass), ("Nietenband", collar),
    ("Porzellan", porcelain), ("Grätenpunk", bones),
]
