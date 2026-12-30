"""Measure the cropped tops of both rigs. The cloth has to cover the bust on every body shape."""

from pathlib import Path
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "tests"), str(ROOT / "scripts/characters")]

import top_openings
import tops_fit
from corvane.crops import CROPS
from corvane_assets import PACKS, SIZE, VERTICES, neckline, outline, rows, snapped
from corvane_lounge import Rig, different, load
from tattoo_layers import Part
from tops.tailor import loose_sleeve
from underwear_assets import SHAPES
from wardrobe_assets import ASSETS, Library

# Metres below the shoulder joint between which no skin may show on the front.
BUST = (0.105, 0.205)
MESH = 278


def adapt():
    """Tell the shared checks which hems are sewn to the skin, which sleeves hang freely and that the belly may show."""
    top_openings.BOUND_WAIST |= {cut for cut, shirt in CROPS.items() if shirt.cut.drop < 300}
    tops_fit.CROPS |= set(CROPS)
    top_openings.OPEN_SLEEVES |= {cut for cut, shirt in CROPS.items() if loose_sleeve(shirt.cut)}


def shaped(part, build, fitness):
    points = part.points + abs(build) * part.offsets[int(build > 0)]
    return (points + abs(fitness) * part.offsets[2 + int(fitness > 0)])[part.faces]


def bare(trim, shoulder):
    """List the corners of skin that show between the neckline and the lower end of the bust."""
    x, y, z = trim.points[trim.faces].mean(axis=1).T
    down = shoulder - y
    return np.flatnonzero((z < -0.05) & (abs(x) < 0.13) & (down > BUST[0]) & (down < BUST[1]))


def turn(a, b):
    """Return the third component of the cross product of flat vectors."""
    return a[..., 0] * b[..., 1] - a[..., 1] * b[..., 0]


def cups(lib, shoulder, cut):
    """The lining of a mesh top has to fill the whole front, because the cloth around it lets light through."""
    part = snapped(Part(lib, f"topCups{cut}"))
    grid = np.array([(x, shoulder - y) for x in np.linspace(-0.09, 0.09, 13) for y in np.linspace(*BUST, 9)])
    for build, fitness in SHAPES:
        a, b, c = shaped(part, build, fitness)[:, :, :2].transpose(1, 0, 2)
        area = turn(b - a, c - a)
        solid = abs(area) > 1e-9
        a, b, c, area = a[solid], b[solid], c[solid], area[solid]
        u = turn(grid[:, None] - a, c - a) / area
        v = turn(b - a, grid[:, None] - a) / area
        assert ((u > -1e-6) & (v > -1e-6) & (u + v < 1 + 1e-6)).any(axis=1).all(), (cut, build, fitness)


def check(body):
    adapt()
    rig, base, layers = Rig(body), Library(body), Library("layers-" + body)
    trousers = {waist: (layers if name == "shorts" else base).garment(name) for waist, name in tops_fit.TROUSERS.items()}
    cells, counts = {}, []
    for row in rows("crops"):
        name = f"corvane-crops-{row.pack}-{body}"
        assert (ASSETS / f"{name}.glb").stat().st_size <= SIZE, name
        lib, short = Library(name), CROPS[row.cut].cut.drop < 400
        cloth, trim = load(lib, f"top{row.cut}"), load(lib, f"topTrim{row.cut}")
        top_openings.check_join(lib, cloth, trim, rig.head, row.cut)
        tops_fit.coverage(cloth, trim, rig.shoulder, rig.pelvis[1], row.cut)
        neckline(row, cloth, rig.shoulder)
        for waist in (tops_fit.TROUSERS if short else ()):
            top_openings.check_join(lib, cloth, load(lib, f"topTrim{row.cut}_{waist}"), rig.head, row.cut)
            tops_fit.waistband(body, trousers[waist], lib, rig.pelvis, row.cut, waist)
        assert not len(bare(trim, rig.shoulder)), (row.cut, "shows skin at the bust")
        if row.cut == MESH:
            cups(lib, rig.shoulder, row.cut)
        counts.append(len(cloth.points) + len(trim.points))
        cells[row.cut] = outline(cloth)
    assert max(counts) <= VERTICES, counts
    print(f"PASS crops-{body} | {len(counts)} cuts, 63 shapes, closest pair {different(cells)}")


if __name__ == "__main__":
    assert len(CROPS) == 2 * PACKS
    for rig_name in sys.argv[1:] or ("male", "female"):
        check(rig_name)
