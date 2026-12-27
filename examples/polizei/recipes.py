"""Each named recipe is an independently exportable asset."""

from city import stadtwache
from coast import landwache, miniposten
from custody import kopfkissen, pritsche, sanitaermodul, sichtschutz, wolldecke, zellenlicht
from directory import (besprechung, etagenplan, fuehrung, kaffeekueche, leitung, pause,
                       personal, umkleide, verhoer, waffenausgabe)
from equipment import aufnahmegeraet, lagebild, tischschild, transportkoffer, waffenschrank
from forecourt import flagge, pflaster
from garden import gruenlilie, hortensie, topf
from grilles import gewahrsam, zelle_01, zelle_02, zelle_03, zellenfront, zellentuer
from lights import deckenlicht, schreibtischlampe, wandlicht
from joinery import besprechungstisch, ordner, regal, schalter, schliessfach, schreibtisch
from kitchen import kaffeeautomat, kuechenblock, kuehlschrank, spuele, wandregal
from office import akten, becher, formular, funkgeraet, notebook, pinnwand, revierkarte
from seating import drehstuhl, stuhl, wartebank
from side_entry import aussentuer, seitendach, wegweiser
from signs import ausgang, dienst, empfang, fussmatte, gespraech, schild_land, schild_posten, schild_stadt, stele, wanduhr
from stairs import treppe
from storeys import dienstetage, leitungsetage
from tiles import fliesenbild
from welfare import papierhalter, spiegel, umkleidebank, waschbecken, wc, wc_tuer
from wing import zellentrakt

MODELS = (
    stadtwache, dienstetage, leitungsetage, treppe, landwache, miniposten,
    zellentrakt, zellenfront, zellentuer, gewahrsam, zelle_01, zelle_02, zelle_03,
    aussentuer, seitendach, wegweiser,
    papierhalter, spiegel, umkleidebank, waschbecken, wc, wc_tuer,
    kaffeeautomat, kuechenblock, kuehlschrank, spuele, wandregal,
    aufnahmegeraet, lagebild, tischschild, transportkoffer, waffenschrank,
    besprechung, etagenplan, fuehrung, kaffeekueche, leitung, pause, personal, umkleide, verhoer, waffenausgabe,
    pritsche, kopfkissen, wolldecke, sanitaermodul, sichtschutz, zellenlicht, fliesenbild,
    stuhl, wartebank, drehstuhl,
    deckenlicht, schreibtischlampe, wandlicht, pflaster, flagge, topf, gruenlilie, hortensie,
    schalter, schreibtisch, besprechungstisch, schliessfach, regal, ordner,
    akten, becher, formular, funkgeraet, notebook, pinnwand, revierkarte,
    schild_stadt, schild_land, schild_posten, gespraech, dienst, ausgang, empfang, wanduhr, stele, fussmatte,
)
