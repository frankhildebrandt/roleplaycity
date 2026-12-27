"""Build exactly one object at its own local origin."""

from greenware import declare

from model import Model
from recipes import RECIPES

PARAMS = {"model": declare.choice("shop_regalfeld", list(RECIPES), describe="Shop asset ID")}


def build(p):
    item = Model()
    RECIPES[p.model](item)
    return item.finish()
