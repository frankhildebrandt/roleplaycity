"""English cards for the same displays in Klint. They name sizes instead of prices, several shops share them."""

from functools import cache, partial

from PIL import Image, ImageDraw

from branding import text
from houses import ATELIER, COAST, SILK, VINTAGE
from rails import rack
from shelves import shelf
from tables import table

OCHRE, IVORY = "#5f4a1e", "#f1e2b8"
RAILS = {
    VINTAGE: (("shirts", "Graphic tees", "XS – XXL"), ("denim", "Denim jackets", "XS – XXL")),
    COAST: (("parka", "Rain parkas", "XS – XXL"), ("fleece", "Fleece jackets", "XS – XXL")),
    SILK: (("kleider", "Silk dresses", "XS – XL"), ("blazer", "Blazers", "XS – XL")),
    ATELIER: (("anzug", "Suits", "made to measure"), ("mantel", "Wool coats", "made to measure")),
}
TABLES = {
    VINTAGE: ("Sweatshirts", "XS – XXL"), COAST: ("Hiking boots", "36 – 47"),
    SILK: ("Silk scarves", "hand rolled"), ATELIER: ("Waistcoats", "made to measure"),
}


@cache
def thornvane(shop):
    """The outfitter's wind arrow and name in its own colours."""
    image = Image.new("RGB", (480, 144), OCHRE)
    d = ImageDraw.Draw(image)
    d.line((66, 34, 66, 112), IVORY, 7)
    d.line((45, 112, 87, 112), IVORY, 7)
    d.line((30, 52, 92, 52), IVORY, 7)
    d.polygon([(112, 52), (86, 37), (86, 67)], IVORY)
    for x in (30, 45):
        d.line((x-12, 38, x, 52, x-12, 66), IVORY, 5)
    text(d, (290, 73), "Thornvane", 64, IVORY, 330, True)
    return image


RECIPES = {
    f"mode_salon_{shop.key}_staender_{offer[0]}_en": partial(rack, shop=shop, offer=offer)
    for shop, offers in RAILS.items() for offer in offers
}
RECIPES |= {f"mode_salon_{shop.key}_tisch_en": partial(table, shop=shop, offer=offer) for shop, offer in TABLES.items()}
RECIPES["mode_salon_wind_regal_en"] = partial(shelf, shop=COAST, offer=("Backpacks", "20 – 45 L"), sign=thornvane)
