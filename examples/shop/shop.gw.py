"""Build exactly one object at its own local origin."""

import sys
from pathlib import Path

from greenware import declare

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from model import Model
from recipes import RECIPES

PARAMS = {"model": declare.choice("shop_regalfeld", list(RECIPES), describe="Shop asset ID")}


def build(p):
    item = Model()
    RECIPES[p.model](item)
    return item.finish()
