"""Rostblüte lasts for Revierwechsel. Each cut carries its own ankle and sock."""

from .kaje_parts import boards, boots, sport


CUTS = {
    158: boots.diver,
    159: boots.rescue,
    160: sport.ring,
    161: sport.alpine,
    162: boards.bride,
    163: boots.voltage,
    164: boards.stage,
}


def build(s, cut):
    s.open = cut in (162, 164)
    s.shaft = not s.open
    CUTS[cut](s)
