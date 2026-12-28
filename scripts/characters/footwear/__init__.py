"""Model one shoe in millimetres. The baker fits and mirrors the pair.

The local axes are x outward, y up, z forward. Ground is y=0, heel z=0,
ankle (0, 90, 64), ball z=190 and toe z=270. CUTS maps cut ids to builders.

    from footwear import MAIN, ACCENT, LIGHT, THREAD

    def sneaker(s):
        s.sole(height=21, rim=LIGHT)
        s.upper(collar=94, throat=108, toe=46, role=MAIN)
        for side in (-1, 1):
            stripe = [[(s.side(z, y, side) + side, y, z) for z in (70, 95, 120)]
                      for y in (41, 54)]
            s.grid(ACCENT, stripe)
        for z in (125, 139, 153):
            s.tube(THREAD, [(x, s.top(z, x) + 2, z) for x in (-19, 0, 19)], 2)

    def pump(s):
        s.open = True
        s.sole(height=7, heel=78, style="stiletto", toe=13)
        # Add straps and a toe cap over the exposed skin with s.grid or s.loft.

    CUTS = {2: sneaker, 28: pump}

Set s.open for a shaped foot with visible toes or instep. Set s.shaft for
high uppers or trim that must fit under a tight trouser hem.
Shoe.sole(height=16, heel=0, width=1, toe=0, role=SOLE, rim=LIGHT, style="flat")
sets the sole thickness, added heel lift, width factor and extra toe length.
style is flat, wedge, block, stiletto or custom for a separately modelled heel.
s.bed(z) returns the top height, s.edge(z, side=1) the signed x coordinate
on the sole outline.
Shoe.upper(collar=95, throat=110, toe=42, role=MAIN) sets the absolute
collar height, front z of the ankle opening and toe height above the bed.
Shoe.leg(y, angle, extra=0) returns a shin point, angle in radians from the
front towards the outside. extra adds millimetres around the shin.

s.loft(role, rings, caps=True) connects equal-sized loops without a repeated
endpoint. s.grid(role, rows) connects open rows of points. s.tube(role, points,
radius, sides=6), s.box(role, center, size), s.mesh(role, points, triangles).
"""

from .shoe import Shoe
from .surface import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
