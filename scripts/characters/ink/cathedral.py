"""Gothic tracery, gold leaf and stained glass."""

from riot import K, W, Y, patch

V, P, B = "#612199", "#ce275d", "#24b9ac"


def glass(p):
    p.ring(128, 128, 97, 8, K)
    for i in range(12):
        q = p.at(128, 128, i*30)
        patch(q, "M0 -94 Q32 -69 0 -21 Q-32 -69 0 -94", (P, V, B)[i%3], 4)
        q.spark(0, -66, 9, W)
        q.dot(27, -98, 6, K)
    p.dot(128, 128, 24, K)
    p.spark(128, 128, 16, Y)


def arch(p):
    patch(p, "M45 218 L45 120 Q45 57 128 16 Q211 57 211 120 L211 218", V)
    for q in p.sides():
        patch(q, "M62 205 L62 140 Q62 109 92 94 Q122 109 122 140 L122 205", B)
        q.line("M92 96 L92 203 M62 156 L120 156", 5, K)
        q.spark(92, 149, 15, W)
    p.ring(128, 75, 29, 8, K)
    p.spark(128, 75, 19, Y)
    p.line("M31 226 L225 226", 7, K)


def bat(p):
    p.dot(128, 122, 76, P)
    p.ring(128, 122, 88, 3, K)
    for q in p.sides():
        q.solid("M129 117 Q56 36 15 71 Q41 92 17 158 Q53 126 63 181 Q93 161 129 214", K)
        q.line("M31 80 Q57 73 107 128 Q58 103 58 154", 4, V)
        q.solid("M128 144 L103 88 128 105", K)
        q.dot(119, 121, 3, Y)


def light(p):
    for x, h in ((70, 31), (186, 31), (128, 0)):
        q = p.at(x, 15+h)
        patch(q, "M-14 55 L14 55 14 125 -14 125", W, 4)
        patch(q, "M0 0 C-35 42 -4 57 10 39 Q20 25 0 0", Y, 4)
        q.line("M0 29 L0 54", 3, P)
        q.line("M-24 115 L24 115 M0 116 L0 130", 10, K)
    p.line("M69 168 Q126 202 186 168 M128 137 L128 222 M87 225 L169 225", 12, K)
    p.spark(128, 184, 12, P)


def stone(p):
    for q in p.sides():
        q.solid("M130 218 L25 222 62 205 44 176 84 190 96 152", K)
    patch(p, "M73 205 L73 92 Q128 -21 183 92 L183 205", V, 9)
    p.line("M128 76 L128 172 M96 111 L160 111", 13, K)
    p.line("M128 76 L128 172 M96 111 L160 111", 3, Y)
    p.spark(53, 56, 20, P)
    p.spark(193, 38, 11, B)


def tower(p):
    p.dot(128, 115, 93, V)
    p.dot(153, 94, 68, P)
    for x, y in ((76, 80), (183, 80), (128, 24)):
        q = p.at(x, y)
        q.solid("M-26 135 L-26 77 -35 77 0 0 35 77 26 77 26 135", K)
        q.solid("M-10 118 L-10 89 0 77 10 89 10 118", Y)
        q.line("M0 79 L0 120", 3, K)
    p.solid("M94 221 L94 166 128 128 162 166 162 221", K)
    p.spark(128, 176, 21, B)


def thorns(p):
    p.solid("M128 214 C-40 106 84 5 128 100 C174 5 296 106 128 214", P)
    for q in p.sides():
        path = "M126 228 C-19 143 7 28 120 50"
        q.line(path, 8, K)
        for t in q.along(path, 23):
            t.solid("M-9 0 L18 -19 6 0 17 13", K)
        q.line("M80 107 Q88 84 104 100", 5, W)
    p.spark(128, 40, 22, Y)


def raven(p):
    p.dot(147, 108, 91, P)
    p.solid("M12 111 Q33 75 84 80 C155 8 220 65 206 130 L229 216 184 181 190 232 137 195 104 229 104 191 60 201 95 135 78 111", K)
    p.line("M29 103 Q73 89 102 111 M88 84 Q129 36 179 71", 4, B)
    p.dot(117, 92, 10, Y)
    p.dot(119, 89, 5, K)
    for x in (94, 114, 134, 154, 174):
        p.at(x, 130).solid("M0 0 L7 51 19 9 10 25", V)


SHEET = [("Bleiglas", glass), ("Spitzbogen", arch), ("Vesper", bat), ("Totenlicht", light),
         ("Ruheplatz", stone), ("Nachttürme", tower), ("Dornenkranz", thorns), ("Kolkrabe", raven)]
