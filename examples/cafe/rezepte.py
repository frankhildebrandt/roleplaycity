"""Source of truth for the Greenware selector and the command-line batch build."""

from gruen import blumenvase, pflanzkuebel, tulpen, zitrusbaum
from kaffee import cappuccino, kaffeedose, kaffeemuehle, kaffeepaket, kasse
from konditorei import beerentarte, croissant, dessertteller
from ladenbau import cafe_linde, markise
from schilder import aufsteller, ausleger, schild_linde, speisekarte
from sitzgruppe import bistrotisch, bugholzstuhl
from theke import bogenschrank, pendelleuchte, tortenvitrine, tresenmodul
from wand import bild_lindenkai, bild_silbersee, wanduhr

RECIPES = (
    cafe_linde,
    markise,
    schild_linde,
    aufsteller,
    ausleger,
    speisekarte,
    bistrotisch,
    bugholzstuhl,
    pendelleuchte,
    tresenmodul,
    bogenschrank,
    tortenvitrine,
    cappuccino,
    kaffeedose,
    kaffeemuehle,
    kaffeepaket,
    kasse,
    beerentarte,
    croissant,
    dessertteller,
    blumenvase,
    pflanzkuebel,
    tulpen,
    zitrusbaum,
    bild_lindenkai,
    bild_silbersee,
    wanduhr,
)
BY_ID = {recipe.__name__: recipe for recipe in RECIPES}
