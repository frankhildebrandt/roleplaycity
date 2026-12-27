"""Roof-mounted air handlers and wall-mounted safety fittings."""

from math import cos, radians, sin


def luefter(m):
    """Two axial fans, a service hatch and an intake grille on a sprung plinth."""
    m.box("slate", (0, 0, .11), (3.27, 1.607, .22))
    m.box("silver", (0, 0, .574), (3.46, 1.756, .786), .038)
    m.box("steel", (0, 0, .959), (3.556, 1.837, .093))
    for x in (-.834, .834):
        m.disc("navy", (x, 0, 1.018), .682, .054, sides=28)
        if m.lod == 2:
            continue
        m.disc("slate", (x, 0, 1.046), .545, .035, sides=20)
        m.ring("silver", (x, 0, 1.074), .638, .594, sides=24)
        for i in range(6):
            a = radians(i*60)
            m.box("graphite", (x+.301*cos(a), .301*sin(a), 1.086), (.488, .133, .036),
                  turn=(0, 0, i*60+17))
        m.disc("silver", (x, 0, 1.115), .137, .083, sides=16)
        if m.lod == 0:
            for r in (.273, .416, .553):
                m.ring("steel", (x, 0, 1.154), r, r-.023, sides=24)
            for i in range(3):
                m.box("steel", (x, 0, 1.139), (1.317, .031, .021), turn=(0, 0, i*60))
    if m.lod < 2:
        for s in (-1, 1):
            m.box("slate", (-.428, s*.883, .57), (2.31, .035, .572))
            m.box("cream", (1.184, s*.883, .57), (.814, .041, .629))
            if m.lod == 0:
                for i in range(6):
                    m.box("steel", (-.438, s*.906, .346+i*.09), (2.29, .046, .044))
                m.box("gold", (1.102, s*.914, .645), (.261, .035, .148))


def loescher(m):
    """The mounting bracket is flush to a wall. The extinguisher carries a matching red plaque."""
    m.box("wine", (0, -.051, .313), (.206, .102, .521))
    m.disc("poppy", (0, -.162, .278), .122, .556, sides=20)
    m.box("navy", (0, -.158, .641), (.269, .092, .06))
    m.box("poppy", (0, -.024, 1.236), (.407, .048, .408))
    if m.lod == 2:
        return
    m.disc("wine", (0, -.162, .025), .131, .049, sides=16)
    m.disc("silver", (0, -.162, .576), .063, .105, sides=16)
    m.box("white", (0, -.272, .332), (.145, .036, .153))
    m.box("white", (0, -.053, 1.219), (.103, .026, .179))
    m.box("white", (0, -.053, 1.34), (.133, .026, .034))
    m.rail("rubber", [(.036, -.161, .579), (.163, -.158, .547), (.189, -.157, .429),
                      (.137, -.164, .216)], .017)
    if not m.lod:
        m.disc("gold", (0, -.22, .58), .046, .061, "+y", 14)
        m.disc("white", (0, -.251, .58), .032, .019, "+y", 14)
        for i in range(3):
            m.box("wine", (0, -.291, .309+i*.025), (.107, .008, .008))
        m.rail("white", [(.041, -.057, 1.298), (.101, -.057, 1.267), (.119, -.057, 1.161)], .013)
