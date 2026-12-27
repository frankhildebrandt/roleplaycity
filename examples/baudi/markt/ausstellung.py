"""Low displays for the rental equipment and folding ladder ranges."""

from math import cos, radians, sin

from printshop import (AMBER, BIRCH, BLACK, BLUE, DARK, DEEP, GOLD, ICE, INK, OAK, PAPER, PETROL, RED,
                       SILVER, STEEL, WHITE, label, price, striped, wood)


def podium(m, name):
    m.box(DEEP, (0, .107, 0), (4.794, .214, 1.779), front=striped(), back=striped())
    m.box(OAK, (0, .228, 0), (4.82, .054, 1.811), top=wood(BIRCH))
    sign = label(name, PETROL, WHITE, (384, 96))
    m.box(DEEP, (0, .144, 0), (4.836, .246, 1.172), sides=sign)
    m.box(PETROL, (0, 1.701, -.729), (.123, 2.934, .104))
    m.box(PETROL, (0, 2.911, -.73), (2.152, .58, .139), front=sign, back=sign)
    if m.lod < 2:
        m.box(GOLD, (0, 3.216, -.73), (2.18, .042, .158))
        m.box(GOLD, (0, 2.621, -.73), (2.18, .042, .158))


def wheel(m, x, y, z, radius):
    m.bar(BLACK, (x - .057, y, z), (x + .057, y, z), radius, 16)
    m.bar(SILVER, (x - .064, y, z), (x + .064, y, z), radius * .62, 14)
    if not m.lod:
        m.bar(DARK, (x - .08, y, z), (x + .08, y, z), radius * .22)


def mixer(m):
    """Tilt the whole drum, keeping its loading mouth and reinforcing band concentric."""
    for x in (-.416, .416):
        wheel(m, x, .185, -.346, .185)
        m.rail(DEEP, [(x, .184, -.346), (x, .385, .289), (x, .032, .427)], .044)
        m.bar(PETROL, (x, .299, .043), (x, 1.008, .016), .05)
    m.bar(DARK, (-.547, .971, .016), (.578, .971, .016), .054)
    m.bar(STEEL, (-.495, .185, -.346), (.495, .185, -.346), .046)
    with m.frame((0, .976, 0), pitch=43):
        m.profile(AMBER, (0, 0, 0), ((-.429, .214), (-.259, .403), (.128, .428),
                                     (.438, .302), (.517, .249)), 22, top=INK)
        m.disc(DARK, (0, .521, 0), .258, .047, 22, top=BLACK)
        m.disc(GOLD, (0, .046, 0), .434, .066, 22)
        m.disc(PETROL, (0, -.439, 0), .179, .263, 16)
    if m.lod == 0:
        ring = [(.528, .971 + .243 * cos(radians(i)), .016 + .243 * sin(radians(i))) for i in range(0, 361, 30)]
        m.rail(DARK, ring, .026, 6)
        for i in range(0, 12, 4):
            m.bar(DARK, (.528, .971, .016), ring[i], .014)


def generator(m):
    m.box(DARK, (0, .358, 0), (.832, .517, .51))
    m.box(RED, (0, .632, 0), (.904, .128, .524))
    m.box(BLACK, (0, .353, .257), (.763, .329, .042))
    m.disc(DARK, (.181, .709, 0), .085, .047, 12)
    for x in (-.46, .46):
        m.rail(STEEL, [(x, .049, -.325), (x, .754, -.325), (x, .754, .325),
                       (x, .049, .325), (x, .049, -.325)], .037)
    for z in (-.325, .325):
        m.bar(STEEL, (-.465, .059, z), (.465, .059, z), .035)
    if not m.lod:
        for i in range(3):
            x = .023 + i * .129
            m.bar(BLUE, (x, .336, .276), (x, .336, .315), .056, 12)
        m.panel(label("3,2 kW", BLACK, WHITE), (-.194, .381, .281), .264, .096)


def mietpark(m):
    podium(m, "Mietpark")
    m.solid("stand", (0, .495, 0), (4.82, .99, 1.811))
    m.solid("mischer", (-1.099, 1.406, 0), (1.35, .829, 1.33))
    with m.frame((-1.099, .267, 0), yaw=-19):
        mixer(m)
    with m.frame((1.063, .267, .083), yaw=11):
        generator(m)
    if m.lod < 2:
        for x, item, amount in ((-1.11, "Mischer / Tag", "24,00"), (1.106, "Aggregat / Tag", "35,00")):
            m.box(DARK, (x, .423, .793), (.688, .306, .06), front=price(item, amount))


def ladder(m, height, count, color):
    """A-frame ladder with safety treads and a hinged top tray."""
    for side in (-1, 1):
        for x in (-.324, .324):
            m.bar(SILVER, (x, .038, .56 * side), (x, height, 0), .042, 8)
            m.box(DARK, (x, .056, side * .56), (.109, .112, .155))
        for i in range(1, count + 1):
            t = i / (count + 1)
            z = .56 * side * (1 - t)
            m.box(SILVER, (0, height * t, z), (.604, .054, .112), top=ICE)
            if not m.lod:
                m.box(DARK, (0, height * t + .027, z), (.56, .006, .047))
    m.box(color, (0, height, 0), (.813, .126, .276))
    if m.lod < 2:
        for x in (-.34, .34):
            m.box(color, (x, .541 * height, 0), (.048, .052, .558))
        m.box(PAPER, (0, height * .586, .316), (.392, .173, .037),
              front=label(f"{count} Stufen", PETROL, WHITE, (128, 80)))


def leitern(m):
    podium(m, "Leitern")
    m.solid("stand", (0, .854, 0), (4.82, 1.708, 1.811))
    for i, x in enumerate((-1.513, 0, 1.513)):
        with m.frame((x, .267, .027), yaw=(11, -9, 12)[i]):
            ladder(m, 1.144 + i * .437, 3 + i, (RED, PETROL, GOLD)[i])
