"""Turned desk bell and stamped room keys for the reception."""

import greenware as gw
from PIL import Image, ImageDraw

import art
import finishes
import paint
import paper
from examples.finish import Finish
from palette import BRASS, BRONZE, CORAL, GOLD, INK, NAVY, PETROL, RUST, SHELL
from turning import turned


def bell(m):
    """Meet each turned part at its rim, keeping the button at 129 mm in every LOD."""
    m.finishes = {finishes.spun_brass: Finish(.29, .86, depth=.12), BRASS: Finish(.36, .8),
                  GOLD: Finish(.24, .9), INK: Finish(.47)}
    m.lathe(INK, (0, 0, 0), [(.091, 0), (.095, .004), (.095, .014)], 28, last=0)
    m.lathe(BRASS, (0, 0, 0), [(.095, .014), (.0955, .015), (.0955, .018), (.094, .019)], 28, last=0)
    m.lathe(INK, (0, 0, 0), [(.094, .019), (.087, .026), (.077, .033)], 28, last=0)
    foot = gw.revolve([(.091, 0), (.095, .015), (.077, .033)], sides=24)
    m.put(INK, foot, first=1)
    turned(m, finishes.spun_brass, [(.077, .033), (.085, .035), (.086, .039), (.082, .043),
           (.074, .046), (.07, .06), (.064, .074), (.055, .085), (.043, .094),
           (.03, .101), (.015, .104)], (0, 2, 4, 6, 8, 10), (0, 6, 10), sides=24)
    m.disk(INK, (0, 0, .111), .009, .014, sides=12)
    turned(m, GOLD, [(.018, .118), (.022, .119), (.023, .123), (.022, .126),
           (.018, .128), (.01, .129)], (0, 2, 5), (0, 5), sides=16)


def pendant():
    """Pressed coral enamel with a brass eye and the plover from the gable."""
    image = Image.new("RGB", (148, 336), CORAL)
    d = ImageDraw.Draw(image)
    d.ellipse((25, 117, 129, 221), GOLD, RUST, 5)
    art.plover(d, 73, 169, .51)
    for i, ink in enumerate((SHELL, PETROL, NAVY)):
        d.arc((10, 178+i*12, 129, 250+i*12), 21, 166, fill=ink, width=8)
    d.ellipse((89, 15, 111, 37), BRASS, BRONZE, 2)
    d.ellipse((95, 21, 105, 31), RUST)
    return paper.rubbed(image, 24)


def room_key(m):
    """Hang the ring on a 17 mm peg at 0.87 scale. Seat distant tags on the pegless backing."""
    m.finishes = {BRASS: Finish(.35, .81), GOLD: Finish(.3, .85), pendant: Finish(.26)}
    ring = [(.043, 0), (.043, .008), (.035, .008), (.035, 0)]
    m.lathe(BRASS, (0, .004, .017/.87-.035), ring, 16, last=1, axis="-y")
    outline = [(-.022, -.043), (-.035, -.055), (-.061, -.11), (-.075, -.157),
               (-.072, -.18), (-.058, -.203), (-.037, -.216), (-.018, -.21),
               (-.004, -.193), (.003, -.16), (.002, -.113), (-.009, -.05)]
    bevel = [(-.036+(x+.036)*.91, -.13+(z+.13)*.955) for x, z in outline]
    stamp = gw.loft([outline, outline, bevel], .014, axis="-y", at=(0, -.004, 0), crease_deg=40)
    paint.faces(m, stamp, BRASS, pendant, last=0)
    blade = [(.009, -.046), (.01, -.073), (.022, -.083), (.046, -.199), (.057, -.207),
             (.079, -.202), (.077, -.191), (.066, -.189), (.064, -.181), (.074, -.178),
             (.07, -.163), (.058, -.161), (.041, -.081), (.047, -.067), (.026, -.039)]
    m.put(GOLD, gw.loft([blade], .01, axis="-y", at=(0, .014, 0)), last=0)
    cut = [outline[i] for i in (0, 3, 5, 6, 8, 9, 11)]
    paint.faces(m, gw.loft([cut], .014, axis="-y", at=(0, -.004, 0)), BRASS, pendant, first=1, last=1)
    key = [blade[i] for i in (0, 3, 5, 14)]
    m.put(BRASS, gw.loft([key], .01, axis="-y", at=(0, .014, 0)), first=1, last=1)
    far = [outline[i] for i in (0, 3, 6, 9)]
    paint.faces(m, gw.loft([far], .015, axis="-y", at=(0, .059/.87, 0)), BRASS, pendant, first=2)
