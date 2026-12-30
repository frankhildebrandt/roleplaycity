"""Describe one negligee as a table row and sew its bodice, skirt, edges and trims into a single garment."""

from collections.abc import Callable
from dataclasses import dataclass
from types import SimpleNamespace

import numpy as np

from corvane import negligees_bodice as bodice
from corvane import negligees_skirt as skirt
from corvane.negligees_hull import Hull
from corvane.negligees_loose import Loose
from dresses.shell import Shell, loops, packed
from layers_mesh import boundary
from underwear import elastic, finish
from underwear.panels import CLOTH, LACE, SKIN, STITCH


def even(angle):
    """Cut the hem level."""
    return np.zeros_like(angle)


@dataclass(frozen=True)
class Gown:
    """Fields measure mm, the hem a share of the hip height, flare metres at seam 0, hip 1 and hem 2."""

    front: Callable
    rear: Callable
    arm: Callable
    seam: int = 310
    hem: float = 0.45
    flare: tuple = ((0, 0), (1, 0), (2, 0.09))
    folds: int = 9
    ripple: float = 0.010
    start: float = 0.5
    pleat: bool = False
    edge: Callable = even
    slits: tuple = ()
    border: tuple = ()
    belt: tuple = ()
    gores: Callable | None = None
    train: float = 0
    round: float = 0.75
    columns: int = 72
    ease: float = 2
    sewn: tuple = ()
    trims: tuple = ()
    style: str = "slip"
    sleeve: float = 0   # Every sleeve is either sewn to the skin or closed cloth of its own.

    @property
    def width(self):
        """Half the finished hem in metres, as the stride of the shared skirts expects it."""
        return 0.182 + self.flare[-1][1]


def upper(shell, piece, model, seam):
    """Add the cloth of the bodice with its facings and elastics. Return the ring at the seam."""
    v = piece.values
    cloth = piece.faces[piece.material >= CLOTH]
    roles = piece.material[piece.material >= CLOTH]
    rings = list(loops(cloth))
    waist = min(rings, key=lambda ring: v["y"][ring].mean())
    v["outer"][waist, 1] = seam
    rims = [ring for ring in rings if ring is not waist]
    edges = boundary(cloth)
    edges = edges[~np.isin(edges, waist).all(axis=1)]
    rim, inverse = np.unique(edges, return_inverse=True)
    a, b = edges.T
    c, d = inverse.reshape(-1, 2).T + len(piece.points)
    facing = np.vstack((np.column_stack((b, a, c)), np.column_stack((b, c, d))))
    start = len(piece.points) + len(rim)
    tubes, bands, tube, _, repeat = elastic.sew(piece, cloth, start, rims)

    def lined(data):
        return np.concatenate((data, data[rim], repeat(data)))
    points = np.vstack((v["outer"], piece.points[rim], tube))
    rows = packed(points, {key: lined(v[key]) for key in model.deltas}, lined(v["weights"]))
    faces = np.vstack((cloth, facing, tubes))
    trim = np.repeat(np.concatenate((roles, np.full(len(facing), STITCH), bands))[:, None], 3, axis=1)
    if "lace" in v:
        trim = np.where((trim == LACE) & (lined(v["lace"])[faces] > 0.5), 5, trim)
    used, local = np.unique(faces, return_inverse=True)
    shell.add(rows[used])
    shell.panel(local.reshape(-1, 3), trim)
    return np.searchsorted(used, waist)


def make(block, index, gown):
    """Export the skin around the cut and the draped cloth."""
    model = block.model
    piece = bodice.draft(block, gown)
    for detail in gown.sewn:
        detail(piece)
    finish.skin(piece, model, f"dressTrim{index}", SKIN)
    shell = Shell()
    waist = upper(shell, piece, model, block.shoulder - 0.001 * gown.seam)
    drape = skirt.sew(shell, model, waist, gown)
    v = piece.values
    body = packed(piece.points, {key: v[key] for key in model.deltas}, v["weights"])
    used = np.unique(piece.faces[piece.material >= CLOTH])
    cloth = np.column_stack((v["outer"], body[:, 3:]))[used]
    loose = Loose(shell, piece, body, model, Hull(cloth, drape, block.shoulder), block.width / 175)
    for trim in gown.trims:
        trim(SimpleNamespace(loose=loose, model=model, hull=loose.hull, piece=piece, drape=drape))
    shell.export(model, f"dress{index}", draped=True)
