"""Prielsprung sports cuts, in permanent catalogue order."""

from .track_parts import court, field, running, springs, street, training

CUTS = {
    98: court.indoor,
    99: running.race,
    100: running.trail,
    101: street.harness,
    102: street.slip_on,
    103: running.knit,
    104: court.tennis,
    105: court.basketball,
    106: street.skate,
    107: field.approach,
    108: training.cycling,
    109: field.sprint,
    110: field.football,
    111: training.boxing,
    112: training.dance,
    113: training.weightlifting,
    114: springs.zip_runner,
    115: field.water,
}


def build(s, cut):
    """Use the shorter shin insert when the upper encloses the ankle."""
    s.shaft = cut in (103, 105, 107, 110, 111)
    CUTS[cut](s)
