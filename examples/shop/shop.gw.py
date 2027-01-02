"""Build exactly one object at its own local origin. Greenware caps a choice at 64, so the recipe goes by number."""

import sys
from pathlib import Path

from greenware import declare

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from model import Model
from recipes import RECIPES

MODELS = list(RECIPES.values())
PARAMS = {"model": declare.number(0, 0, len(MODELS)-1, step=1, describe="Position in RECIPES")}


def build(p):
    item = Model()
    MODELS[int(p.model)](item)
    return item.finish()
