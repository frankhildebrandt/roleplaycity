"""Source of truth for the Greenware selector and the command-line batch build."""

from fruehstueck import linde_kruemel, linde_serviette
from gruen import pflanzkuebel, zitrusbaum
from kaffee import kaffeedose, kaffeemuehle, kaffeepaket, kasse
from konditorei import beerentarte, croissant, dessertteller
from ladenbau import cafe_linde, markise
from porzellan import cappuccino, linde_tasse_leer
from schilder import aufsteller, ausleger, schild_linde, speisekarte
from sitzgruppe import bistrotisch, bugholzstuhl
from tablett import linde_tablett
from theke import bogenschrank, pendelleuchte, tortenvitrine, tresenmodul
from tulpen import tulpen
from vase import blumenvase
from wand import bild_lindenkai, bild_silbersee, wanduhr
from wasser import linde_untersetzer, linde_wasserglas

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
    linde_tasse_leer,
    linde_serviette,
    linde_kruemel,
    linde_wasserglas,
    linde_untersetzer,
    linde_tablett,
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
