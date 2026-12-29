"""Measure the front panels against the shipped skin triangles on both adult rigs."""

from argparse import ArgumentParser
from pathlib import Path
import subprocess

import numpy as np

from wardrobe_assets import Library


def gaps(points, triangles):
    """Cast parallel rays along +Z, testing only triangles in the same 10 mm cell."""
    xy = points[:, :2]
    lo = triangles[:, :, :2].min(axis=1)
    hi = triangles[:, :, :2].max(axis=1)
    cells = np.floor(xy / 10).astype(int)
    ids = cells[:, 0] + cells[:, 1] * 64
    order = np.argsort(ids)
    result = np.full(len(points), np.inf)
    for group in np.split(order, np.flatnonzero(np.diff(ids[order])) + 1):
        corner = cells[group[0]] * 10
        nearby = ((hi >= corner) & (lo <= corner + 10)).all(axis=1)
        if not nearby.any():
            continue
        a, b, c = np.moveaxis(triangles[nearby], 1, 0)
        u, v = b - a, c - a
        area = u[:, 0] * v[:, 1] - u[:, 1] * v[:, 0]
        area[np.abs(area) < 1e-10] = np.nan
        x, y = np.moveaxis(xy[group, None] - a[:, :2], 2, 0)
        s = (x * v[:, 1] - y * v[:, 0]) / area
        t = (y * u[:, 0] - x * u[:, 1]) / area
        z = a[:, 2] + s * u[:, 2] + t * v[:, 2]
        hit = (s >= 0) & (t >= 0) & (s + t <= 1)
        result[group] = np.where(hit, z, np.inf).min(axis=1) - points[group, 2]
    return result


def check(nose):
    """Compare the full set of fabrics, switching to a finer grid for nasal extremes."""
    rigs = {str(i): Library(body).garment("skin") for i, body in enumerate(("male", "female"), 1)}
    command = ["luajit", "tests/mask_samples.lua"]
    if nose:
        command.append("--nose")
    samples = subprocess.check_output(command, cwd=Path(__file__).resolve().parents[1], text=True)
    total, hits, leaves, closest = 0, 0, 0, np.inf
    for block in samples.split("#")[1:]:
        description, rows = block.split("\n", 1)
        body, *targets = description.split()
        skin, faces, morphs = rigs[body]
        vertices = skin.copy()
        for key in targets:
            vertices += morphs[key]
        triangles = vertices[faces] * 1000 - [0, 1700 if body == "1" else 1588, 0]
        triangles = triangles[triangles[:, :, 1].max(axis=1) > -215]
        values = np.fromstring(rows, sep=" ").reshape(-1, 6)
        leaf = values[:, 0] == 20
        rims = np.unique(values[leaf], axis=0)
        assert set(rims[:, 2]) == {0, 1}
        leaves += len(rims)
        values = np.vstack((values[~leaf], rims))
        gap = gaps(values[:, 3:], triangles)
        worst = gap.argmin()
        assert gap[worst] > 1, (description, values[worst], gap[worst])
        closest = min(closest, gap[worst])
        total += len(values)
        hits += np.isfinite(gap).sum()
    per_cut = 64 * 17 * 9 if nose else 5 * 29 * 21
    combinations = 2 * 15 + 4 * 3
    assert total - leaves == 2 * 3 * combinations * 2 * per_cut and hits > total * .85
    print(f"PASS mask panels | {total} samples including {leaves} leaf points, "
          f"{hits} skin hits, {closest:.2f} mm minimum clearance")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--nose", action="store_true", help="Check all extreme nose combinations at the bridge.")
    check(parser.parse_args().nose)
