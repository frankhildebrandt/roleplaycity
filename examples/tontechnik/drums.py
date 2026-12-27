"""A five-piece kit with a double hi-hat, crash, splash and ride. The stool is separate."""

from math import cos, sin, tau

from PIL import Image, ImageDraw

from examples.restaurant.model import Model

from .finishes import BLACK, BRASS, GOLD, IVORY, MAPLE, PETROL, RUBBER, SILVER, SLATE, STEEL, mount


def coast():
    """A low sun and a breaking wave on the resonant bass drum head."""
    image = Image.new("RGB", (384, 384), BLACK)
    d = ImageDraw.Draw(image)
    d.ellipse((9, 9, 375, 375), outline=STEEL, width=4)
    d.ellipse((103, 78, 281, 256), GOLD)
    for i in range(5):
        d.rectangle((95, 155+i*16, 286, 158+i*16+i), BLACK)
    d.polygon(((57, 214), (117, 207), (187, 165), (232, 152), (278, 158), (318, 193),
               (268, 181), (238, 195), (223, 218), (205, 244), (136, 261), (98, 251)), PETROL)
    for i in range(3):
        d.line([(x, 240+13*i+11*sin(x*.034)) for x in range(76+13*i, 315-15*i)], IVORY, 5)
    d.ellipse((248, 265, 300, 317), RUBBER, STEEL, width=4)
    return image.transpose(Image.Transpose.ROTATE_180)


def shell(m, at, radius, length, tilt=0, *, snare=False, bass=False):
    """Build the same drum in its own frame before pitching it on the stands."""
    drum = Model(m.lod)
    sides = 32 if bass else 24
    drum.disc(BRASS if snare else PETROL, (0, 0, 0), radius, length, sides=sides)
    for s in (-1, 1):
        z = s*length/2
        rim = drum.disc(STEEL, (0, 0, z), radius+.012, .023, sides=sides)
        if s == 1 and bass:
            drum.top(rim, coast)
        elif s == 1 or bass:
            drum.disc(IVORY, (0, 0, z+s*.012), radius-.006, .004, sides=sides)
    if m.fine:
        for i in range(10 if bass else 8):
            a = tau*i/(10 if bass else 8)
            x, y = (radius+.005)*cos(a), (radius+.005)*sin(a)
            drum.disc(SILVER, (x, y, 0), .006, length-.018, sides=6)
            drum.box(STEEL, (x, y, 0), (.02, .02, length*.43))
    mount(m, drum, at, tilt=tilt)


def stand(m, x, y, z, spread):
    m.disc(STEEL, (x, y, (z+.12)/2), .013, z-.12, sides=10)
    if m.near:
        m.disc(SLATE, (x, y, .21), .027, .067, sides=10)
        m.disc(SILVER, (x, y, z*.68), .022, .042, sides=10)
    for i in range(3):
        a = i*tau/3 - .5
        u, v = x+spread*cos(a), y+spread*sin(a)
        m.rail(STEEL, [(x, y, .213), (u, v, .016)], .01, sides=6)
        m.disc(RUBBER, (u, v, .013), .019, .026, sides=8)


def cymbal(m, x, y, z, radius, tilt, *, hat=False):
    stand(m, x, y, z+.072, min(radius*.85, .205))
    disc = Model(m.lod)
    if m.near:
        disc.lathe(GOLD, (0, 0, 0), [(.018, .033), (.052, .012), (radius, -.01),
                                     (radius, -.004), (.052, .021), (.028, .038), (.018, .039)], 28)
        disc.disc(RUBBER, (0, 0, .046), .023, .017, sides=12)
        disc.disc(BRASS, (0, 0, .06), .018, .014, sides=12)
    else:
        disc.disc(GOLD, (0, 0, 0), radius, .017, sides=36)
    if hat:
        disc.disc(BRASS, (0, 0, -.029), radius-.001, .009, sides=28)
        m.box(BLACK, (x, y-.119, .021), (.081, .254, .042), .011)
        m.box(STEEL, (x, y-.115, .063), (.052, .218, .016), turn=(9, 0, 0))
    mount(m, disc, (x, y, z), tilt=tilt)


def kick(m):
    shell(m, (0, .138, .302), .29, .483, -90, bass=True)
    m.disc(STEEL, (0, .119, .65), .025, .139, sides=12)
    m.disc(SILVER, (0, .119, .69), .02, .39, "+x", 12)
    for s in (-1, 1):
        m.rail(STEEL, [(s*.25, .261, .222), (s*.332, .316, .015)], .012, sides=8)
        m.disc(RUBBER, (s*.332, .316, .014), .023, .028, sides=10)
    if m.near:
        m.box(RUBBER, (0, -.283, .016), (.101, .32, .032), .011)
        m.box(STEEL, (0, -.296, .056), (.07, .257, .024), turn=(11, 0, 0))
        m.rail(SLATE, [(0, -.171, .076), (0, -.159, .285)], .009)
        m.disc(BLACK, (0, -.156, .289), .034, .047, "+y", 12)


def drums(m):
    m.solid("kit", (0, 0, .57), (1.85, 1.38, 1.14))
    kick(m)
    shell(m, (-.172, .075, .758), .14, .202, 12)
    shell(m, (.181, .076, .746), .154, .221, 12)
    shell(m, (-.252, -.397, .605), .173, .14, snare=True)
    stand(m, -.252, -.397, .552, .129)
    shell(m, (.469, -.271, .481), .207, .353)
    for i in range(3):
        a = i*tau/3 + .65
        x, y = .469+.211*cos(a), -.271+.211*sin(a)
        m.disc(STEEL, (x, y, .225), .011, .422, sides=8)
        m.disc(RUBBER, (x, y, .013), .019, .026, sides=8)
    cymbal(m, -.636, -.385, .902, .184, 0, hat=True)
    cymbal(m, -.676, .215, 1.26, .262, 10)
    cymbal(m, .66, .15, 1.116, .274, 7)
    cymbal(m, .282, .471, 1.212, .17, 7)
    if m.fine:
        for i in range(2):
            x = -.317+i*.055
            m.rail(MAPLE, [(x-.074, -.576, .697), (x+.072, -.209, .697)], .007, sides=8)
            m.oval(IVORY, (x+.072, -.209, .697), (.009, .012, .008), sides=6)
