"""Low white pickets and the pink beach roses that catch the wind on the island."""

from math import cos, sin, tau

import greenware as gw

from finishes import LINEN, MILK, SAGE, SUN, WHITE


def picket(m, x, height):
    outline = [(-.054, .083), (.054, .083), (.054, height-.079), (0, height), (-.054, height-.079)]
    vertices = [(x+u, y, z) for y in (-.058, -.024) for u, z in outline]
    faces = [(0, 1, 2), (0, 2, 4), (2, 3, 4), (5, 7, 6), (5, 9, 7), (7, 9, 8)]
    if m.fine:
        for i in range(5):
            j = (i+1) % 5
            faces += [(j, i, i+5), (j, i+5, j+5)]
    m.put(WHITE, gw.mesh(vertices, faces, crease_deg=28))


def fence(m):
    m.solid("pickets", (0, 0, .391), (2.394, .124, .782))
    for sign in (-1, 1):
        x = sign*1.14
        m.box(MILK, (x, 0, .405), (.096, .112, .81))
        if m.near:
            m.box(SAGE, (x, 0, .82), (.118, .132, .02))
            m.box(WHITE, (x, 0, .845), (.116, .13, .03))
    for z in (.211, .532):
        m.box(LINEN, (0, 0, z), (2.184, .048, .089))
    if m.near:
        for i in range(-5, 6):
            picket(m, i*.195, .694+.107*(i/5)**2)
    else:
        for i in range(-5, 6):
            for y, angle in ((-.058, 0), (-.024, 180)):
                m.panel(WHITE, (i*.195, y, .401), .108, .634, (0, 0, angle))


def flower(m, position, tilt, radius, colour):
    """Five rounded petals rise from a single cup with a small centre."""
    if not m.fine:
        points = [(radius*cos(i*tau/6), radius*sin(i*tau/6), 0) for i in range(6)]
        m.put(colour, gw.mesh(points, [(0, i, i+1) for i in range(1, 5)], at=position, turn=tilt))
        return
    profile = []
    for i in range(15):
        a = i*tau/15
        r = radius*(.66 if i%3 == 0 else 1)
        profile.append((r*cos(a), r*sin(a), r*.31))
    vertices = [(0, 0, 0)] + profile
    petals = [(0, 1+i, 1+(i+1)%15) for i in range(15)]
    m.put(colour, gw.mesh(vertices, petals, at=position, turn=tilt))
    heart = [(u*.34, v*.34, radius*.259) for u, v, _ in profile[1::3]]
    m.put(SUN, gw.mesh(heart, [(0, 1, 2), (0, 2, 3), (0, 3, 4)], at=position, turn=tilt))


def roses(m):
    m.solid("hedge", (0, 0, .364), (2.22, .779, .728))
    if not m.near:
        m.oval("#47643D", (0, 0, .354), (1.376, .584, .496), sides=6)
        for i in (-1, 1):
            m.oval("#65833F", (i*.686, .025, .591), (.704, .434, .424), sides=6)
        return
    for i, x in enumerate((-.857, -.276, .32, .844)):
        crown = (.608, .734, .643, .525)[i]
        m.oval("#345838", (x, .038, .341), (.501, .445, .404), (0, i*13, i*27), 6)
        if not m.fine:
            m.oval("#638747", (x, 0, crown), (.522, .562, .392), (0, 11, i*34), 6)
            for sign in (-1, 1):
                colour = "#EC6F99" if (i+sign)%3 else "#FBC4D1"
                flower(m, (x-.087*sign, sign*.407, crown+.209), (-sign*53, i*11, 0), .119, colour)
            continue
        for sign in (-1, 1):
            light = ("#70914D", "#517642")[(i+sign+1)//2 % 2]
            m.oval(light, (x-.028*sign, sign*.144, crown-.093), (.456, .391, .337),
                   (sign*14, -i*13, i*37), 6)
            pink = ("#FA9DAB", "#E8426F", "#CD2D67", "#FBCCCA")[(i+sign)%4]
            m.oval("#84A554", (x+.033, .115*sign, crown+.132), (.253, .224, .155),
                   (15, 21, i*38), 6)
            flower(m, (x-.121*sign, sign*.305, crown+.177), (-sign*45, i*13, 9), .102, pink)
            flower(m, (x+.137, sign*.442, crown-.021), (-sign*74, 11, -11), .084, "#F46885")
            flower(m, (x+.122, sign*.156, crown+.261), (-sign*26, 19, 13), .078, "#FFE0D5")
            flower(m, (x-.172, sign*.437, crown-.112), (-sign*68, -21, 22), .076, pink)


def trellis(m):
    """Keep the back of the laths against the brick and the climbing stems in front."""
    for x in (-.777, 0, .777):
        m.box(LINEN, (x, -.026, 1.512), (.062, .052, 2.376))
    for z in (.373, 1.456, 2.54):
        m.box(MILK, (0, -.076, z), (1.824, .048, .058))
    if m.fine:
        for i in (-2, -1, 1, 2):
            m.box(LINEN, (i*.259, -.024, 1.505), (.047, .048, 2.362))
        for z in (.734, 1.095, 1.817, 2.178):
            m.box(MILK, (0, -.075, z), (1.775, .046, .044))
        m.rail("#58622D", [(-.236, -.116, .003), (-.389, -.128, .677), (.137, -.125, 1.518),
                           (.368, -.127, 2.053), (.718, -.128, 2.579)], .024, sides=6)
        m.rail("#58622D", [(-.185, -.101, .946), (-.611, -.118, 1.528),
                           (-.691, -.116, 2.087), (-.163, -.126, 2.605)], .017, sides=5)
    leaves = [(-.312, .558), (-.128, .991), (-.578, 1.48), (.13, 1.52),
              (-.674, 1.942), (.398, 2.026), (.669, 2.435), (-.351, 2.417)]
    if not m.near:
        leaves = leaves[::2]+[leaves[-3]]
    for i, (x, z) in enumerate(leaves):
        m.oval("#688D45" if i%2 else "#39633E", (x, -.149, z), (.239, .113, .369),
               (0, 27 if i%3 else -22, 0), 6 if m.near else 5)
        if m.fine:
            m.oval("#87A050", (x-.126, -.159, z+.112), (.144, .124, .161), (11, 13, 17), 6)
            flower(m, (x-.122, -.261, z+.139), (62, -17, -19), .09, "#FBF2D8")
            flower(m, (x+.023, -.237, z+.061), (83, 11, 24), .103, "#CD72AD")
            flower(m, (x-.059, -.242, z-.094), (76, 8, 24), .063, "#F9B8C2")
        elif m.near:
            flower(m, (x, -.248, z+.072), (73, 0, (i%3-1)*21), .093, "#E092B7")
