"""Original flash illustrations in a 200-unit square, shared by shop signs and framed prints."""

from math import cos, pi, sin, tau

from finishes import BLOOM, BLUE, BRASS, GOLD, INK, LEAF, PAPER, PINE, RED, SAGE, TIDE, WHITE


class Print:
    def __init__(self, draw, x, y, radius):
        self.draw, self.x, self.y, self.scale = draw, x, y, radius/100

    def point(self, x, y):
        return round(self.x+x*self.scale), round(self.y+y*self.scale)

    def line(self, points, colour=INK, width=3):
        self.draw.line([self.point(*p) for p in points], colour, round(width*self.scale), joint="curve")

    def fill(self, colour, *points):
        self.draw.polygon([self.point(*p) for p in points], colour)

    def dot(self, x, y, r, colour):
        self.draw.ellipse((self.point(x-r, y-r), self.point(x+r, y+r)), colour)


def star(p, x, y, r, colour=BRASS):
    points = []
    for i in range(8):
        radius = r if i%2 == 0 else r*.31
        points.append((x+cos(i*pi/4)*radius, y+sin(i*pi/4)*radius*1.35))
    p.fill(colour, *points)


def anchor(p):
    p.dot(0, -57, 17, INK)
    p.dot(0, -57, 9, PAPER)
    p.fill(INK, (-5, -46), (5, -46), (9, 50), (0, 76), (-9, 50))
    p.line([(-35, -29), (35, -29)], INK, 10)
    p.line([(-35, -31), (35, -31)], GOLD, 2)
    for s in (-1, 1):
        p.dot(35*s, -29, 6, INK)
        p.fill(INK, (0, 67), (26*s, 57), (49*s, 36), (59*s, 15), (71*s, 21), (58*s, -7),
               (34*s, 13), (47*s, 13), (41*s, 28), (24*s, 42), (0, 48))
        p.line([(s*x, y) for x, y in ((9, 55), (27, 49), (44, 34), (55, 11))], TIDE, 3)
        star(p, 58*s, -38, 9)
    p.line([(27, -17), (21, -22), (7, -21), (-14, -10), (-18, 0), (-11, 8),
            (10, 15), (16, 23), (12, 31), (2, 34)], BRASS, 6)


def sail(p):
    p.dot(26, -34, 30, BLOOM)
    p.fill(INK, (-63, 23), (68, 23), (46, 44), (-45, 44))
    p.line([(-48, 30), (52, 30)], GOLD)
    p.line([(0, -78), (0, 26)], INK, 5)
    p.fill(RED, (-3, -77), (-34, -71), (-3, -64))
    p.fill(TIDE, (-6, -60), (-6, 15), (-55, 15))
    p.line([(-6, -60), (-6, 15), (-55, 15), (-6, -60)], INK)
    p.fill(PAPER, (5, -64), (35, -34), (56, 14), (5, 14))
    p.line([(5, -64), (35, -34), (56, 14), (5, 14), (5, -64)], INK)
    p.line([(13, -39), (13, 6), (38, 6)], BRASS)
    for i in range(3):
        p.line([(x, 47+11*i+5*sin(.185*x+i)) for x in range(-63+12*i, 64-12*i)], BLUE, 4)
    for x, y in ((-59, -37), (-41, -48), (73, -12)):
        p.line([(x-8, y-4), (x, y), (x+7, y-7)])


def compass(p):
    for radius, colour in ((64, INK), (60, PAPER), (54, BRASS), (51, PAPER)):
        p.dot(0, 0, radius, colour)
    for i in range(32):
        a = i*tau/32
        p.line([(t*cos(a), t*sin(a)) for t in (52, 58)], INK, 1.5)
    for i in range(8):
        a, r = pi*i/4, 80 if i%2 == 0 else 47
        tip = r*cos(a), r*sin(a)
        for side in (-1, 1):
            edge = 18*cos(a+side*pi/8), 18*sin(a+side*pi/8)
            p.fill(RED if i == 6 else (BLUE if side == 1 else GOLD), tip, edge, (0, 0))
            p.line([tip, edge, (0, 0)], INK, 2)
    p.dot(0, 0, 10, INK)
    p.dot(0, 0, 6, GOLD)


def leaf(p, x, y, u, v, colour):
    dx, dy = u-x, v-y
    p.fill(colour, (x, y), (x+.4*dx-.2*dy, y+.4*dy+.2*dx), (u, v),
           (x+.6*dx+.15*dy, y+.6*dy-.15*dx))
    p.line([(x, y), (x+.8*dx, y+.8*dy)], PAPER, 1.35)


def poppy(p):
    p.line([(-5, 82), (3, 46), (-1, 12), (0, -13)], PINE, 5)
    for x, y, u, v in ((2, 46, -44, 20), (0, 62, 47, 33), (1, 33, 40, 4)):
        leaf(p, x, y, u, v, LEAF)
    for i in range(5):
        a = i*tau/5-.48
        edge = []
        for j in range(43):
            t = j*tau/42
            w = 28+24*cos(t)+2.5*sin(5*t)
            h = 31*sin(t)*(1+.31*cos(t))
            edge.append((w*cos(a)-h*sin(a), w*sin(a)+h*cos(a)-23))
        p.fill(RED if i%2 else BLOOM, *edge)
        p.line(edge, "#8E3129", 2)
        for j in (-1, 0, 1):
            p.line([(r*cos(a+j*.32), r*sin(a+j*.32)-23) for r in (12, 38)], RED, 1.5)
    p.dot(0, -23, 14, INK)
    for i in range(15):
        a = i*tau/15
        p.dot(11*cos(a), -23+11*sin(a), 1.7, GOLD)
    p.dot(0, -23, 6, PINE)


def moth(p):
    for s in (-1, 1):
        wing = [(6, -17), (35, -44), (66, -53), (84, -50), (76, -20), (62, -5),
                (49, 2), (63, 18), (54, 41), (32, 63), (15, 51), (6, 23), (6, -17)]
        wing = [(s*x, y) for x, y in wing]
        p.fill(SAGE, *wing)
        p.line(wing, PINE, 4)
        for x, y in ((79, -47), (48, 2), (33, 60), (57, 26)):
            p.line([(s*5, -2), (s*x, y)], PINE, 2.5)
        for x, y, r in ((44, -24, 13), (32, 27, 10)):
            p.dot(s*x, y, r, PINE)
            p.dot(s*x, y, r-4, GOLD)
            p.dot(s*x, y, r-7, RED)
        p.line([(0, -21), (8*s, -46), (22*s, -58)], INK, 2)
        p.dot(22*s, -58, 3, INK)
    p.fill(INK, (-8, -16), (0, -30), (8, -16), (6, 21), (0, 44), (-6, 21))
    star(p, 0, -68, 10)


def crescent(p):
    p.dot(-6, -17, 49, GOLD)
    p.dot(12, -30, 43, PAPER)
    star(p, 32, -40, 13, RED)
    star(p, 11, -9, 9, LEAF)
    star(p, 62, -19, 6)
    p.line([(-44, 67), (3, 56), (40, 30), (63, 0)], PINE)
    for x, y, u, v in ((-27, 63, -61, 43), (-8, 59, -29, 38), (8, 53, -7, 85),
                       (21, 43, 61, 43), (33, 34, 29, 11), (50, 18, 80, 14)):
        leaf(p, x, y, u, v, LEAF)
    for x, y in ((26, 62), (44, -2), (-49, 32)):
        p.dot(x, y, 4, BLOOM)
        p.dot(x-1.2, y-1.6, 1.2, WHITE)
