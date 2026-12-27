"""Birch and upholstered furniture. Beds point towards -Y, with the headboard at +Y."""

from functools import partial
from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_rounded_rect

from palette import (BRASS, BRONZE, BULB, CEDAR, CORAL, FOAM, GOLD, HONEY, MINT, NAVY, OAK,
                     PEACH, PETROL, SEA, SHELL, WALNUT, WHITE)
from surfaces import woven


def cushion(m, color, at, size, angle=0):
    """Loft upholstered seams close up and fall back to an inexpensive pad at distance."""
    x, y, z = at
    w, d, h = size
    contours = [profile_rounded_rect(w*f, d*f, min(w, d)*.14, corner_steps=3)
                for f in (.76, .95, 1, .95, .76)]
    m.put(color, gw.loft(contours, h, at=(x, y, z), turn=(angle, 0, 0), crease_deg=76), 0)
    m.put(color, gw.loft([(w*.86, d*.86), (w, d), (w*.86, d*.86)],
                         h, at=at, turn=(angle, 0, 0)), first=1, last=1)
    m.put(color, gw.loft([(w, d)], h, at=at, turn=(angle, 0, 0)), first=2)


def bed(m, width, fabric, accent):
    w = width
    m.box(CEDAR, (0, 0, .246), (w, 2.084, .193), .024)
    m.box(HONEY, (0, 0, .336), (w+.032, 2.104, .064), .017, 1)
    m.box(OAK, (0, 1.019, .699), (w+.124, .096, .918), .029)
    m.box(fabric, (0, .954, .852), (w+.038, .09, .493), .034)
    m.box(GOLD, (0, .956, 1.117), (w+.081, .085, .022), last=1)
    for i in range(-3, 4):
        m.disk(accent, (i*w*.139, .906, .923), .017, .015, "y", 8, 0)
    for x in (-w/2+.102, w/2-.102):
        for y in (-.936, .891):
            m.box(WALNUT, (x, y, .085), (.095, .096, .17), .009, 1)
            m.box(BRASS, (x, y, .023), (.101, .102, .046), last=0)
    m.box(WHITE, (0, -.046, .474), (w-.016, 1.988, .222), .048)
    m.box(SHELL, (0, -.304, .578), (w+.029, 1.548, .14), .056)
    m.box(WHITE, (0, .35, .647), (w+.052, .294, .081), .035, 1)
    m.box(fabric, (0, -.648, .652), (w+.045, .505, .035), .014)
    m.print(partial(woven, fabric, WHITE), (0, -.648, .671), w-.011, .479, (-90, 0, 0), 1)
    for side in (-1, 1):
        m.box(fabric, (side*(w/2+.026), -.648, .496), (.027, .505, .32), .009, 1)
        for y in (-.863, -.441):
            m.box(WHITE, (side*(w/2+.041), y, .496), (.007, .019, .309), last=0)
    m.solid("bett", (0, 0, .329), (w+.043, 2.14, .658))
    m.solid("kopfteil", (0, .983, .913), (w+.107, .157, .51))


def pillow(m):
    """Seat the lower seam slightly inside the mattress, pivot on its upper surface."""
    cushion(m, WHITE, (0, .063, .032), (.724, .422, .176), 14)


def throw_pillow(m):
    """Use the same mattress datum as the white pillow."""
    cushion(m, CORAL, (0, -.068, .072), (.408, .261, .141), 34)
    for x in (-.13, .13):
        m.box(PEACH, (x, -.151, .19), (.034, .236, .009), last=1, turn=(34, 0, 0))
    m.disk(GOLD, (0, -.146, .193), .025, .013, "y", sides=12, last=0)


def nightstand(m):
    for x in (-.219, .219):
        for y in (-.171, .171):
            m.tube(CEDAR, [(x, y, .01), (x*.85, y*.86, .208)], .028, 1)
            m.disk(BRASS, (x, y, .018), .03, .036, sides=8, last=0)
        m.box(OAK, (x, 0, .331), (.042, .42, .391), .009, 1)
    m.box(HONEY, (0, 0, .545), (.532, .465, .05), .01)
    m.box(OAK, (0, 0, .438), (.464, .406, .166), last=1)
    m.box(HONEY, (0, 0, .156), (.466, .41, .042), last=1)
    m.box(PETROL, (0, -.212, .439), (.424, .039, .135), .014, 1)
    m.disk(BRASS, (0, -.247, .439), .027, .047, "y", sides=12, last=0)
    m.box(OAK, (0, 0, .283), (.49, .425, .523), first=2)
    m.solid("schrank", (0, 0, .285), (.52, .45, .57))


def lamp(m):
    m.disk(BRONZE, (0, 0, .018), .102, .036, sides=16, last=1)
    m.lathe(SEA, (0, 0, 0), [(.083, .025), (.107, .065), (.11, .131),
                            (.073, .19), (.035, .211), (.03, .299)], 16)
    for z, r in ((.05, .103), (.123, .113), (.145, .103), (.225, .036)):
        m.disk(GOLD, (0, 0, z), r, .014, sides=16, last=0)
    m.lathe(BULB, (0, 0, 0), [(.186, .245), (.132, .47)], 24)
    for z, r in ((.245, .188), (.465, .135)):
        m.disk(BRASS, (0, 0, z), r, .015, sides=24, last=1)
    for i in range(12):
        c, s = cos(tau*i/12), sin(tau*i/12)
        m.tube(SHELL, [(.186*c, .186*s, .247), (.132*c, .132*s, .462)], .003, 0, sides=4)


def rug(m):
    m.box(NAVY, (0, 0, .006), (1.856, 1.41, .012), .004)
    m.print(partial(woven, PETROL, FOAM), (0, 0, .013), 1.844, 1.397, (-90, 0, 0))
    for side in (-1, 1):
        m.box(SHELL, (side*.94, 0, .006), (.031, 1.405, .008), last=1)
        for i in range(28):
            m.print(SHELL, (side*.964, i*.05-.677, .008), .044, .017, (-90, 0, 0), 0)


def chair(m):
    """Low armchair with a 47 cm padded seat and clear space for the legs."""
    m.box(WALNUT, (0, 0, .305), (.692, .638, .109), .02)
    cushion(m, SEA, (0, -.028, .348), (.657, .626, .122))
    cushion(m, PETROL, (0, .354, .664), (.739, .624, .151), 79)
    for side in (-1, 1):
        x = side*.323
        for y in (-.252, .252):
            m.tube(CEDAR, [(x, y, .017), (x*.85, y*.76, .308)], .041, 1)
            m.disk(BRASS, (x, y, .023), .043, .046, sides=8, last=0)
        m.box(HONEY, (side*.35, 0, .625), (.087, .631, .055), .016, 1)
        m.box(OAK, (side*.35, -.219, .457), (.066, .068, .291), .009, 1, (-6, 0, 0))
        m.box(OAK, (side*.35, .229, .457), (.066, .068, .291), .009, 1, (6, 0, 0))
        m.disk(MINT, (side*.109, .233, .769), .017, .095, "y", 10, 0)
    m.box(OAK, (0, 0, .156), (.601, .49, .312), first=2)
    m.solid("sessel", (0, .018, .492), (.774, .708, .984))


def table(m):
    m.disk(WALNUT, (0, 0, .511), .333, .067, sides=24)
    m.disk(HONEY, (0, 0, .546), .328, .022, sides=24)
    m.disk(GOLD, (0, 0, .528), .336, .009, sides=24, last=1)
    for i in range(3):
        c, s = cos(tau*i/3), sin(tau*i/3)
        m.tube(CEDAR, [(.244*c, .244*s, .012), (.147*c, .147*s, .498)], .032, 1)
        m.disk(BRASS, (.244*c, .244*s, .024), .034, .048, sides=8, last=0)
    m.box(OAK, (0, 0, .25), (.145, .145, .5), first=2)
    m.solid("tisch", (0, 0, .2785), (.604, .604, .557))
