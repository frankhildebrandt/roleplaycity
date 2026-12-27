"""A profile cut from the coastal skyline. The locks continue as bands of surf."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw

from material import CORAL, CREAM, DEEP, GOLD, INK, LINEN, MINT, ROSE, TEAL, TIDE


def curve(a, b, c, d):
    """Sample a cubic stroke in the print's own coordinate system."""
    def point(t):
        u = 1-t
        return tuple(round(u**3*p + 3*u*u*t*q + 3*u*t*t*r + t**3*s) for p, q, r, s in zip(a, b, c, d))
    return [point(i/60) for i in range(61)]


def skyline(d):
    d.ellipse((896, 56, 1256, 416), CORAL)
    for i in range(30):
        a = i*tau/30
        d.line([(1076+r*cos(a), 236+r*sin(a)) for r in (192, 211)], GOLD, 4)
    for x, y, w in ((714, 141, 53), (786, 97, 46), (867, 168, 29), (1363, 184, 50)):
        d.line(curve((x-w, y), (x-w*.6, y-3), (x-8, y+5), (x, y+17)), INK, 5)
        d.line(curve((x, y+17), (x+8, y-2), (x+w*.5, y-13), (x+w, y-9)), INK, 5)
    d.rectangle((0, 332, 1536, 640), MINT)
    for i in range(12):
        dx = (i*37) % 70
        y = 336+i*11
        d.line((920+dx, y, 1232-dx, y), (LINEN, ROSE, CREAM)[i % 3], 6)
    d.polygon([(1536, 267), (1427, 296), (1397, 290), (1317, 324),
               (1267, 405), (1536, 425)], TIDE)
    d.polygon([(0, 346), (217, 267), (526, 361), (774, 398), (0, 423)], TEAL)


def profile(d):
    """Cut the brow, nose, lips and neck out of the dark foreground."""
    silhouette = curve((0, 272), (269, 357), (232, 21), (485, 61))
    silhouette += curve((485, 61), (606, 75), (623, 159), (619, 216))
    silhouette += [(611, 232), (648, 284), (639, 292), (619, 294),
                   (619, 311), (607, 316), (619, 322), (610, 337), (610, 349)]
    silhouette += curve((610, 349), (596, 390), (528, 331), (522, 380))
    silhouette += curve((522, 380), (504, 476), (642, 407), (772, 640))
    d.polygon(silhouette + [(0, 640)], INK)
    d.line(curve((584, 220), (598, 217), (600, 222), (606, 226)), GOLD, 4)
    d.ellipse((511, 267, 541, 297), outline=GOLD, width=6)
    d.ellipse((521, 299, 531, 313), GOLD)
    for i in range(5):
        d.line(curve((569-8*i, 137-9*i), (429-11*i, 44-6*i),
                     (449-40*i, 460-32*i), (0, 371-18*i)), (TIDE, MINT, GOLD, TEAL, TIDE)[i], 8+i)


@lru_cache
def panorama():
    image = Image.new("RGB", (1536, 640), LINEN)
    d = ImageDraw.Draw(image)
    skyline(d)
    profile(d)
    for i, colour in enumerate((TEAL, MINT, TIDE, DEEP, GOLD, INK)):
        y = 429 + i*31
        line = curve((0, y), (380, y+107), (376, y-139), (724, y))
        line += curve((724, y), (1043, y+156), (1280, y-161), (1536, y-36))
        d.polygon(line + [(1536, 640), (0, 640)], colour)
    return image
