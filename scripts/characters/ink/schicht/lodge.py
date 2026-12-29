"""Showpieces from the private rooms above the club."""

from abgrund.ink import ASH, BONE, CHAR, K, SILVER, cut, hatch
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def garnet(p):
    """Set a faceted garnet inside a thick gold bezel in local coordinates."""
    cut(p, "M-20 -18 L-11 -28 12 -28 21 -17 20 17 10 27 -11 27 -21 16", HONEY, 4)
    cut(p, "M-14 -14 L-8 -22 9 -22 15 -14 14 14 7 21 -8 21 -15 13", RUST, 3)
    p.solid("M-12 -13 L-7 -20 9 -20 5 -10 -6 -9 -12 11 M6 9 L13 -5 12 13 6 19 -8 19", VERMILION)
    p.solid("M-12 -13 L-7 -20 4 -20 -6 -15 -10 -2 M8 12 L13 3 12 13", CREAM)


def panther(p):
    """Carve the mask from one black mass, leaving gold fangs between the whisker pads."""
    for q in p.sides():
        q.solid("M128 46 Q111 27 77 48 Q37 5 21 29 Q5 53 42 95 L29 115 42 111 "
                "L22 153 38 145 Q39 172 64 169 L58 185 79 181 Q96 213 128 225", K)
        q.solid("M64 49 Q25 16 28 51 Q34 69 44 77 L40 54 62 68 45 45 "
                "M44 120 Q53 79 94 61 L64 84 78 82 M96 45 L108 44 95 59 113 51 115 73", NAVY)
        q.line("M29 40 Q36 24 61 47 M51 118 L62 105 M62 75 L80 60", 3, ASH)
        q.solid("M57 82 Q87 78 114 109 Q78 122 57 82", SEA)
        q.solid("M66 88 L100 102 Q75 108 66 88", FOAM)
        q.solid("M76 90 L89 93 86 104", K)
        q.dot(80, 95, 2.8, BONE)
        q.solid("M49 73 Q81 59 112 95 L80 78 M55 105 L80 118 68 120 48 137 "
                "M104 116 L97 131 75 133 M107 70 L116 78 122 108", CHAR)
        q.line("M71 69 Q98 74 111 92 M109 104 L115 109", 2.5, HONEY)
        q.solid("M79 142 C80 126 116 127 125 147 Q106 170 76 161 L86 155 66 157 79 148", ASH)
        q.solid("M81 148 Q85 128 116 143 Q106 155 80 155", SILVER)
        q.solid("M86 163 L108 161 Q106 185 99 193 Q88 177 86 163", HONEY)
        q.line("M92 165 L98 183", 3, CREAM)
        for x, y in ((88, 143), (100, 146), (94, 151)):
            q.dot(x, y, 2.5, K)
        q.line("M86 146 Q56 127 29 136 M86 152 Q50 147 16 164 M86 158 Q54 168 39 188", 3, K)
        q.line("M72 184 Q85 208 117 214", 11, K)
        stipple(q, "M72 184 Q85 208 117 214", 8, 3.2, HONEY)
    p.solid("M106 119 Q128 113 150 119 L142 135 128 143 114 135", K)
    p.solid("M109 119 Q128 114 147 119 L139 127 128 133 117 126", CHAR)
    p.line("M116 120 L130 119", 3, SILVER)
    p.solid("M108 181 L110 164 129 149 146 166 149 181 Q124 211 108 181", RUST)
    p.solid("M110 180 Q127 165 145 179 Q130 200 110 180", VERMILION)
    p.solid("M116 161 L126 156 122 171 M130 156 L140 161 134 171", BONE)
    garnet(p.at(128, 218, scale=.88))


def throne(p):
    """Build the backrest around deep upholstery buttons and a curling gilded rail."""
    cut(p, "M49 151 L50 73 Q42 47 77 46 Q110 47 128 17 Q146 47 179 46 Q214 47 206 73 "
        "L207 151 182 194 74 194", HONEY, 6)
    cut(p, "M68 142 L64 67 Q106 62 128 44 Q150 62 192 67 L188 142 184 167 72 167", RUST, 6)
    for i in range(-2, 3):
        q = p.at(128+i*23, 100)
        for j in range(3):
            t = q.at(0, -21+j*29-(i%2)*14)
            t.solid("M0 -13 Q1 0 11 -7 Q3 2 11 10 Q0 3 0 14 Q-3 3 -12 10 Q-3 0 -11 -7", "#601729")
            t.line("M-7 -7 L-4 -9 M8 -6 L5 -9", 2, VERMILION)
            t.dot(0, 0, 2.5, HONEY)
    cut(p, "M54 155 Q127 136 202 155 L205 194 Q130 210 51 194", VERMILION, 6)
    p.solid("M59 166 Q111 150 198 162 L198 192 129 194 58 189", RUST)
    p.line("M71 169 Q128 164 187 169", 3, HONEY)
    for q in p.sides():
        cut(q, "M74 191 L61 223 73 234 36 234 43 219 41 156 67 152 "
            "L70 179 128 189 128 205", HONEY, 6)
        q.solid("M47 176 Q53 206 44 229 L60 221 52 214 60 193 57 169 M69 185 L104 195 74 192", RUST)
        q.line("M56 157 L53 182 M80 189 L110 195 M57 119 L57 78", 3, CREAM)
        cut(q, "M27 146 Q35 119 61 117 Q83 112 80 133 L64 156 50 167", RUST, 5)
        q.dot(45, 148, 24, K)
        q.dot(45, 148, 18, HONEY)
        q.line("M33 156 C20 128 64 125 58 148 Q55 162 44 155 Q35 149 46 145", 4, K)
        q.dot(53, 65, 16, K)
        q.dot(53, 65, 11, HONEY)
        q.line("M48 72 Q39 52 59 56 Q67 66 55 67", 3, K)
        q.solid("M76 51 Q76 34 62 24 Q91 20 94 47 L84 45 83 32 "
                "M99 39 L93 14 120 30 M38 79 Q12 60 21 32 Q45 44 40 56 L30 46", K)
        q.line("M74 56 Q102 54 117 39", 3, CREAM)
        q.spark(27, 98, 14, K)
    garnet(p.at(128, 35, scale=.78))
    garnet(p.at(128, 199, 90, .64))


def ring(p):
    """Balance a dark, step-cut stone against an open shank and hand-cut shoulders."""
    q = p.at(128, 128, -25)
    q.ring(0, 24, 72, 43, K)
    q.ring(0, 24, 72, 30, SILVER)
    q.ring(0, 27, 60, 11, CHAR)
    q.line("M-61 80 Q-39 106 -7 107 M-77 54 L-72 66 M45 94 L60 84", 4, BONE)
    for s in (-1, 1):
        t = q.at(0, 0, flip=s > 0)
        cut(t, "M-95 34 L-95 -19 -61 -66 -41 -23 -54 23 -73 54", K, 5)
        t.solid("M-87 30 L-90 -12 -71 -1 -64 23 -70 41 -74 10 -81 5", ASH)
        t.line("M-87 4 L-86 24 M-78 3 L-73 21 M-67 1 L-64 9", 3, BONE)
        t.line("M-94 -24 L-60 2", 4, SILVER)
    cut(q, "M-74 -71 L-44 -99 48 -99 77 -68 77 -28 46 1 -47 1 -74 -26", SILVER, 7)
    cut(q, "M-60 -66 L-38 -86 41 -86 62 -64 62 -36 38 -12 -38 -12 -60 -34", K, 5)
    q.solid("M-54 -64 L-37 -80 35 -80 27 -69 -23 -69 -38 -43 M-53 -55 L-36 -30 -19 -18 -34 -18 -53 -37 "
            "M37 -65 L55 -60 55 -38 33 -21 41 -42 M-22 -37 L22 -37 32 -21 -7 -28", ASH)
    q.solid("M-48 -69 L-35 -80 -4 -80 -26 -75 -31 -66 M38 -69 L47 -63 42 -53 M47 -33 L55 -48 55 -37", BONE)
    hatch(q, "M-38 -8 L40 -8", 6, 6)
    p.spark(143, 49, 26, BONE)
    p.spark(218, 147, 20, K)
    p.spark(33, 63, 16, K)
    stipple(p, "M24 144 Q9 172 65 207 M200 39 Q227 45 226 85", 7, 2)


def peacock(p):
    """Radiate enamel eyes around a peacock with a pendant below the breast."""
    for i in range(-5, 6):
        q = p.at(128, 145, i*14, 1-abs(i)*.026)
        cut(q, "M0 3 Q-19 -50 -15 -100 Q-12 -116 0 -129 Q13 -117 15 -100 Q17 -56 0 3", NAVY, 4)
        q.solid("M-11 -96 Q-10 -112 0 -122 Q18 -102 8 -81 L0 -66", HONEY)
        q.solid("M-9 -94 Q-8 -106 -1 -108 Q11 -105 9 -92 L0 -78", SEA)
        q.dot(0, -94, 6, K)
        q.dot(-2, -96, 2.5, CREAM)
        q.line("M0 -65 L0 -23 M-9 -71 L-4 -60 M10 -76 L5 -65", 2.5, FOAM)
    for q in p.sides():
        q.solid("M128 170 Q72 163 16 130 Q28 163 66 168 L41 175 99 185 81 192 128 214", K)
        q.line("M34 148 Q63 168 97 169 M66 176 L102 180 M103 192 L119 201", 3, HONEY)
        stipple(q, "M24 154 Q48 206 106 207", 7, 2.6)
        q.spark(44, 197, 12, K)
    cut(p, "M130 186 Q76 149 122 110 C138 97 126 76 104 92 Q99 68 124 63 "
        "C155 55 161 97 143 122 Q179 156 130 186", SEA, 6)
    cut(p, "M107 80 L88 96 115 90", HONEY, 3)
    p.solid("M114 73 Q124 65 135 80 L124 77 "
            "M126 119 Q162 132 146 160 L127 177 Q146 154 126 119", K)
    p.dot(119, 78, 4, BONE)
    p.line("M134 67 L149 53 M128 62 L132 44 M123 66 L114 52", 3, K)
    for x, y in ((149, 53), (132, 44), (114, 52)):
        p.dot(x, y, 5, K)
        p.dot(x, y, 3, HONEY)
    p.line("M139 82 C153 109 106 128 118 146 M123 159 L128 163", 4, FOAM)
    garnet(p.at(128, 208, scale=1.09))


SHEET = [
    ("Goldzahn", 287, panther), ("Logenplatz", 317, throne),
    ("Siegelring", 73, ring), ("Kaiserpfau", 373, peacock),
]
