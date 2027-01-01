"""A 25 litre day pack of Wind und Wetter. Its back panel lies in the plane y = 0."""

import greenware as gw
from greenware.geom import catmull_rom

from examples.taschen.materials import AMBER, BLACK, GRAPHITE, PACK, PACK_DARK, wave
from examples.taschen.shapes import piping, sack, webbing

BODY = [(.0, -.012, .235, .120), (.012, -.003, .275, .152), (.05, 0, .296, .170), (.14, 0, .304, .178),
        (.25, 0, .300, .170), (.34, 0, .286, .150), (.405, -.002, .258, .122), (.445, -.010, .205, .084),
        (.460, -.020, .140, .050)]


def rucksack(m):
    sack(m, PACK, BODY)
    piping(m, BLACK, (.34, .002, .290, .155))
    pocket = [(.03, -.155, .20, .030), (.045, -.145, .232, .060), (.11, -.143, .238, .068), (.19, -.140, .226, .058),
              (.215, -.140, .200, .030)]
    sack(m, PACK_DARK, pocket, power=4, sides=20, last=1)
    m.box(GRAPHITE, (0, -.172, .122), (.236, .055, .19), first=2)
    m.tube(BLACK, [(-.098, -.190, .194), (0, -.203, .199), (.098, -.190, .194)], .0035, 1, sides=6)
    m.box(AMBER, (.083, -.199, .181), (.006, .004, .026), last=0)
    m.print(wave, (-.065, -.2145, .098), .046, .046, (0, 0, 0), 1)
    zip_line = [(-.141, -.075, .25), (-.136, -.073, .33), (-.112, -.066, .398), (-.06, -.055, .452),
                (0, -.051, .466), (.06, -.055, .452), (.112, -.066, .398), (.136, -.073, .33), (.141, -.075, .25)]
    webbing(m, BLACK, [(x * 1.035, y, z * 1.006) for x, y, z in zip_line], .012, .006, 1, up=(0, 1, 0))
    for x in (-.02, .02):
        m.box(AMBER, (x, -.053, .458), (.006, .006, .03), last=0, turn=(18, 0, 0))
    m.tube(PACK_DARK, [(-.045, -.012, .438), (-.045, -.012, .486), (.045, -.012, .486), (.045, -.012, .438)], .008, 1,
           .022, 8)
    for side in (-1, 1):
        webbing(m, BLACK, [(side * .153, -.02, .285), (side * .157, -.085, .285), (side * .150, -.145, .282)], .02, last=0,
                up=(0, 0, 1))
        m.box(BLACK, (side * .156, -.094, .285), (.009, .032, .028), .003, 0)
    for x in (-.085, .085):
        pad = gw.box(.085, .014, .30, at=(x, -.003, .215))
        m.put(PACK_DARK, gw.bevel(pad, .006, segments=1), 0)


def riemen(m):
    """Both shoulder straps hang slack in front of the back panel of a pack that nobody wears."""
    for side in (-1, 1):
        line = [(side * .055, -.004, .405), (side * .062, .030, .425), (side * .078, .062, .385), (side * .096, .070, .29),
                (side * .108, .056, .19), (side * .118, .030, .11), (side * .124, -.004, .065)]
        for level, steps in enumerate((18, 9, 6)):
            path = catmull_rom(line, samples=steps + 1)
            waist = 2 * steps // 3
            m.put(PACK_DARK, gw.sweep((.012, .055), path[:waist + 1], up=(side, 0, 0), crease_deg=40, fold=True), level, level)
            m.put(BLACK, gw.sweep((.003, .025), path[waist:], up=(side, 0, 0), crease_deg=40, fold=True), level, level)
        m.box(BLACK, line[4], (.036, .012, .03), .003, 0)
