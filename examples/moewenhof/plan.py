"""Greenware coordinates are X across the street, Y away from it and Z up."""

from dataclasses import dataclass

from finishes import APRICOT, BLUE, GREEN, MIST, RUST, SAGE, SKY, TEAL

HEIGHT = 3.04
HALL = 2.05
DIVIDER = 5.38
BATH = 3.18
BEDROOM = 6.66
LEAF = 1.20
HEAD = 2.35


@dataclass(frozen=True)
class Flat:
    number: int
    name: str
    edge: float
    paint: str
    accent: str

    @property
    def side(self):
        return 1 if self.edge > 0 else -1

    @property
    def front(self):
        return 0 if self.number <= 2 else 14.2

    @property
    def back(self):
        return 8.4 if self.number <= 2 else 23.8

    @property
    def partition(self):
        return 4.64 if self.number <= 2 else 19.65

    @property
    def door(self):
        return 3.05 if self.number <= 2 else 17.55

    @property
    def living_window(self):
        return self.side*(abs(self.edge)+5.51)/2, abs(self.edge)-7.3

    @property
    def bedroom_window(self):
        x, width = ((7.45, 2.21), (6.84, 1.73), (7.21, 2.13), (8.15, 3.31))[self.number-1]
        return self.side*x, width


FLATS = (
    Flat(1, "Backbord", -9.75, SKY, BLUE),
    Flat(2, "Bernstein", 10.65, APRICOT, RUST),
    Flat(3, "Schilf", -11.65, SAGE, GREEN),
    Flat(4, "Weitblick", 12.85, MIST, TEAL),
)
