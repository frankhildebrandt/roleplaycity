"""Each named recipe is an independently exportable asset."""

from city import stadtwache
from coast import landwache, miniposten
from custody import kopfkissen, pritsche, sanitaermodul, sichtschutz, wolldecke, zellenlicht
from forecourt import flagge, pflaster
from garden import gruenlilie, hortensie, topf
from grilles import gewahrsam, zelle_01, zelle_02, zelle_03, zellenfront, zellentuer
from lights import deckenlicht, schreibtischlampe, wandlicht
from joinery import besprechungstisch, ordner, regal, schalter, schliessfach, schreibtisch
from office import akten, becher, formular, funkgeraet, notebook, pinnwand, revierkarte
from seating import drehstuhl, stuhl, wartebank
from signs import ausgang, dienst, empfang, fussmatte, gespraech, schild_land, schild_posten, schild_stadt, stele, wanduhr
from tiles import fliesenbild
from wing import zellentrakt

MODELS = (
    stadtwache, landwache, miniposten,
    zellentrakt, zellenfront, zellentuer, gewahrsam, zelle_01, zelle_02, zelle_03,
    pritsche, kopfkissen, wolldecke, sanitaermodul, sichtschutz, zellenlicht, fliesenbild,
    stuhl, wartebank, drehstuhl,
    deckenlicht, schreibtischlampe, wandlicht, pflaster, flagge, topf, gruenlilie, hortensie,
    schalter, schreibtisch, besprechungstisch, schliessfach, regal, ordner,
    akten, becher, formular, funkgeraet, notebook, pinnwand, revierkarte,
    schild_stadt, schild_land, schild_posten, gespraech, dienst, ausgang, empfang, wanduhr, stele, fussmatte,
)
