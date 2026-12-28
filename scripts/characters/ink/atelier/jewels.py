"""Light chains, ribbons and chased metal. Leave skin between individual settings."""

from atelier.seam import finish_band
from blackout import INK
from riot import K, W, Y, patch

JADE, AQUA, PINK = "#12635d", "#27d3bf", "#cc2358"


def bead(p, x, y, radius=5, colour=W):
    p.dot(x, y, radius, K)
    p.dot(x, y, radius*.57, colour)


def pendant(p):
    """Suspend a cut stone below two matching underbust arcs."""
    p.line("M8 87 L27 87 M8 99 L27 99 M229 87 L248 87 M229 99 L248 99", 4.5, INK)
    for q in p.sides():
        q.line("M27 87 C38 139 83 145 128 83 M27 99 C38 158 93 147 128 103", 4.5, INK)
        for t in q.along("M28 115 C40 172 91 161 128 118", 8.5):
            t.dot(0, 0, 2.9, INK)
        q.line("M64 134 L64 162 M40 127 L40 144 M91 133 L91 150", 2.6, K)
        for x, y in ((40, 148), (91, 154), (64, 165), (27, 87)):
            bead(q, x, y, 5, Y)
        q.solid("M64 168 Q53 180 64 184 Q75 180 64 168", K)
        q.solid("M126 92 Q119 68 96 76 Q108 77 113 94 L104 89 Q109 106 126 107", K)
        q.spark(48, 85, 7, K)
    p.line("M128 66 L128 187", 3, K)
    p.spark(128, 62, 12, K)
    patch(p, "M128 79 L146 106 128 142 110 106", JADE, 4)
    p.solid("M128 87 L141 105 128 117 115 105", AQUA)
    p.solid("M128 88 L128 117 115 105", W)
    bead(p, 128, 153, 7, Y)
    patch(p, "M128 166 Q108 192 128 197 Q148 192 128 166", AQUA, 4)
    finish_band(p)


def orbit(p):
    p.line("M128 20 L128 234", 3.2, K)
    p.ring(128, 115, 50, 3.5, INK)
    for i in range(16):
        t = p.at(128, 115, i*22.5)
        t.dot(0, -57, 2.8, K)
        if i % 4:
            t.solid("M0 -46 L5 -35 0 -21 -5 -35", K)
    p.dot(128, 115, 23, K)
    p.dot(121, 108, 12, W)
    p.at(128, 115, -32).line("M-18 -9 C-110 -13 -50 24 29 9 Q90 -5 19 -9", 3.8, K)
    p.solid("M128 18 L137 36 128 58 119 36 M128 172 L138 195 128 224 118 195", K)
    p.solid("M128 33 L131 38 128 45 125 38 M128 185 L132 195 128 208 124 195", 0)
    for y in (16, 233):
        p.dot(128, y, 4, K)
    for x, y in ((73, 56), (189, 158), (92, 182), (165, 37)):
        p.spark(x, y, 8, K)


def deco(p):
    """Stagger enamel rays over an openwork Art Deco fan."""
    for i in range(-4, 5):
        q = p.at(128, 160, 17*i, 1-.054*abs(i))
        patch(q, "M0 0 L-17 -88 0 -125 17 -88", AQUA if i%2 else K, 4)
        q.solid("M0 -20 L-10 -90 0 -111 10 -90", JADE if i%2 else Y)
        q.line("M0 -54 L0 -95", 3, W if i%2 else K)
    for q in p.sides():
        q.solid("M129 157 L13 134 30 157 55 158 67 179 89 179 102 198 129 192", K)
        q.line("M31 143 L110 161 M59 160 L109 172 M93 180 L116 185", 3, Y)
    patch(p, "M128 132 L151 158 128 221 105 158", Y, 5)
    p.solid("M128 143 L142 159 128 202 114 159", K)
    p.spark(128, 163, 11, W)


def bow(p):
    for q in p.sides():
        patch(q, "M126 107 Q79 110 58 204 L85 187 97 221 Q89 167 133 122", PINK, 5)
        q.solid("M116 126 Q88 149 84 177 Q86 134 111 120", K)
        q.line("M69 188 Q77 161 87 148", 3, W)
        patch(q, "M121 82 C44 13 14 29 24 105 Q29 139 54 142 L124 121", PINK, 6)
        patch(q, "M119 116 C43 64 7 110 50 135 Q67 143 119 116", K, 4)
        q.solid("M46 111 Q59 98 99 118 Q55 114 51 129", "#80203b")
        q.line("M35 83 Q32 33 67 55 M76 61 L90 70", 5, W)
        q.solid("M113 103 Q99 81 62 77 Q97 88 113 103", K)
    patch(p, "M111 83 Q125 73 145 83 Q155 103 144 123 Q131 130 111 122 Q104 101 111 83", PINK, 5)
    p.line("M116 104 L118 90 132 87", 4, W)


def lace(p):
    """An alternating mesh with individual hanging scallops."""
    p.line("M8 93 L248 93 M8 133 L248 133", 8, K)
    p.line("M8 83 L248 83 M8 142 L248 142", 2.5, K)
    for i in range(4):
        q = p.at(44+56*i, 112)
        q.line("M-23 0 L0 -18 23 0 0 20 Z M-24 30 Q0 73 24 30", 4, K)
        q.line("M-28 0 L-22 0 M22 0 L28 0", 4, K)
        q.solid("M0 -13 L13 0 0 14 -13 0 M-18 31 Q0 55 18 31", K)
        q.dot(0, 0, 4, 0)
        q.dot(0, 58, 4.5, K)
        for x in (-21, -7, 7, 21):
            q.dot(x, -35, 3, K)
        q.spark(0, 68, 6, K)
    finish_band(p)


def cameo(p):
    """A carved ivory profile in a beaded oval bezel."""
    p.line("M128 15 L128 239 M39 127 L217 127", 4, K)
    for q in p.sides():
        q.solid("M128 22 Q84 22 73 65 Q54 55 51 39 Q44 67 55 81 Q28 100 48 128 "
                "Q28 157 58 179 Q46 194 51 217 Q62 194 78 193 Q83 222 128 229", K)
        q.line("M104 41 Q78 47 82 66 M105 214 Q83 210 83 194 M51 98 Q44 110 53 119", 4, Y)
    frame = "M128 36 C225 36 225 217 128 217 C31 217 31 36 128 36"
    patch(p, frame, JADE, 11)
    for t in p.along(frame, 12, 4):
        t.dot(0, 0, 3.1, Y)
    p.solid("M94 181 Q128 166 112 139 Q83 149 89 127 L77 125 91 105 C88 65 124 51 152 74 "
            "C180 92 162 122 149 139 Q134 166 167 177 Q140 194 94 181", W)
    p.dot(156, 80, 18, W)
    p.solid("M91 106 L109 110 Q99 119 95 109 M104 100 Q101 94 91 98", K)
    p.line("M92 131 L100 131 M107 86 Q143 95 137 138 M116 75 Q158 89 149 115", 3, K)
    p.line("M126 70 Q150 71 157 93 M148 72 Q155 67 161 76", 3, JADE)
    p.dot(132, 125, 6, PINK)
    for y in (25, 229):
        bead(p, 128, y, 9, PINK)


def key(p):
    p = p.at(128, 128, 32)
    p.line("M0 -40 L0 111", 21, K)
    p.line("M-3 -38 L-3 109", 5, Y)
    patch(p, "M7 64 L47 64 47 81 33 81 33 92 48 92 48 107 7 107", Y, 5)
    for y in (-10, 52):
        p.line(f"M-13 {y} L13 {y}", 13, K)
        p.line(f"M-12 {y} L12 {y}", 4, Y)
    for x, y in ((0, -82), (-30, -55), (30, -55)):
        p.ring(x, y, 26, 17, K)
        p.ring(x, y, 26, 7, Y)
    p.dot(0, -55, 24, K)
    p.solid("M0 -63 C-10 -81 -34 -59 0 -38 C34 -59 10 -81 0 -63", PINK)
    p.spark(-8, -60, 6, W)
    p.spark(-34, 28, 12, K)
    p.spark(46, 7, 17, K)


def scarab(p):
    """Engraved wing covers and long outstretched flight feathers."""
    for q in p.sides():
        q.solid("M108 119 Q50 115 13 55 Q3 176 105 165 L118 137", K)
        q.solid("M21 91 Q42 122 95 128 L92 137 Q43 132 21 91", AQUA)
        q.solid("M29 117 Q53 137 94 141 L92 149 Q51 146 29 117", Y)
        q.solid("M45 142 Q60 151 94 153 L96 160 Q69 160 45 142", AQUA)
        q.line("M21 83 Q46 116 93 123", 4, W)
        q.line("M110 109 L85 86 103 58 M104 144 L75 183 89 212", 6, K)
        q.solid("M89 212 L75 198 93 225 94 196", K)
    p.dot(128, 63, 26, K)
    p.dot(128, 63, 20, Y)
    p.dot(128, 106, 19, K)
    patch(p, "M128 101 C173 100 168 174 128 198 C88 174 83 100 128 101", JADE, 6)
    p.line("M101 127 Q128 115 155 127 M128 121 L128 194", 5, K)
    p.line("M108 136 Q108 152 119 171 M145 139 L139 157", 4, AQUA)
    p.spark(122, 57, 11, W)


def chime(p):
    p.ring(128, 32, 14, 5, K)
    p.line("M128 40 L128 159", 5, K)
    patch(p, "M51 127 Q62 120 64 85 C68 22 188 22 192 85 Q194 120 205 127 Q128 156 51 127",
          AQUA, 6)
    p.solid("M58 123 Q128 98 198 123 Q128 148 58 123 M153 46 Q184 86 160 112 L188 117 Q183 49 153 46", JADE)
    p.line("M57 124 Q128 100 199 124 M64 94 Q128 75 192 94", 4, K)
    p.line("M80 79 Q84 55 114 52", 6, W)
    for x, y in ((79, 104), (128, 98), (177, 104)):
        p.spark(x, y, 10, W)
    bead(p, 128, 135, 14, Y)
    patch(p, "M118 152 C113 183 161 182 139 234 L184 218 C189 186 144 185 144 152", PINK, 5)
    p.line("M132 165 C133 177 164 192 160 213", 4, W)
    p.line("M76 165 Q49 158 38 136 M187 158 Q210 149 217 133", 4, K)


def laurel(p):
    p = p.at(22, 23, scale=.83)
    for q in p.sides():
        path = "M127 158 C64 154 44 131 19 88"
        q.line(path, 4, K)
        for i, t in enumerate(q.along(path, 25, 16)):
            t.solid("M0 0 Q11 -29 40 -25 Q25 -4 0 0 M6 1 Q15 28 43 27 Q34 5 6 1", K)
            t.line("M9 -6 L28 -16 M15 8 L32 18", 2.4, 0)
            if i < 4:
                t.dot(15, -28, 3.5, K)
        q.line("M38 141 Q72 190 120 170", 2.8, K)
        q.dot(57, 161, 4, K)
    p.solid("M128 110 Q150 139 128 157 Q106 139 128 110 M128 154 L138 177 128 203 118 177", K)
    p.dot(128, 136, 5, 0)
    p.line("M128 170 L128 183", 3, 0)
    p.dot(128, 96, 4, K)


SHEET = [
    ("Brustkette", pendant), ("Sternenbahn", orbit), ("Fächer", deco), ("Seidenband", bow),
    ("Spitzenborte", lace), ("Kamee", cameo), ("Herzschlüssel", key), ("Skarabäus", scarab),
    ("Windspiel", chime), ("Lorbeer", laurel),
]
