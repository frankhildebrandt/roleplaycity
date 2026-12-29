"""Small marks shared by the three Fundstücke sheets."""

from abgrund.ink import K


def glint(p, x, y, radius=12, angle=0):
    """Leave a diamond of light between two dots of ink."""
    q = p.at(x, y, angle, radius/12)
    q.spark(0, 0, 13, K)
    q.dot(-15, 0, 2.8, K)
    q.dot(15, 0, 2.8, K)


def blanket(p, path, ink, step=11):
    """Link the feet of short, perpendicular stitches along the edge of a patch."""
    p.line(path, 2.5, ink)
    for stitch in p.along(path, step, step/2):
        stitch.line("M0 0 L1 7", 3, ink)
