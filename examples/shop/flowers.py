"""A fluted planter and removable flowering seaside daisies."""

from math import cos, sin, tau

import greenware as gw

from model import BEECH, BLUE, BRASS, CREAM, GOLD, NAVY, NUT, SEA


def box(m):
    m.box(NAVY, (0, 0, .203), (1.147, .48, .406))
    m.box(BLUE, (0, 0, .217), (1.174, .508, .294), "detail")
    m.box(BEECH, (0, 0, .418), (1.243, .546, .076))
    m.box(NUT, (0, 0, .454), (1.108, .418, .032))
    for side in (-1, 1):
        m.box(BRASS, (0, side * .261, .367), (1.192, .025, .02), "detail")
        for i in range(-7, 8):
            m.box(SEA, (i * .074, side * .256, .214), (.034, .012, .253), "fine")
    m.solid("kasten", (0, 0, .229), (1.218, .525, .458))


def flower(m, x, y, z, angle, colour):
    centre = x, y, z
    m.tube("#386534", [(x * .79, y * .48, .041), centre], .009, "fine", sides=4)
    for i in range(7):
        a = i * tau / 7
        dx, dz = .07 * cos(a), .069 * sin(a)
        points = [(0, 0, 0), (dx * .63 - dz * .4, .005, dz * .63 + dx * .4),
                  (dx, -.016, dz), (dx * .63 + dz * .4, .005, dz * .63 - dx * .4)]
        petals = gw.mesh(points, [(0, 2, 1), (0, 3, 2)], two_sided=True)
        m.add(colour, petals, centre, "fine", (-31, 0, angle))
    m.oval(GOLD, centre, (.029, .028, .028), "fine", sides=5)
    m.oval(colour, (x, y, min(z, .232)), (.063, .056, .064), "mid", sides=5)


def bloom(m):
    for i in range(3):
        m.oval("#468247", ((i - 1) * .355, 0, .069), (.236, .214, .174), sides=6)
    for i in range(31):
        a, x = i * 2.4, .032 * (i - 15)
        u, v = cos(a), sin(a)
        colour = ("#8BBB3E", "#529144", "#21633B", "#75AD49")[i % 4]
        points = [(x, 0, 0), (x + .13 * u - .07 * v, v * .14 + .07 * u, .182),
                  (x + .198 * u, .266 * v, .202 + .102 * cos(i * 6.8)),
                  (x + .13 * u + .07 * v, v * .14 - .07 * u, .181), (x + .12 * u, .146 * v, .221)]
        leaf = gw.mesh(points, [(0, 1, 4), (0, 4, 3), (4, 1, 2), (3, 4, 2)], two_sided=True)
        m.add(colour, leaf, group="detail")
    for i in range(13):
        flower(m, (i - 6) * .082, -.157 * cos(i * 3.0), .275 + .077 * sin(i * 4.1),
               65 * sin(i * 12.142), ("#FF7356", CREAM, "#F45046")[i % 3])
