"""The function name after kneipe_ is the stable catalogue ID."""

from bar import regal, tresen, tresen_kurz, tresenecke, zapfanlage
from building import haus, tuer, wetterdach
from drinks import bierdeckel, kaigold, knabberschale, pils, roter_priel, sanddorn, wasserglas
from harbour import pflanzfass, rettungsring, strandhafer, wimpelkette
from lamps import haengelampe, wandlaterne, windlicht
from seating import barhocker, fasstisch, polsterbank, stammtisch, teppich
from signs import (ausleger, dartpfeil, dartscheibe, getraenkekarte, hausschild,
                   kuestenbild, stammschild, tafel, wappen, wurflinie)

RECIPES = {"kneipe_" + recipe.__name__: recipe for recipe in (
    haus, tuer, wetterdach,
    kaigold, roter_priel, sanddorn, pils, wasserglas, bierdeckel, knabberschale,
    tresen, tresen_kurz, tresenecke, regal, zapfanlage,
    barhocker, fasstisch, polsterbank, stammtisch, teppich,
    haengelampe, wandlaterne, windlicht, pflanzfass, strandhafer,
    rettungsring, wimpelkette, hausschild, wappen, ausleger, getraenkekarte,
    kuestenbild, stammschild, dartscheibe, dartpfeil, tafel, wurflinie,
)}
