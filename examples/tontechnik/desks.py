"""Two control rooms, a walnut broadcast desk and a compact blue editing station."""

from examples.glow import screen
from examples.restaurant.model import Model

from .console import console
from .finishes import BLACK, BLUE, BRASS, CORAL, GOLD, IVORY, MAPLE, MINT, RUBBER, SILVER, SLATE, STEEL, WALNUT, mount
from .screens import analyser, arrangement


def speaker(m, x, y, cone):
    """Toe the monitors in symmetrically, with a foam pad and recessed tweeter."""
    box = Model(m.lod)
    box.box(RUBBER, (0, 0, .012), (.223, .18, .024), .005)
    box.box(BLACK, (0, 0, .214), (.247, .207, .38), .018)
    box.disc(cone, (0, -.116, .161), .084, .013 if m.near else .027, "+y", 28)
    if m.near:
        box.disc(RUBBER, (0, -.106, .161), .1, .012, "+y", 28)
        box.disc(RUBBER, (0, -.106, .312), .047, .013, "+y", 20)
        box.disc(SILVER, (0, -.114, .312), .022, .006, "+y", 16)
        box.disc(BLACK, (0, -.124, .161), .035, .014, "+y", 20)
        box.box(MINT, (0, -.105, .052), (.033, .005, .006))
    if m.fine:
        box.disc(SLATE, (0, .1035, .286), .046, .007, "+y", 18)
        box.disc(RUBBER, (0, .108, .286), .036, .005, "+y", 18)
        box.box(SLATE, (0, .106, .125), (.122, .007, .111), .002)
        for u in (-.03, .03):
            box.disc(STEEL, (u, .112, .14), .013, .011, "+y", 10)
    mount(m, box, (x, y, .946), yaw=-12 if x > 0 else 12)


def display(m, x, y, width, art):
    height = (width-.03)*9/16+.03
    m.box(STEEL, (x, y+.024, 1.029), (.077, .043, .176), .006)
    m.framed(RUBBER, (x, y, .991+height/2), (width, .046, height),
             screen(art), (width-.03, height-.03), .007)
    if m.near:
        m.box(BLACK, (x, y, .954), (.276, .16, .016), .006)
        m.box(SLATE, (x, y+.031, 1.172), (.175, .046, .204), .01)
        m.box(MINT, (x+width/2-.041, y-.024, 1), (.019, .003, .005))
    if m.fine:
        m.rail(RUBBER, [(x+.048, y+.044, 1.147), (x+.055, y+.096, 1.076),
                        (x+.12, y+.119, .96), (x+.24, y+.10, .91)], .006, .023, 6)
        for i in range(-3, 4):
            m.box(RUBBER, (x+i*.018, y+.055, 1.221), (.008, .004, .064))


def supports(m, w, d, large):
    """Leave a knee well between equipment bays or the smaller desk's T legs."""
    m.box(BLACK, (0, d/2-.115, .603), (w-.39, .091, .218), .012)
    for s in (-1, 1):
        x = s*(w/2-.237)
        if large:
            m.box(RUBBER, (x, .012, .038), (.334, .662, .076), .01)
            m.box(WALNUT, (x, .012, .383), (.381, .731, .614), .02)
            m.box(BLACK, (x, -.356, .383), (.325, .025, .571), .01)
            if m.near:
                for i in range(4):
                    z = .197+.133*i
                    m.box(SLATE, (x, -.372, z), (.295, .01, .119))
                    m.box(RUBBER, (x, -.38, z), (.202, .009, .038))
                    m.box(MINT if i != 2 else CORAL, (x+.124, -.379, z), (.016, .006, .009))
        else:
            m.box(SLATE, (x, 0, .027), (.134, .758, .054), .011)
            h = .594 if m.near else .636
            m.box(BLUE, (x, .06, .054+h/2), (.099, .218, h), .012)
            if m.near:
                m.box(STEEL, (x+s*.051, .056, .352), (.009, .114, .532), .004)
                m.box(BLACK, (x, .012, .669), (.124, .701, .042), .008)


def desk(m, large):
    w, d = (2.38, 1.03) if large else (1.98, .88)
    wood = WALNUT if large else BLUE
    lip = MAPLE if large else SILVER
    y = d/2-.16
    m.solid("desk", (0, 0, .4), (w-.06, d-.06, .80))
    bridge = .58 if large else .62
    m.solid("bridge", (0, y-.03, .8+bridge/2), (w-.14, .30, bridge))
    supports(m, w, d, large)
    m.box(wood, (0, 0, .722), (w, d, .064), .018)
    m.box(BLACK, (0, y, .919), (w-.076, .299, .054), .01)
    m.box(SLATE, (0, y+.052, .823), (w-.234, .156, .138), .009)
    m.box(RUBBER, (0, -d/2+.065, .785), (w-.055, .125, .062), .018)
    width, length = (2.142, .57) if large else (1.723, .469)
    centre = -.093 if large else -.064
    console(m, width, length, centre, 24 if large else 16)
    for side in (-1, 1):
        x = side*(width/2+.036)
        m.box(wood, (x, centre, .804), (.072, length+.006, .17), .014, (8, 0, 0))
        if m.near:
            m.box(lip, (x, centre-.012, .89), (.042, length-.035, .011), .005, (8, 0, 0))
        speaker(m, side*(w/2-.208), y, GOLD if large else IVORY)
    if large:
        display(m, -.349, y, .681, arrangement)
        display(m, .349, y, .681, analyser)
    else:
        display(m, 0, y, .744, arrangement)
    if m.near:
        m.box(BRASS if large else SILVER, (0, -d/2, .72), (w-.071, .008, .014))
        m.box(lip, (0, y-.15, .925), (w-.163, .008, .012))
        m.box(BLACK, (0, centre+.16, .78), (width-.076, .168, .083))
