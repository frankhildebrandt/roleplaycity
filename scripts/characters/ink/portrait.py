"""Small engraved studies with layered colour, radial hatching and catchlights."""

from math import cos, sin, tau

from riot import K, W, Y, patch

TEAL, AMBER, RUST, CREAM = "#189993", "#eeb34a", "#a13c22", "#f7e0b0"


def iris(p, r, colour):
    p.dot(0, 0, r, K)
    p.dot(0, 0, r*.9, colour)
    for i in range(72):
        q = p.at(0, 0, i*5, r/50)
        q.line(f"M0 16 L0 {29+(i*79)%16}", 1.6, CREAM if i%3 else K)
    p.dot(0, 0, r*.46, K)
    p.dot(-r*.31, -r*.36, r*.19, W)
    p.dot(r*.24, -r*.17, r*.07, W)


def eye(p):
    patch(p, "M19 131 Q121 28 237 130 Q134 226 19 131", CREAM)
    iris(p.at(128, 128), 49, TEAL)
    p.line("M20 130 Q140 18 236 130", 10, K)
    p.line("M45 87 Q132 20 212 91 M55 174 Q117 210 182 181", 3, RUST)
    for i, q in enumerate(p.along("M29 123 Q145 16 226 121", 9)):
        q.line(f"M0 0 Q7 -7 9 {-19-i%5*2}", 3, K)


def owl(p):
    for q in p.sides():
        q.solid("M129 65 L26 28 43 82 Q13 158 89 209 L129 230", K)
        q.dot(84, 125, 48, RUST)
        q.dot(84, 125, 41, CREAM)
        iris(q.at(85, 123), 30, AMBER)
        for i in range(9):
            q.at(46+i*6, 148+i*5, -27).solid("M0 0 Q4 19 11 31 Q0 25 0 0", CREAM)
        q.solid("M33 53 Q85 89 128 87 L124 116", CREAM)
    patch(p, "M113 144 L128 128 143 144 128 180", Y, 4)


def tiger(p):
    for q in p.sides():
        q.dot(70, 71, 40, K)
        q.dot(70, 71, 29, RUST)
        q.solid("M129 42 Q42 32 30 134 Q40 198 129 222", "#e37c30")
        q.solid("M128 215 Q66 215 54 156 L105 134 128 169", W)
        q.solid("M32 98 L71 113 40 77 M38 124 L78 150 41 143 M82 50 L114 98 102 44", K)
        q.solid("M60 105 Q100 97 111 130 Q70 138 60 105", K)
        iris(q.at(90, 118), 12, TEAL)
        q.line("M128 170 Q109 196 85 186", 4, K)
        for i in range(5):
            q.at(99, 164+i*4).line(f"M0 0 Q-40 -8 -76 {-16+i*9}", 2, K)
    p.solid("M104 155 L152 155 128 177", K)
    p.solid("M116 44 L128 104 140 44", K)


def flower(p, count, colour, light, centre):
    for ring, scale in enumerate((1, .72, .46)):
        for i in range(count):
            q = p.at(128, 128, i*360/count+ring*21, scale)
            patch(q, "M0 2 C-22 -23 -64 -108 0 -99 C60 -112 40 -46 0 2", colour, 3)
            for x in range(-24, 25, 4):
                q.line(f"M0 -13 Q{x} -61 {x} {-92+abs(x)*.5+i%6}", 2, light)
            q.line("M-21 -87 Q-8 -103 13 -92", 4, CREAM)
    p.dot(128, 128, 27, K)
    for i in range(74):
        r, a = 2.8*i**.5, 2.4*i
        p.dot(128+r*cos(a), 128+r*sin(a), 2, centre)


def dahlia(p):
    flower(p, 11, "#8c143e", "#ec4369", Y)


def sunflower(p):
    flower(p, 16, "#da5914", "#ffbe27", RUST)


def butterfly(p):
    for q in p.sides():
        q.solid("M129 125 Q8 -37 18 68 Q21 127 77 136 C-12 193 110 259 129 159", K)
        for i in range(7):
            t = q.at(123, 136, -55+i*7, 1-i*.045)
            t.solid("M0 0 Q-21 -67 -5 -124 Q14 -98 0 0", TEAL if i < 4 else "#447ed4")
        q.solid("M119 148 Q18 158 64 193 Q98 219 119 148", TEAL)
        for t in q.along("M37 69 Q18 88 64 121 M53 170 Q51 201 95 207", 11):
            t.dot(0, 0, 3, W)
        q.line("M128 118 Q121 80 96 63", 3, K)
    p.line("M128 102 L128 183", 11, K)


def shell(p):
    for i in range(17):
        q = p.at(128, 205, (i-8)*7, 1-abs(i-8)*.04)
        patch(q, "M0 5 Q-17 -33 -14 -150 Q0 -183 14 -150 Q17 -33 0 5", RUST, 3)
        q.solid("M0 0 L-8 -144 Q-2 -163 8 -144", AMBER)
        q.line("M-4 -141 L0 -78", 3, CREAM)
    patch(p, "M86 218 Q128 160 170 218", CREAM, 3)


def feather(p):
    p = p.at(128, 128, 33)
    for i in range(45):
        y = 81-i*4
        reach = 44*sin((i+1)*tau/96)**.6
        for sign in (-1, 1):
            x = sign*reach*(.67 if i%13 == 4 else 1)
            p.line(f"M0 {y+5} Q{x*.9} {y-5} {x} {y-23}", 6, K)
            p.line(f"M0 {y} Q{x*.9} {y-7} {x} {y-21}", 3, TEAL if i < 26 else Y)
    p.line("M0 111 L0 -100", 6, K)
    p.line("M-2 90 L-2 -78", 2, W)


SHEET = [("Iris", eye), ("Waldkauz", owl), ("Amurtiger", tiger), ("Dahlie", dahlia),
         ("Sonnenblume", sunflower), ("Morphofalter", butterfly), ("Kammmuschel", shell), ("Pfauenfeder", feather)]
