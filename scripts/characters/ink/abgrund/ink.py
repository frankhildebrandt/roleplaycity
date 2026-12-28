"""Shared pigments and small engraving marks. The neutral inks are strictly achromatic."""

K, CHAR, ASH, SILVER, BONE = "#070707", "#353535", "#767676", "#aeaeae", "#ebebeb"
RED, FIRE, GOLD = "#a41128", "#f13c2e", "#ffa136"
OIL, TEAL, MINT = "#113945", "#148e8e", "#8ce9c7"
VIOLET, PINK = "#562593", "#f24b90"


def cut(p, path, fill, width=4):
    """Press a dark keyline around a single closed shape."""
    p.solid(path, fill)
    p.line(path + " Z", width, K)


def hatch(p, path, spacing=5, depth=10, ink=K):
    """Draw tapered, slanted incisions along one side of a curve."""
    for q in p.along(path, spacing):
        q.solid(f"M0 0 L3 0 -4 {depth}", ink)


def rivet(p, x, y, radius=5):
    """A metal pin with a bright lip on its upper left edge."""
    p.dot(x, y, radius, K)
    p.dot(x, y, radius*.64, ASH)
    p.dot(x-radius*.24, y-radius*.24, radius*.29, BONE)
