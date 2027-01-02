"""Stable public asset IDs. Rebuild a single module by passing its ID to build.py."""

from functools import partial

from amenities import becher, waschplatz, wasserspender, zeitschrift
from beds import bett, kissen, liege
from cabinets import nachttisch, rollwagen, schale, schrank
from counter import kartenhalter, tuchbox
from daffodils import blumen
from desk import aufnahmemappe, bildschirm, empfang, klemmbrett, klingel, tastatur
from devices import infusionsstaender, monitor, untersuchungslicht
from entrance import emblem, plaque, schriftzug, vordach, vorplatz, wegweiser
from fixtures import bild, leuchte, spender, uhr, versorgung
from houseplant import gruenpflanze
from plants import blumenkasten
from roof import dach
from screen import trennwand
from seating import hocker, tisch, wartestuhl
from shell import haus
from wing import ostfluegel
from wing_parts import buerotuer, haltegriff, ostdach, ostweg

MODELS = {
    "haus": haus, "dach": dach, "vorplatz": vorplatz, "vordach": vordach,
    "emblem": emblem, "schriftzug": schriftzug, "wegweiser": wegweiser,
    "ostfluegel": ostfluegel, "ostdach": ostdach, "ostweg": ostweg,
    "buerotuer": buerotuer, "haltegriff": haltegriff,
    "liege": liege, "bett": bett, "kissen": kissen, "trennwand": trennwand,
    "rollwagen": rollwagen, "nachttisch": nachttisch, "schale": schale, "schrank": schrank,
    "infusionsstaender": infusionsstaender, "monitor": monitor, "untersuchungslicht": untersuchungslicht,
    "wartestuhl": wartestuhl, "hocker": hocker, "tisch": tisch,
    "bild": bild, "leuchte": leuchte, "spender": spender, "uhr": uhr, "versorgung": versorgung,
    "empfang": empfang, "bildschirm": bildschirm, "tastatur": tastatur, "klingel": klingel,
    "klemmbrett": klemmbrett, "aufnahmemappe": aufnahmemappe,
    "kartenhalter": kartenhalter, "tuchbox": tuchbox,
    "blumenkasten": blumenkasten, "gruenpflanze": gruenpflanze, "blumen": blumen,
    "waschplatz": waschplatz, "wasserspender": wasserspender, "becher": becher, "zeitschrift": zeitschrift,
}

# The same furniture with the prints of english.py for the hospital in Klint.
for key, recipe, artwork in (("aufnahmemappe", aufnahmemappe, "admission"), ("bildschirm", bildschirm, "checkin"),
                             ("klemmbrett", klemmbrett, "progress"), ("monitor", monitor, "vitals"),
                             ("tastatur", tastatur, "keys"), ("zeitschrift", zeitschrift, "ledger")):
    MODELS[key + "_en"] = partial(recipe, artwork=artwork)

for key in ("empfang", "warten", "untersuchung", "zimmer", "ausgang", "buero", "wc", "ost"):
    MODELS["schild_" + key] = partial(plaque, image=key)
