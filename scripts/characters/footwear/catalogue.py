"""Identify the independently rebuildable libraries for the adult shoe lasts."""

from importlib import import_module

PACKS = ("harbour", "overknees", "elegance", "platforms", "track", "salon", "breeze",
         "quarter", "service", "kaje", "docklauf",
         "klint-city", "klint-night", "klint-day", "klint-studio", "boardwalk", "plush")


def load(pack):
    if pack.startswith("klint-"):
        return import_module(f"klint_shoes.{pack.removeprefix('klint-')}")
    return import_module(f"footwear.{pack}")
