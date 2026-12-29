"""The door centre is the origin. Positive depth becomes negative Z on the island."""

from examples.cladding import open_box
from paint import BRASS, INK, IVORY, LINEN, MINT, OAK, SEA, TEAL, mosaic, oak
from roof import HALF, roof
from wall import HEIGHT, Opening, Wall, door

FRONT, REAR = .16, 11.34
INSIDE = 7.4
CROSS, SIDE = 6.4, 1.85


def shopfront(m):
    front = Wall(m, 0, exterior=-1)
    front.run(-HALF, HALF, Opening(-6.87, -2.05, .62, 2.99, 4), Opening(-1.16, 1.16, 0, 2.59),
              Opening(2.05, 6.87, .62, 2.99, 4))
    m.box(BRASS, (0, -.035, .012), (2.32, .39, .024))
    m.box(TEAL, (0, -.315, 2.76), (3.77, .31, .29))
    m.box(INK, (0, -.64, 2.95), (4.11, 1.22, .14))
    m.box(BRASS, (0, -1.254, 2.95), (4.17, .064, .068))
    m.solid("canopy", (0, -.64, 2.95), (4.11, 1.22, .14))
    for s in (-1, 1):
        for u, w in ((1.62, .78), (7.12, .34)):
            x = s * u
            m.box(TEAL, (x, -.211, 1.61), (w, .111, 3.22))
            m.box(INK, (x, -.26, .176), (w + .094, .225, .35))
            m.box(IVORY, (x, -.242, 3.08), (w + .104, .29, .156))
            if m.near:
                for j in (-1, 1):
                    m.box(BRASS, (x + j * (w / 2 - .071), -.28, 1.682), (.027, .031, 2.61))
        m.box(TEAL, (4.47 * s, -.213, .347), (4.91, .11, .38))
        if m.near:
            for i in range(4):
                x = (2.68 + i * 1.19) * s
                m.box(SEA, (x, -.283, .342), (1.078, .041, .254))
                m.box(TEAL, (x, -.309, .342), (1.014, .014, .181))
            m.box(LINEN, (5.29 * s, -.27, 3.538), (4.84, .28, .111))
    if m.fine:
        for i in range(-30, 31):
            m.box(IVORY, (i * .25, -.36, 3.661), (.12, .19, .134))


def shell(m):
    shopfront(m)
    for s in (-1, 1):
        side = Wall(m, s * 7.56, side=True, exterior=s)
        side.run(FRONT, REAR, Opening(.96, 2.84, 1.23, 2.86), Opening(7.71, 10.74, 1.14, 2.88, 3))
    rear = Wall(m, 11.5, exterior=1)
    rear.run(-HALF, HALF, Opening(-6.85, -3.73, .98, 2.91, 3),
             Opening(-2.48, -1.03, 2.15, 2.89), Opening(4.09, 6.87, 1.22, 2.96, 3))
    roof(m)


def floor(m, paint, x1, x2, y1, y2):
    repeat = (2.95, 1.475) if paint == oak else (1.36, 1.36)
    w, d = x2 - x1, y2 - y1
    m.panel(paint, ((x1 + x2) / 2, (y1 + y2) / 2, .018), w, d, (-90, 0, 0),
            tiles=(w / repeat[0], d / repeat[1]))


def rooms(m):
    floor(m, oak, -INSIDE, SIDE, FRONT, CROSS)
    floor(m, mosaic, SIDE, INSIDE, FRONT, CROSS)
    floor(m, oak, -INSIDE, -3.15, CROSS, REAR)
    floor(m, mosaic, -3.15, INSIDE, CROSS, REAR)
    Wall(m, CROSS, colour=MINT).run(-INSIDE, INSIDE, door(-5.2), door(-1.9), door(.79), door(2.96))
    Wall(m, SIDE, side=True).run(FRONT, CROSS - .12, Opening(.54, 2.99, .92, 2.67), door(3.82))
    for x in (-3.15, -.4):
        Wall(m, x, side=True).run(CROSS + .12, REAR)
    if m.near:
        for y in (1.22, 4.66, 7.43, 10.58):
            m.put(OAK, open_box((14.8, .128, .15), "+z", at=(0, y, HEIGHT - .075)))
        for x in (-3.02, -.53):
            m.panel(mosaic, (x, 8.93, .69), 4.82, 1.344, (0, 0, 90 if x < -1 else -90), (3.54, 1))
            m.box(TEAL, (x, 8.93, 1.393), (.052, 4.82, .065))
        if m.fine:
            for s in (-1, 1):
                m.box(BRASS, (SIDE + s * .139, 1.74, 2.742), (.038, 2.63, .046))


def slider(m):
    m.solid("panel", (0, 0, 1.165), (1.276, .105, 2.33))
    m.box(TEAL, (0, 0, 1.165), (1.276, .078, 2.33), .009)
    for s in (-1, 1):
        for z, h in ((.481, .717), (1.628, 1.177)):
            m.box(SEA, (0, s * .041, z), (1.033, .02, h))
            if m.near:
                m.box(TEAL, (0, s * .054, z), (.956, .018, h - .071))
        m.box(BRASS, (0, s * .042, .056), (1.26, .012, .094))
        if m.near:
            for x in (-.546, .546):
                m.box(BRASS, (x, .052 * s, 1.088), (.068, .025, .272), .011)
                if m.fine:
                    m.box(INK, (x, .068 * s, 1.088), (.038, .009, .235), .004)
            if m.fine:
                for i in (-1, 0, 1):
                    m.box(INK, (0, s * .067, .28 + .059 * i), (.72, .014, .025))
