"""Identify the independently rebuildable libraries for the adult shoe lasts."""

from importlib import import_module

PACKS = ("harbour", "overknees", "elegance", "platforms", "track", "salon", "breeze",
         "quarter", "service", "kaje", "docklauf")


def load(pack):
    return import_module(f"footwear.{pack}")
