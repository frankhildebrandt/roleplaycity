"""English prints for the bakery fittings in Klint's shops. Geometry and footprint match the originals."""

from functools import partial

from baeckerei import baguettekorb, brottheke, kaffeebar, menu
from brot import brotregal

GOODS = (("Roll", "0.65"), ("Pretzel", "1.70"), ("Cinnamon bun", "1.95"),
         ("Rye loaf", "3.95"), ("Farmhouse loaf", "3.45"), ("Cherry tart", "2.95"))
DRINKS = (("Espresso", "€2.10"), ("Coffee", "€2.40"), ("Cappuccino", "€3.15"), ("Cocoa", "€2.90"))

RECIPES = {
    "brotregal_en": partial(brotregal, title="F R E S H L Y   B A K E D"),
    "brottheke_en": partial(brottheke, title="Baked this morning", goods=GOODS, currency="€{}"),
    "baguettekorb_en": partial(baguettekorb, tag="Baguette   €2.45"),
    "kaffeebar_en": partial(kaffeebar, board=partial(menu, "Coffee Break", DRINKS)),
}
