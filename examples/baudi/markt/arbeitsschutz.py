"""Hard hats, reflective waistcoats on hangers and boxed safety boots."""

from functools import lru_cache

from printshop import (BLUE, DARK, DEEP, GOLD, ICE, INK, LIME, PETROL, RED, SILVER, STEEL, WHITE,
                       canvas, label)
from rack import carton, stock


@lru_cache
def reflective(tone):
    image, d = canvas(160, 160, tone)
    for x in (20, 118):
        d.rectangle((x, 0, x + 22, 111), ICE)
        d.rectangle((x, 119, x + 22, 159), ICE)
    for y in (70, 123):
        d.rectangle((0, y, 159, y + 15), SILVER)
        d.line((0, y + 3, 159, y + 3), WHITE, 3)
    for x in (6, 90):
        d.rounded_rectangle((x, 95, x + 63, 117), 4, tone, outline=DARK)
        d.line((x + 2, 102, x + 61, 102), DARK, 2)
    d.rectangle((77, 0, 83, 159), INK)
    for y in range(0, 160, 5):
        d.line((78, y, 82, y), SILVER)
    return image


def vest(m, x, tone):
    with m.frame((x, 1.294, .183)):
        m.box(tone, (0, .299, 0), (.609, .598, .047), front=reflective(tone))
        for s in (-1, 1):
            with m.frame((s * .157, .693, 0), roll=12 * s):
                m.box(tone, (0, 0, 0), (.241, .264, .046))
                m.box(ICE, (s * .028, 0, .024), (.073, .256, .009))
        m.box(DARK, (0, .903, 0), (.02, .293, .018))
        if not m.lod:
            for s in (-1, 1):
                m.bar(STEEL, (0, .884, -.023), (s * .284, .792, -.023), .012, 6)


def hat(m, x, tone):
    rings = ((0, .176), (.103, .155), (.184, .103), (.208, .044))
    if m.lod:
        rings = (rings[0], rings[2], rings[3])
    with m.frame((x, .821, .397)):
        m.profile(tone, (0, 0, 0), rings, 14, stretch=(1, 1.127))
        m.disc(tone, (0, .016, .038), .186, .031, 14, stretch=(1, 1.286))
        if not m.lod:
            m.box(tone, (0, .188, 0), (.047, .072, .243))
            m.panel(label("B", PETROL, WHITE, (32, 32)), (0, .063, .197), .06, .06)


def workwear(m, side):
    for i in range(4):
        carton(m, ((i - 1.5) * .59, .465, .392), (.542, .43, .509), DEEP,
               label(f"S 3   /   {40 + i + 2 * side}", PETROL, WHITE, (164, 96)))
    for i in range(5):
        hat(m, (i - 2) * .475, (GOLD, WHITE, RED, BLUE, GOLD)[(i + side) % 5])
    m.box(DARK, (0, 2.327, .182), (2.49, .041, .041))
    for i in range(3):
        tone = (RED, LIME, GOLD)[(i + side) % 3]
        if m.lod == 2:
            m.box(tone, ((i - 1) * .802, 1.69, .149), (.603, .79, .062), front=reflective(tone))
        else:
            vest(m, (i - 1) * .802, tone)


def arbeitsschutz(m):
    stock(m, "Arbeitsschutz   /   Warnwesten", (.25, .821, 1.168), workwear,
          (("Sicherheitsschuhe", "54,95"), ("Schutzhelm", "16,90"), ("Warnweste", "6,95")), peg=True)
