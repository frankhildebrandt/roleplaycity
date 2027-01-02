"""English prints for the dealers in Klint. The stand card names no price, each yard sells different cars."""

from functools import partial, update_wrapper

from ausstellung import felgendisplay, preisaufsteller, prospekt, prospektstaender
from grafik import offer
from kueste import brochure
from muster import lackwand
from vorplatz import directions, stele

PAINTS = ("Coral", "Buckthorn", "Amber", "Seashell", "Sea spray", "Lagoon",
          "Petrol", "Deep blue", "Ivory", "Mist", "Steel", "Granite")


def printed(recipe, **texts):
    """Bind the prints and keep the recipe's name for the exporter."""
    return update_wrapper(partial(recipe, **texts), recipe)


RECIPES = {
    "autohaus_felgendisplay_en": printed(felgendisplay, title="WHEELS", names=("Pier", "Sound", "Levee")),
    "autohaus_lackwand_en": printed(lackwand, title="PAINTWORK", names=PAINTS),
    "autohaus_preisaufsteller_en": printed(preisaufsteller, artwork=partial(
        offer, "TEST DRIVE", "Take it out", "KEYS   AT   THE   DESK", ("Serviced", "Cleaned", "Plated"),
        "O N   D I S P L A Y")),
    "autohaus_prospekt_en": printed(prospekt, artwork=partial(brochure, "COASTWISE", "THE LONG WAY HOME")),
    "autohaus_prospektstaender_en": printed(prospektstaender, title="BROCHURES"),
    "autohaus_stele_en": printed(stele, artwork=partial(directions, ways=("Entrance", "Collection"))),
}
