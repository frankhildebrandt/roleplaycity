"""The function name after kneipe_ is the stable catalogue ID."""

from annex import anbau
from backroom import bueroschild, dienstplan, reservierungsbuch, seifenspender, wc_schild
from bar import regal, tresen, tresen_kurz, tresenecke, zapfanlage
from building import haus, tuer, wetterdach
from drinks import bierdeckel, kaigold, knabberschale, pils, roter_priel, sanddorn, wasserglas
from harbour import pflanzfass, rettungsring, strandhafer, wimpelkette
from lamps import haengelampe, wandlaterne, windlicht
from opener import flaschenoeffner
from seating import barhocker, fasstisch, polsterbank, stammtisch, teppich
from service import bon, kronkorken, wasserglas_benutzt
from signs import (ausleger, dartpfeil, dartscheibe, getraenkekarte, hausschild,
                   kuestenbild, stammschild, tafel, wappen, wurflinie)

RECIPES = {"kneipe_" + recipe.__name__: recipe for recipe in (
    haus, tuer, wetterdach, anbau, bueroschild, wc_schild, dienstplan, reservierungsbuch, seifenspender,
    kaigold, roter_priel, sanddorn, pils, wasserglas, bierdeckel, knabberschale,
    flaschenoeffner, kronkorken, bon, wasserglas_benutzt,
    tresen, tresen_kurz, tresenecke, regal, zapfanlage,
    barhocker, fasstisch, polsterbank, stammtisch, teppich,
    haengelampe, wandlaterne, windlicht, pflanzfass, strandhafer,
    rettungsring, wimpelkette, hausschild, wappen, ausleger, getraenkekarte,
    kuestenbild, stammschild, dartscheibe, dartpfeil, tafel, wurflinie,
)}
