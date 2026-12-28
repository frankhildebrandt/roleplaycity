"""One atlas for names, enamel numbers and room labels, in the frame of the whole quarter."""

from functools import lru_cache

from PIL import Image, ImageDraw

from signs import text
from surfaces import BRASS, CREAM, IRON, PETROL, WINE

# Text, X, depth, bottom, yaw, width in venue metres.
LABELS = (
    ("HOF  1", -1.475, 1.64, 1.68, 90, .71),
    ("HOF  2", 1.475, 1.64, 1.68, -90, .71),
    ("HOF  1  /  3", -12.995, 20.765, 1.805, 0, .66),
    ("HOF  1  /  3 A", -5.815, 25.354, 1.754, 90, .71),
    ("HOF  2  /  7", 7.389, 30.365, 1.82, 0, .626),
    ("HOF  2  /  8", 13.165, 22.787, 1.76, -90, .631),
    ("KNOTENKLUB", -17.27, 26.565, 2.57, 0, 1.448),
    ("WC", -15.05, 26.565, 2.57, 0, 1.035),
    ("KAMMER", -10.26, 26.565, 2.57, 0, 1.28),
    ("BAD", -8.22, 26.565, 2.57, 0, 1.035),
    ("NIETENZIMMER", 16.94, 26.635, 2.566, 0, 1.538),
    ("WC", 18.815, 29.43, 2.566, -90, 1.035),
    ("KAMMER", 4.92, 34.865, 2.556, 0, 1.244),
    ("BAD", 7.42, 34.865, 2.556, 0, 1.035),
)


@lru_cache
def atlas():
    image = Image.new("RGB", (512, 448), IRON)
    d = ImageDraw.Draw(image)
    for i, (name, *_) in enumerate(LABELS):
        x, y = 256*(i % 2), 64*(i//2)
        d.rounded_rectangle((x+3, y+3, x+252, y+60), 8, PETROL if i < 6 else WINE, BRASS, 2)
        text(d, (x+128, y+32), name, min(34, 337//len(name)), CREAM, 1)
    return image


def labels(m):
    for i, (_, x, y, z, angle, width) in enumerate(LABELS):
        turn = (0, 0, angle)
        h = width/4
        m.panel(atlas, (x, y, z+h/2), width, h, turn)
        panel = m.parts[-1][1]
        panel.uv0[:] = (panel.uv0+[i % 2, i//2])/[2, 7]
        if m.near:
            dx, dy = angle/90, -1 if angle == 0 else 0
            m.box(IRON, (x-dx*.022, y-dy*.022, z+h/2), (width+.017, .033, h+.017), turn=turn)
            if m.fine:
                m.box(BRASS, (x-dx*.014, y-dy*.014, z+h+.019),
                      (width+.058, .063, .022), turn=turn)
