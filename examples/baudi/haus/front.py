"""Glazed shopfront and free-hanging porch. The two door leaves travel on Y=0."""

from bau import wall
from werkstoffe import esche, falz, spiegelung


def window(m, side, start, end, bays, top):
    """Continuous sills stop players. Only the mullions and transoms block eye-level rays."""
    width, mid = end-start, side*(start+end)/2
    key = f"fenster_{side}_{bays}"
    wall(m, key, mid-width/2, mid+width/2, .185, .50, 0, .51, "navy")
    wall(m, key+"_oben", mid-width/2, mid+width/2, .275, .38, top-.91, top, "glass")
    for j in range(1, bays):
        x = side*(start+width*j/bays)
        wall(m, key+f"_{j}", x-.054, x+.054, .205, .45, .51, top-.91, "navy")
    if m.lod == 2:
        return
    m.images["himmel"] = spiegelung()
    m.panel("himmel", (mid, .264, top-.455), width, .86, repeat=(bays, 1))
    m.panel("himmel", (mid, .396, top-.455), width, .86, (0, 0, 180), repeat=(bays, 1))
    for z, h, depth, paint in ((.287, .32, .33, "petrol"), (.511, .07, .352, "gold"),
                                (top-.92, .109, .228, "navy"), (top-.047, .094, .312, "navy")):
        m.box(paint, (mid, .34, z), (width, depth, h))
    for j in range(1, bays):
        x = side*(start+width*j/bays)
        m.box("navy", (x, .33, top-.46), (.098, .24, .92))
        if not m.lod:
            m.box("steel", (x, .195, (top+.56)/2), (.033, .027, top-.56))
    if m.lod == 0:
        m.box("silver", (mid, .345, .616), (width, .065, .049))
        for j in range(bays):
            x = side*(start+width*(j+.5)/bays)
            for dx in (-.18, 0, .18):
                m.box("mist", (x+dx, .32, 1.126), (.115, .018, .046))


def pier(m, side, start, end, height):
    x, w = side*(start+end)/2, end-start
    key = f"holz_{side}_{start}"
    wall(m, key, x-w/2, x+w/2, -.09, .535, 0, height, "ash")
    m.box("navy", (x, .223, .236), (w+.06, .701, .472))
    if m.lod == 2:
        return
    m.images["lamellen"] = esche()
    m.panel("lamellen", (x, -.106, (height+.44)/2), w, height-.44, repeat=(w/1.82, 2))
    m.panel("lamellen", (x, .551, (height+.44)/2), w, height-.44, (0, 0, 180), repeat=(w/1.82, 2))
    for sign in (-1, 1):
        m.box("navy", (x+sign*(w/2-.038), .201, height/2), (.078, .719, height))
    if m.lod == 0:
        m.box("gold", (x, .209, .483), (w+.017, .749, .074))
        for dx in (-.3, .3):
            m.box("oak", (x+dx*w, -.16, (height+.53)/2), (.054, .10, height-.53))


def wing(m, side):
    window(m, side, 7.72, 26.48, 8, 4.58)
    pier(m, side, 26.48, 28, 7.64)
    wall(m, f"fries_{side}", side*17.1-9.38, side*17.1+9.38, .06, .50, 4.58, 7.64)
    m.box("petrol", (side*17.1, .02, 6.17), (18.76, .13, 2.82))
    m.box("gold", (side*17.1, -.076, 4.67), (18.76, .384, .178))
    if m.lod < 2:
        m.images["falz"] = falz()
        m.panel("falz", (side*17.1, -.059, 6.17), 18.76, 2.8, repeat=(7, 1))
        m.box("navy", (side*17.1, .03, 7.608), (18.76, .295, .183))
        m.box("white", (side*17.1, -.135, 4.802), (18.76, .154, .071))
    if m.lod == 0:
        for i in range(1, 8):
            x = side*(7.72+2.345*i)
            m.box("petrol", (x, .53, 5.89), (.094, .116, 2.59))
        m.box("oak", (side*17.1, .54, 4.656), (18.76, .169, .139))


def canopy(m):
    """Keep the leading edge and its bright soffit clear of the forecourt."""
    m.solid("vordach", (0, -.75, 3.608), (13.5, 2.34, .54))
    m.slab("honey", (0, -.75, 3.619), (13.51, 2.34, .488), .26)
    m.slab("gold", (0, -.751, 3.74), (13.524, 2.359, .268), .256)
    if m.lod == 2:
        return
    m.slab("navy", (0, -.75, 3.434), (13.397, 2.31, .226), .254)
    m.slab("ash", (0, -.75, 3.349), (13.17, 2.19, .082), .19)
    for x in (-5.58, -3.09, -.96, .96, 3.09, 5.58):
        m.box("white", (x, -.807, 3.29), (.115, 1.693, .044))
    if m.lod == 0:
        for i in range(1, 10):
            m.box("oak", (0, -.15*i, 3.309), (12.952, .044, .024))
        for s in (-1, 1):
            m.rail("steel", [(s*5.87, -1.683, 3.86), (s*5.87, -.28, 5.025)], .036)
            m.disc("navy", (s*5.87, -.277, 5.026), .115, .109, "+y", 12)


def front(m):
    for s in (-1, 1):
        wing(m, s)
        window(m, s, 2.515, 5.6, 2, 3.24)
        pier(m, s, 5.6, 7.72, 7.64)
        m.box("navy", (s*2.566, .331, 1.615), (.132, .283, 3.23))
        m.solid(f"leibung_{s}", (s*2.566, .331, 1.615), (.132, .283, 3.23))
        if m.lod < 2:
            m.box("gold", (s*2.573, .173, 1.618), (.065, .04, 3.18))
            m.box("gold", (s*6.267, -.19, 5.822), (.14, .26, 4.766))
    wall(m, "portal", -5.6, 5.6, .077, .52, 3.24, 7.64, "petrol")
    m.box("navy", (0, -.033, 5.948), (12.543, .486, 4.462))
    m.box("petrol", (0, -.246, 5.957), (12.305, .136, 4.301))
    m.box("gold", (0, -.03, 8.182), (12.692, .65, .143))
    m.box("navy", (0, .067, 3.259), (10.59, .484, .118))
    if m.lod < 2:
        m.box("white", (0, -.314, 4.24), (10.99, .053, .038))
        m.box("white", (0, -.314, 7.67), (10.99, .053, .038))
        m.box("ink", (0, -.184, 3.24), (.41, .105, .121))
        m.box("turquoise", (0, -.241, 3.243), (.237, .024, .031))
    canopy(m)
