"""Stable public asset IDs. Rebuild a single module by passing its ID to build.py."""

from functools import partial

from amenities import becher, waschplatz, wasserspender, zeitschrift
from beds import bett, kissen, liege
from cabinets import nachttisch, rollwagen, schale, schrank
from desk import bildschirm, empfang, klemmbrett, klingel, tastatur
from devices import infusionsstaender, monitor, untersuchungslicht
from entrance import emblem, plaque, schriftzug, vordach, vorplatz, wegweiser
from fixtures import bild, leuchte, spender, uhr, versorgung
from plants import blumen, blumenkasten, gruenpflanze
from roof import dach
from screen import trennwand
from seating import hocker, tisch, wartestuhl
from shell import haus

MODELS = {
    "haus": haus, "dach": dach, "vorplatz": vorplatz, "vordach": vordach,
    "emblem": emblem, "schriftzug": schriftzug, "wegweiser": wegweiser,
    "liege": liege, "bett": bett, "kissen": kissen, "trennwand": trennwand,
    "rollwagen": rollwagen, "nachttisch": nachttisch, "schale": schale, "schrank": schrank,
    "infusionsstaender": infusionsstaender, "monitor": monitor, "untersuchungslicht": untersuchungslicht,
    "wartestuhl": wartestuhl, "hocker": hocker, "tisch": tisch,
    "bild": bild, "leuchte": leuchte, "spender": spender, "uhr": uhr, "versorgung": versorgung,
    "empfang": empfang, "bildschirm": bildschirm, "tastatur": tastatur, "klingel": klingel,
    "klemmbrett": klemmbrett,
    "blumenkasten": blumenkasten, "gruenpflanze": gruenpflanze, "blumen": blumen,
    "waschplatz": waschplatz, "wasserspender": wasserspender, "becher": becher, "zeitschrift": zeitschrift,
}

for key in ("empfang", "warten", "untersuchung", "zimmer", "ausgang"):
    MODELS["schild_" + key] = partial(plaque, image=key)
