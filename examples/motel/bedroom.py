"""Birch and upholstered furniture. Beds point towards -Y, with the headboard at +Y."""

from functools import partial
from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle, profile_rounded_rect

import finishes
from examples.glow import lamp as illuminated
from palette import (BRASS, BRONZE, CEDAR, CORAL, FOAM, GOLD, HONEY, MINT, NAVY, OAK,
                     PEACH, PETROL, SEA, SHELL, WALNUT, WHITE)
from surfaces import woven
from turning import turned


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
    cover = partial(finishes.weave, fabric)
    cotton = partial(finishes.weave, WHITE)
    m.box(finishes.VENEER, (0, 0, .246), (w, 2.084, .193), .024)
    m.box(HONEY, (0, 0, .336), (w+.032, 2.104, .064), .017, 1)
    m.box(finishes.BIRCH, (0, 1.019, .699), (w+.124, .096, .918), .029)
    m.box(cover, (0, .954, .852), (w+.038, .09, .493), .034)
    m.box(GOLD, (0, .956, 1.117), (w+.081, .085, .022), last=1)
    for i in range(-3, 4):
        m.disk(accent, (i*w*.139, .906, .923), .017, .015, "y", 16, 0)
    for x in (-w/2+.102, w/2-.102):
        for y in (-.936, .891):
            m.box(WALNUT, (x, y, .102), (.095, .096, .136), .009, 0)
            m.box(WALNUT, (x, y, .085), (.095, .096, .17), first=1)
            m.box(BRASS, (x, y, .023), (.101, .102, .046), .004, 0)
    for cloth, y, z, extra, d, h, radius, last in (
        (cotton, -.046, .474, -.016, 1.988, .222, .048, 2),
        (partial(finishes.weave, SHELL), -.304, .578, .029, 1.548, .14, .056, 2),
        (cotton, .35, .647, .052, .294, .081, .035, 1),
    ):
        panel = gw.box(w+extra, d, h, at=(0, y, z))
        m.put(cloth, gw.bevel(panel, radius, segments=3), last=0)
        m.put(cloth, panel, first=1, last=last)
    m.box(fabric, (0, -.648, .653), (w+.045, .505, .036), .014, 1, top=partial(woven, fabric, WHITE))
    m.box(fabric, (0, -.648, .653), (w+.045, .505, .036), first=2)
    for side in (-1, 1):
        m.box(cover, (side*(w/2+.026), -.648, .496), (.027, .501, .32), .009, 1)
        for y in (-.863, -.441):
            m.box(WHITE, (side*(w/2+.041), y, .496), (.007, .019, .309), last=0)
    m.solid("bett", (0, 0, .329), (w+.043, 2.14, .658))
    m.solid("kopfteil", (0, .983, .913), (w+.107, .157, .51))


def pillow(m):
    """Seat the lower seam slightly inside the mattress, pivot on its upper surface."""
    upholstered(m, WHITE, (0, .063, .032), (.724, .422, .176), 14, SHELL)


def throw_pillow(m):
    """Use the same mattress datum as the white pillow."""
    upholstered(m, CORAL, (0, -.068, .072), (.408, .261, .141), 34, PEACH)
    m.put(GOLD, gw.cylinder(.017, .009, at=(0, -.145, .186), turn=(34, 0, 0), sides=16), last=0)


def leg(m, foot, shoulder, radius, ferrule, *, flare=1, last=1):
    """Align the foot cap with the splayed leg at its rim and sink the wood into it."""
    x, y = foot
    u, v, height = shoulder
    dx, dy = (u-x)/height, (v-y)/height
    m.disk(BRASS, (x+dx*ferrule, y+dy*ferrule, ferrule/2), radius+.004, ferrule,
           sides=16, last=0)
    for level, sides in enumerate((14, 7, 5)[:last+1]):
        start = ferrule*.6 if level == 0 else radius*(dx*dx + dy*dy)**.5
        path = [(x+dx*start, y+dy*start, start), shoulder]
        wood = gw.sweep(profile_circle(radius, sides=sides), path, scale=[1, flare])
        m.put(CEDAR, wood, first=level, last=level)


def nightstand(m):
    for x in (-.219, .219):
        for y in (-.171, .171):
            leg(m, (x, y), (x*.88, y*.89, .154), .028, .036)
        m.box(finishes.JOINERY, (x, 0, .331), (.042, .42, .391), .009, 1)
    m.box(finishes.BIRCH, (0, 0, .545), (.532, .465, .05), .01)
    m.box(OAK, (0, 0, .438), (.464, .406, .166), last=1)
    m.box(finishes.BIRCH, (0, 0, .156), (.466, .41, .042), last=1)
    m.box(PETROL, (0, -.212, .439), (.424, .039, .135), .014, 1)
    m.disk(BRONZE, (0, -.235, .439), .035, .012, "y", sides=20, last=0)
    m.disk(BRASS, (0, -.247, .439), .016, .029, "y", sides=16, last=0)
    m.oval(BRASS, (0, -.26, .439), (.028, .013, .028), 0, sides=16)
    m.box(OAK, (0, 0, .283), (.49, .425, .523), first=2)
    m.solid("schrank", (0, 0, .285), (.52, .45, .57))


def lamp(m):
    m.disk(BRONZE, (0, 0, .018), .102, .036, sides=24, last=1)
    turned(m, finishes.CELADON, [(.083, .016), (.101, .046), (.109, .072),
           (.111, .107), (.108, .134), (.096, .162), (.073, .19), (.047, .205),
           (.035, .217), (.03, .244), (.03, .299)], (0, 2, 4, 6, 8, 10), (0, 4, 8, 10))
    for z, r in ((.05, .105), (.123, .113), (.225, .036)):
        m.disk(GOLD, (0, 0, z), r, .012, sides=32, last=0)
    shade = illuminated(partial(finishes.weave, SHELL))
    m.lathe(shade, (0, 0, 0), [(.186, .245), (.132, .47)], 36)
    for z, r in ((.245, .188), (.465, .135)):
        m.disk(BRASS, (0, 0, z), r, .015, sides=36, last=0)
    for i in range(12):
        c, s = cos(tau*i/12), sin(tau*i/12)
        m.tube(SHELL, [(.186*c, .186*s, .247), (.132*c, .132*s, .462)], .003, 0, sides=4)


def rug(m):
    m.box(NAVY, (0, 0, .0065), (1.856, 1.41, .013), .004, top=partial(woven, PETROL, FOAM))
    for side in (-1, 1):
        m.box(SHELL, (side*.94, 0, .006), (.031, 1.405, .008), last=1)
        for i in range(56):
            length = .033+.008*sin(i*1.73)
            m.print(SHELL, (side*(.953+length/2), i*.025-.687, .005), length, .012, (-90, 0, 0), 0)


def upholstered(m, color, at, size, angle=0, seam=MINT):
    """Run a contrasting welt along the broadest ring of the woven cushion."""
    cushion(m, partial(finishes.weave, color), at, size, angle)
    width, depth, height = size
    outline = profile_rounded_rect(width, depth, min(width, depth)*.14, corner_steps=3)
    path = [(x, y, height/2) for x, y in outline]
    m.put(seam, gw.sweep(profile_circle(.004, sides=5), path, closed=True,
                         at=at, turn=(angle, 0, 0)), last=0)


def chair(m):
    """Low armchair with a 47 cm padded seat and clear space for the legs."""
    m.box(WALNUT, (0, 0, .305), (.692, .638, .109), .02)
    upholstered(m, SEA, (0, -.028, .348), (.657, .626, .122))
    upholstered(m, PETROL, (0, .354, .664), (.739, .624, .151), 79)
    for side in (-1, 1):
        x = side*.323
        for y in (-.252, .252):
            leg(m, (x, y), (x*.85, y*.76, .308), .041, .046)
        m.box(finishes.BIRCH, (side*.35, 0, .625), (.087, .631, .055), .016, 1)
        m.box(finishes.JOINERY, (side*.35, -.219, .457), (.066, .068, .291), .009, 1, (-6, 0, 0))
        m.box(finishes.JOINERY, (side*.35, .229, .457), (.066, .068, .291), .009, 1, (6, 0, 0))
        m.oval(MINT, (side*.109, .224, .769), (.019, .01, .019), 0, sides=12)
    m.box(OAK, (0, 0, .156), (.601, .49, .312), first=2)
    m.solid("sessel", (0, .018, .492), (.774, .708, .984))


def table(m):
    """Keep the inlaid surface at 557 mm and all three splayed legs at every distance."""
    turned(m, finishes.VENEER, [(.311, .478), (.325, .481), (.332, .489), (.333, .499),
           (.333, .535), (.33, .546), (.324, .553), (.315, .557)],
           (0, 2, 4, 7), (0, 7), sides=40, top=finishes.tabletop)
    m.disk(GOLD, (0, 0, .528), .336, .009, sides=40, last=0)
    for i in range(3):
        c, s = cos(tau*i/3), sin(tau*i/3)
        leg(m, (.244*c, .244*s), (.147*c, .147*s, .498), .031, .048, flare=1.32, last=2)
        m.disk(WALNUT, (.147*c, .147*s, .468), .057, .028, sides=16, last=0)
    m.solid("tisch", (0, 0, .2785), (.604, .604, .557))
