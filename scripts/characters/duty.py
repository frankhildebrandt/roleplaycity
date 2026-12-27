"""Run python scripts/characters/duty.py against the two shipped rigs and the duty catalogue.

Reference build: Python 3.12, NumPy 2.5.5, SciPy 1.18.1, Pillow 13.0.0.
"""

import re

from duty_clinic import clinic
from duty_cloth import Cloth, INK, STEEL, shade
from duty_mesh import bake
from duty_police import police
from source import ROOT


def titles():
    """Keep the text on every badge in step with the in-game list."""
    catalog = (ROOT / "games/linden/duty/ranks.lua").read_text(encoding="utf-8")
    names = re.findall(r'"([^"]+)"', catalog.split("}", 1)[0])
    assert len(names) == 10, "Check the duty IDs and titles"
    return [name.upper() for name in names]


def trousers(patrol):
    base = "#203248" if patrol else "#19435b"
    c = Cloth(base, (512, 1088))
    c.panel(249, 4, 14, 1050, shade(base, .66))
    c.line([(254, 113), (254, 1030)], "#4f7794" if patrol else "#36878f", 4)
    for x in (179, 331):
        c.line([(x, 240), (x, 1000)], shade(base, 1.13), 2)
        c.line([(x+2, 240), (x+2, 1000)], shade(base, .82), 1)
    if patrol:
        c.panel(207, 299, 98, 167, shade(base, .93), 8, INK, 2)
        c.panel(212, 303, 88, 158, None, 6, shade(base, 1.35))
        c.panel(244, 308, 24, 153, shade(base, .78))
        c.panel(207, 299, 98, 50, shade(base, .71), 4, INK)
        c.seam(212, 343, 89, base)
        c.snap(256, 330, STEEL, 4)
        for y in (535, 666):
            c.line([(130, y), (180, y+22), (238, y)], shade(base, .7), 3)
    c.seam(70, 993, 375, base)
    c.save("patrol" if patrol else "clinic")


if __name__ == "__main__":
    roles = titles()
    bake()
    trousers(True)
    trousers(False)
    for i in range(1, 6):
        police(i, roles[i-1])
        clinic(i, roles[i+4])
