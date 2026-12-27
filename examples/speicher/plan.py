"""Centres in metres from the entrance. Source depth (+Y) becomes negative Z in Linden."""

from typing import NamedTuple

HALF, FRONT, BACK, HEIGHT = 12.30, .18, 21.28, 4.1
JAMB, HEAD = .62, 2.46
OFFICES, HALL, BOOTH, LOUNGE = 5.5, 8.2, 13.9, 17.6
PASSAGE, END = 1.45, 3.3
SKIN = .12


class Portal(NamedTuple):
    label: str
    x: float
    depth: float
    face: int


PORTALS = (
    Portal("LEITUNG", -10.3, OFFICES, 180),
    Portal("BOOKING", -5.3, OFFICES, 180),
    Portal("WC  1", 7.12, OFFICES, 180),
    Portal("WC  2", 10.22, OFFICES, 180),
    Portal("VOCALBOOTH", -10.92, HALL, 0),
    Portal("REGIE", -3.22, HALL, 0),
    Portal("MIX", 3.22, HALL, 0),
    Portal("LAGER", 9.32, HALL, 0),
    Portal("AUFNAHME", -PASSAGE, 15.25, 90),
    Portal("VIDEO", PASSAGE, 15.25, -90),
)
