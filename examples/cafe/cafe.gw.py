"""Select one independently placeable object with --params."""

from formen import Werk
from greenware import declare
from rezepte import BY_ID

PARAMS = {"objekt": declare.choice("bistrotisch", list(BY_ID), describe="Model ID")}


def build(p):
    kit = Werk("cafe")
    BY_ID[p.objekt](kit)
    return kit.build()
