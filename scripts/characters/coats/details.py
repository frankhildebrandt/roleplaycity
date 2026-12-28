"""Apply the rear insignia, dress the front and turn the final collar."""

from underwear.panels import BAND, STITCH

from .badges import Badge, MOTIFS
from .collars import collar
from .notions import Panel
from .stage import stage, star
from .street import street
from .work import work


def back(shell, shoulder, style):
    """Keep emblems, straps and yokes pinned to the back of the jacket."""
    if style not in MOTIFS and style not in ("rain", "bib", "garage", "skate", "nova", "tails"):
        return
    panel = Panel(shell, shoulder, back=True)
    if style in MOTIFS:
        MOTIFS[style](Badge(panel, 0, 243 if style == "record" else 172))
    elif style == "nova":
        star(panel, 0, 164, 125)
    elif style == "tails":
        panel.tape([(-77, 312), (0, 336), (77, 312)], 17, BAND)
        for x in (-77, 77):
            panel.stud(x, 312, 10, 14)
    elif style == "bib":
        for side in (-1, 1):
            panel.tape([(side * 95, 29), (-side * 117, 381)], 39, STITCH, 9 + side * 2)
        panel.tape([(-134, 381), (134, 381)], 22, STITCH, 14)
    else:
        level = {"rain": 180, "garage": 94, "skate": 117}[style]
        panel.tape([(-137, level - 31), (0, level), (137, level - 31)], 25 if style == "rain" else 10, STITCH)


def decorate(shell, block, cut):
    style = cut.style
    back(shell, block.shoulder, style)
    panel = Panel(shell, block.shoulder)
    if style in MOTIFS:
        y = {"varsity": 118, "moth": 184, "record": 193, "fox": 157}[style]
        MOTIFS[style](Badge(panel, 91, y, 0.30))
    street(panel, style)
    work(panel, style)
    stage(panel, block, style)
    collar(shell, cut, block.shoulder)
