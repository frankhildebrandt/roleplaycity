"""Hang the Corvane nightgowns over the inner shorts and seat them: corvane_gowns.py nightgowns [CUT ...]."""

from importlib import import_module
import sys

import corvane_assets
from klint_dresses.check import Fitting
from wardrobe_assets import Library


if __name__ == "__main__":
    series, cuts = sys.argv[1], set(map(int, sys.argv[2:]))
    patterns = import_module("corvane." + series).PATTERNS
    for rig in ("male", "female"):
        fitting, count = Fitting(rig, corvane_assets.snapped), 0
        for row in corvane_assets.rows(series):
            if cuts and row.cut not in cuts:
                continue
            try:
                fitting.try_on(Library(f"corvane-{series}-{row.pack}-{rig}"), row.cut, patterns[row.cut])
            except AssertionError as error:
                raise AssertionError(f"{rig} {row.cut} {row.name}") from error
            count += 1
        print(f"PASS {rig} {series} | {count} gowns standing and seated", flush=True)
