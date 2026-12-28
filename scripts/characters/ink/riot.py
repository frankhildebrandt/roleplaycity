"""Punk flash in scarlet, cyan and safety yellow."""

K, R, B, Y, W = "#100e1b", "#ed214d", "#15bfcd", "#ffc243", "#f7eadd"


def patch(p, path, colour, width=6):
    p.solid(path, colour)
    p.line(path + " Z", width, K)


def pin(p):
    p = p.at(128, 128, 35)
    p.solid("M-91 -20 L-17 -35 10 -99 35 -27 94 -16 38 19 53 89 0 42 -54 88 -40 17", R)
    for w, c in ((17, K), (8, W)):
        p.line("M-25 -78 L-17 72 C-51 108 49 116 19 71 L25 -52", w, c)
    patch(p, "M-34 -40 Q-51 -103 3 -106 Q47 -107 30 -47 L10 -64 -10 -54 -14 -31", B)
    p.line("M-32 -68 Q-26 -97 4 -95", 4, W)
    p.line("M-21 -48 L-16 67", 2, K)


def skull(p):
    patch(p, "M64 100 L32 64 79 74 68 27 107 51 130 14 145 51 193 28 178 63 223 65 185 104", R)
    patch(p, "M76 171 C-2 118 65 69 126 71 C215 67 229 144 178 170 L165 176 158 214 94 214 87 176", W)
    for q in p.sides():
        q.solid("M55 121 L106 132 Q130 164 83 165 Q61 163 55 121", K)
        q.line("M75 132 L98 151 M96 133 L77 153", 5, B)
        q.line("M108 194 L108 212", 5, K)
    p.solid("M128 153 L114 179 128 175 142 179", K)
    p.line("M128 191 L128 213", 5, K)


def cassette(p):
    p = p.at(128, 128, -12)
    p.line("M-77 -51 C-80 -127 90 -109 36 -72 C-8 -41 -10 -136 62 -80 L86 -52", 6, K)
    patch(p, "M-101 -54 L101 -54 101 74 -101 74", R)
    patch(p, "M-86 -36 L86 -36 86 31 -86 31", W)
    p.line("M-85 18 L86 18", 13, B)
    for x in (-48, 48):
        p.dot(x, -1, 23, K)
        p.ring(x, -1, 12, 6, Y)
    patch(p, "M-69 72 L-54 44 54 44 69 72", K)
    p.line("M-30 58 L30 58", 6, W)


def bolt(p):
    for radius, colour in ((83, K), (70, B), (59, K)):
        p.dot(128, 128, radius, colour)
    patch(p, "M127 20 L201 20 141 98 184 96 65 235 104 141 63 143", Y, 8)
    p.solid("M132 28 L176 27 98 117", W)
    p.spark(37, 58, 15, R)
    p.spark(209, 195, 21, R)


def revolt(p):
    p.ring(130, 123, 80, 14, K)
    p.ring(121, 119, 89, 4, R)
    p.solid("M29 211 L127 16 214 232 186 203 123 61 48 216", K)
    p.solid("M12 158 L244 99 216 122 22 169", R)
    for x, y in ((28, 72), (208, 63), (58, 233), (203, 40), (178, 221)):
        p.dot(x, y, 5, K)


def links(p):
    for q in (p.at(128, 128, 38), p.at(128, 128, 218)):
        for w, c in ((27, K), (14, B), (4, W)):
            q.line("M-26 -31 L-26 -68 C-26 -110 26 -110 26 -66 L26 -30", w, c)
        q.solid("M43 -13 L95 -40 75 -14 105 3 48 11 67 0", R)
    p.spark(128, 128, 23, Y)


def crest(p):
    patch(p, "M22 69 L128 24 233 69 207 167 128 231 49 167", K)
    p.line("M35 76 L128 36 221 76 196 161 128 217 60 161 Z", 4, Y)
    for q in p.sides():
        patch(q, "M121 138 L71 66 66 99 51 107 87 135 73 143 118 159", B, 3)
    patch(p, "M128 60 L141 100 177 102 149 126 161 165 128 144 95 165 107 126 79 102 115 100", R, 3)
    p.spark(128, 183, 11, W)


def stitches(p):
    patch(p, "M127 82 C55 -29 -60 108 127 220 C317 106 198 -26 127 82", R, 9)
    p.line("M127 81 L106 116 145 134 125 164 137 206", 7, K)
    for x, y in ((114, 100), (125, 125), (132, 154), (131, 182)):
        p.at(x, y, -16).line("M-13 0 L13 0", 5, W)
    p.line("M53 88 Q62 55 90 70", 8, W)


SHEET = [("Sicherheitsnadel", pin), ("Irokese", skull), ("Demotape", cassette), ("Stromstoß", bolt),
         ("Aufruhr", revolt), ("Kettenbruch", links), ("Clubwappen", crest), ("Flickherz", stitches)]
