"""Copper cable drums, sockets, lamps and a pendant sample rail."""

from printshop import (BIRCH, BLACK, BLUE, DARK, DEEP, GOLD, ICE, OAK, PAPER, PETROL, RED, SILVER,
                       STEEL, WHITE, label, wood)
from rack import FOUR, THREE, carton, stock


def spool(m, x, y, color):
    with m.frame((x, y, .377), pitch=90):
        m.disc(color, (0, 0, 0), .217, .391, 14)
        for side in (-1, 1):
            m.disc(BIRCH, (0, .218 * side, 0), .266, .044, 18, top=wood())
        m.disc(DARK, (0, .239, 0), .082, .026, 10)
        if m.lod == 0:
            m.disc(SILVER, (0, .253, 0), .045, .008, 10, top=BLACK)
            for i in range(4):
                m.disc(color, (0, (i - 1.5) * .084, 0), .231, .022, 12)
    m.panel(label("50 m", color, WHITE, (80, 48)), (x, y + .143, .622), .194, .092)


def electric(m, side):
    for i in range(4):
        x = (i - 1.5) * .592
        if m.lod == 2:
            m.box(OAK, (x, .517, .391), (.536, .534, .484))
        else:
            spool(m, x, .518, (RED, DARK, PETROL, BLUE)[(i + side) % 4])
        carton(m, (x, 1.23, .373), (.519, .46, .504), BLUE,
               label("KABEL" if side else "230 V", DEEP, WHITE, (128, 96)))
    for i in range(8):
        x = (i - 3.5) * .292
        m.box(ICE if i < 4 else DARK, (x, 1.995, .159), (.247, .446, .117))
        if not m.lod:
            for y in (1.895, 2.099):
                m.bar(SILVER, (x, y, .211), (x, y, .241), .085, 12)
                for s in (-1, 1):
                    m.bar(BLACK, (x + .034 * s, y, .238), (x + .034 * s, y, .246), .012, 6)
    if m.lod == 0:
        m.box(SILVER, (0, 2.01, .068), (2.4, .405, .061))


def kabel(m):
    stock(m, "Kabel   /   Steckdosen", THREE, electric,
          (("Kabelrolle", "39,90"), ("Verlängerung", "14,95"), ("Doppelsteckdose", "7,90")), peg=True)


def shade(m, at, color):
    """Enamel pendant with contrasting rim, socket and a warm diffuser."""
    with m.frame(at):
        if m.lod == 2:
            m.profile(color, (0, 0, 0), ((0, .222), (.271, .063)), 12)
            return
        m.profile(color, (0, 0, 0), ((0, .222), (.042, .22), (.191, .087), (.22, .074)), 18)
        m.disc(PAPER, (0, -.006, 0), .207, .018, 18)
        m.disc(DARK, (0, .247, 0), .061, .07, 12)
        if m.lod == 0:
            m.disc(GOLD, (0, .026, 0), .225, .017, 18)
            m.profile(WHITE, (0, -.07, 0), ((0, .021), (.025, .049), (.067, .055)), 10)


def lights(m, side):
    for i in range(4):
        x = (i - 1.5) * .595
        tint = (PETROL, GOLD, ICE, RED)[(i + side) % 4]
        y = 1.683 - .238 * ((i + side) % 2)
        m.bar(BLACK, (x, 2.406, .39), (x, y + .263, .39), .009)
        shade(m, (x, y, .39), tint)
        for s in (-1, 1):
            carton(m, (x + s * .139, .474, .433), (.258, .448, .34), tint,
                   label("LED", DEEP, WHITE, (80, 128)))
        if m.lod < 2:
            m.disc(DARK, (x, .859, .435), .137, .078, 12)
            m.disc(STEEL, (x, .941, .435), .063, .095, 10)
            m.profile(PAPER, (x, .985, .435), ((0, .06), (.119, .123), (.194, .10), (.232, .04)), 14)


def leuchten(m):
    stock(m, "Leuchten   /   LED", FOUR[:2], lights,
          (("LED E27", "4,95"), ("Pendellampe", "29,90")), peg=True)
