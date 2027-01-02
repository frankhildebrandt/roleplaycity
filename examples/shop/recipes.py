"""Each import ID selects one standalone model at its own local origin."""

from functools import partial

import annex
import basket
import checkout
import fixtures
import flowers
import office
import pictures
import produce
import products
import room_fittings
import signs
from awning import awning
from building import shop
from lighting import lantern, pendant
from model import BLUE, GOLD, NAVY, RED, SEA
from pavement import paving

RECIPES = {
    "shop_laden": shop,
    "shop_anbau": annex.annex,
    "shop_buerotuer": partial(room_fittings.door, office=True),
    "shop_wctuer": partial(room_fittings.door, office=False),
    "shop_wegweiser": room_fittings.wayfinder,
    "shop_waschhinweis": room_fittings.poster,
    "shop_abfalleimer": room_fittings.bin_with_pedal,
    "shop_bestellmonitor": office.monitor,
    "shop_lieferschein": office.docket,
    "shop_pinnwand": office.noticeboard,
    "shop_pflaster": paving,
    "shop_markise": awning,
    "shop_schriftzug": signs.fascia,
    "shop_emblem": signs.roundel,
    "shop_ausleger": signs.bracket,
    "shop_aufsteller": signs.chalkboard,
    "shop_fussmatte": signs.mat,
    "shop_oeffnungszeiten": signs.hours,
    "shop_ausgang": signs.exit_sign,
    "shop_pendelleuchte": pendant,
    "shop_wandlampe": lantern,
    "shop_blumenkasten": flowers.box,
    "shop_strandblumen": flowers.bloom,
    "shop_bild_hafen": pictures.harbour,
    "shop_bild_deich": pictures.dyke,
    "shop_plakat_apfel": pictures.apple_poster,
    "shop_plakat_kaffee": pictures.coffee_poster,

    "shop_regalfeld": fixtures.shelf,
    "shop_regalblende": fixtures.end_panel,
    "shop_kuehlregal": fixtures.cooler,
    "shop_preisschild": partial(fixtures.price, amount="1,49 €", colour=NAVY),
    "shop_preisschild_249": partial(fixtures.price, amount="2,49 €", colour=RED),
    "shop_preisschild_349": partial(fixtures.price, amount="3,49 €", colour=SEA),
    "shop_preisschild_499": partial(fixtures.price, amount="4,99 €", colour=BLUE),
    "shop_kilopreis": partial(fixtures.price, amount="2,49 €", colour=RED, unit="je kg"),
    "shop_kuehlregal_en": partial(fixtures.cooler, title="Chilled & fresh"),
    "shop_preisschild_en": partial(fixtures.price, amount="€1.25", colour=NAVY),
    "shop_preisschild_249_en": partial(fixtures.price, amount="€2.49", colour=RED),
    "shop_preisschild_349_en": partial(fixtures.price, amount="€3.49", colour=SEA),
    "shop_preisschild_499_en": partial(fixtures.price, amount="€4.99", colour=BLUE),
    "shop_kilopreis_en": partial(fixtures.price, amount="€4.99", colour=RED, unit="per kg"),
    "shop_kassenmodul": checkout.counter,
    "shop_kasse": checkout.register,
    "shop_kartenleser": checkout.reader,
    "shop_hocker": checkout.stool,
    "shop_warenkorb": basket.basket,
    "shop_papiertuete": basket.carrier,
    "shop_korbstation": basket.stand,
    "shop_obststand": produce.stand,
    "shop_obstkiste": produce.crate,

    "shop_apfel": produce.apple,
    "shop_birne": produce.pear,
    "shop_orange": produce.orange,
    "shop_muesli": partial(products.carton, key="muesli", width=.171, depth=.072, height=.243),
    "shop_tee": partial(products.carton, key="tee", width=.121, depth=.069, height=.146),
    "shop_kakao": partial(products.carton, key="kakao", width=.14, depth=.088, height=.196),
    "shop_kaffee": partial(products.bag, key="kaffee", width=.123, depth=.083, height=.172),
    "shop_nudeln": partial(products.bag, key="nudeln", width=.145, depth=.093, height=.209),
    "shop_konfituere": products.jar,
    "shop_salz": products.salt,
    "shop_milch": products.milk,
    "shop_wasser": partial(products.bottle, key="wasser", glass="#53B9CC", cap=BLUE),
    "konsum_wasser": partial(products.open_bottle, key="wasser", glass="#53B9CC"),
    "shop_apfelsaft": partial(products.bottle, key="apfelsaft", glass="#BB6123", cap=GOLD),
    "shop_joghurt": partial(products.yoghurt, key="joghurt"),
    "shop_beerenjoghurt": partial(products.yoghurt, key="beerenjoghurt"),
}
