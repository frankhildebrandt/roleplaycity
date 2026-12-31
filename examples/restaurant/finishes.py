"""Surface response for the restaurant's enamel, fittings, fabrics and glass."""

from examples.finish import Finish

from colour import (CEDAR, CHILLI, COCOA, CORAL, GOLD, ICE, INK, IRON, JADE, KELP,
                    MINT, NAVY, NUT, OAK, SEA, SLATE, STEEL, TIN)
from pantry import peel
from surfaces import cane, paprika, teal
from tableware import RIM, STEM, glaze, placemat

FINISHES = {
    GOLD: Finish(.31, .75), STEEL: Finish(.42, .62), TIN: Finish(.28, .71),
    IRON: Finish(.46, .52), SLATE: Finish(.47, .28), ICE: Finish(.25, .18),
    INK: Finish(.49), NAVY: Finish(.46), SEA: Finish(.38), JADE: Finish(.42),
    MINT: Finish(.29), CHILLI: Finish(.37), CORAL: Finish(.45),
    OAK: Finish(.59), CEDAR: Finish(.52), NUT: Finish(.5), COCOA: Finish(.55),
    cane: Finish(.71, depth=.55), placemat: Finish(.89, depth=.32),
    paprika: Finish(.79, depth=.25), teal: Finish(.79, depth=.25),
    KELP: Finish(.27), peel: Finish(.45, depth=.42),
    glaze: Finish(.22), STEM: Finish(.15), RIM: Finish(.1),
}
