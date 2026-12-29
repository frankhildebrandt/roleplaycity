"""Print colours shared by the dock, stencil and club sheets."""

from abgrund.ink import K

RUST, VERMILION, HONEY, CREAM = "#90222c", "#e33e2d", "#ffae3c", "#ffe4a8"
NAVY, SEA, FOAM = "#102f41", "#087d80", "#80d9bf"
PLUM, PUNCH, ICE = "#54206a", "#f13378", "#33d5ed"


def stipple(p, path, spacing=6, radius=1.6, ink=K):
    """Space individual dots by arc length, including along tight curves."""
    for q in p.along(path, spacing):
        q.dot(0, 0, radius, ink)
