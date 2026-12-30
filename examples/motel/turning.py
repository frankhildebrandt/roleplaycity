"""Turn detailed profiles nearby and keep only the silhouette at a distance."""

import greenware as gw
from greenware.geom import profile_circle, rounded_path


def turned(m, finish, profile, middle, far, *, sides=32, at=(0, 0, 0), top=None):
    """Select rings by index. Model reduces the radial segments independently."""
    for level, rings in enumerate((range(len(profile)), middle, far)):
        count = sides if level == 0 else min(24, sides)
        shape = gw.revolve([profile[i] for i in rings], at=at, sides=count, crease_deg=44)
        m.put(finish, shape, first=level, last=level, top=top)


def handle(m, finish, path, radius, bend):
    """Keep the loop open in the middle distance with fewer segments along both bends."""
    for level, sides, steps in ((0, 12, 4), (1, 6, 2)):
        curve = rounded_path(path, radius=bend, steps=steps)
        section = profile_circle(radius, sides=sides)
        m.put(finish, gw.sweep(section, curve, crease_deg=65), first=level, last=level)
