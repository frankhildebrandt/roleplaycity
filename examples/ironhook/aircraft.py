"""Static Ironhook commuter. Z points to the nose and the ground is Y = 0."""

from examples.ironhook.airfoils import wings
from examples.ironhook.fuselage import fuselage
from examples.ironhook.landing import gear
from examples.ironhook.nacelles import engines
from examples.ironhook.livery import paint


def plane(m):
    fuselage(m)
    engines(m)
    wings(m)
    gear(m, 0, 4.77, 1.66, .294)
    for side in (-1, 1):
        gear(m, side*3.48, -.49, 1.63, .369)
    paint(m)
    footprint(m)


def footprint(m):
    """Reuse the original eleven clearance volumes, including space underneath the wings."""
    def solid(name, x, z, w, d, h, bottom):
        m.solid(name, (x, -z, bottom+h/2), (w, d, h))

    solid("body", 0, -.35, 2.08, 15.77, 2.37, .85)
    solid("wing", 0, -.14, 20.87, 2.29, 1.12, 1.31)
    solid("fin", 0, -7.35, .39, 1.84, 3.13, 2.86)
    solid("tail", 0, -7.76, 7.86, 1.56, .44, 5.61)
    solid("nosegear", 0, 4.77, .39, .63, 1.58, 0)
    for side, x in (("port", 3.48), ("starboard", -3.48)):
        solid(side+"_engine", x, .58, 1.08, 4.65, 1.12, 1.43)
        solid(side+"_gear", x, -.49, .42, .74, 1.48, 0)
        solid(side+"_rotor", x, 2.69, 3.04, .34, 3.05, .49)
