"""Share one set of pattern coordinates between both halves of a corsage, so that every seam runs through the waist."""

import numpy as np

from complexion import fade
from corvane.sewing import SEAM
from gltf import normals
from underwear.panels import CLOTH, SKIN, STITCH

PATCH, FAR = -4, 1000.0


class Form:
    """Read the pattern of one half in millimetres. `y` starts at the shoulder, `h` at the shared ring and `down` at the
    pelvis. `x` is scaled to a common shoulder width, `wide` is not. Edges that the half does not have lie far away."""

    def __init__(self, piece, block):
        self.piece, self.block = piece, block
        x, y, z = piece.points.T
        piece.values.update(wide=1000 * x, x=x * 175 / block.width, y=1000 * (y - block.shoulder),
                            down=1000 * (y - block.hip), h=1000 * (y - block.hip - SEAM),
                            back=fade(-0.055, 0.005, z), seat=fade(-0.080, 0.008, z))

    def __getattr__(self, name):
        values = self.piece.values
        return values[name] if name in values else np.full(len(values["points"]), FAR)

    @property
    def side(self):
        return abs(self.x)

    def split(self, front, back):
        """Blend a front measure into a back measure around the side seam."""
        return front + self.back * (back - front)

    def trim(self, names, width, *, role=STITCH, away=SKIN):
        """Cut the cloth away where any of the stored edges is negative, then bind them all."""
        for name in names:
            self.piece.cut(self.piece.values[name], away)
        for name in names:
            self.piece.binding(self.piece.values[name], width, role)

    def paint(self, distance, role):
        """Give the plain cloth another material wherever the distance is negative."""
        self.piece.cut(distance, role)

    def line(self, distance, width=3, role=STITCH, *, inside=None):
        """Sew a strip along a line. An optional positive region ends it without a loose tip."""
        if inside is None:
            return self.piece.seam(distance, width, role)
        piece, strip = self.piece, -3
        piece.values["guide"] = distance
        piece.cut(-inside, PATCH)
        piece.cut(piece.values["guide"] - width / 2, strip, PATCH)
        piece.cut(piece.values["guide"] + width / 2, PATCH, strip)
        piece.material[piece.material == strip] = role
        piece.material[piece.material == PATCH] = CLOTH

    def fold(self, region, across, pitch, depth, *, knife=False):
        """Lay raised folds inside a positive region. Cuts along every crest and trough carry the volume."""
        piece = self.piece
        v = piece.values
        v["region"], v["across"] = region, across
        piece.cut(-v["region"], PATCH)
        inside = piece.material == PATCH
        if not inside.any():
            return
        low, high = (edge(v["across"][piece.faces[inside]]) for edge in (np.min, np.max))
        steps = pitch * np.arange(np.floor(low / pitch), np.ceil(high / pitch) + 1)
        for offset in np.sort(np.concatenate((steps, steps + (0.12 if knife else 0.5) * pitch))):
            piece.cut(piece.values["across"] - offset, PATCH, PATCH)
        self.raise_folds(pitch, depth, knife)
        piece.material[piece.material == PATCH] = CLOTH

    def raise_folds(self, pitch, depth, knife):
        """Lift the crests and light them from their own surface. The ring at the waist keeps its shared normal."""
        piece = self.piece
        v = piece.values
        phase = v["across"] / pitch % 1
        crest = np.where(phase < 0.12, phase / 0.12, (1 - phase) / 0.88) if knife else 0.5 + 0.5 * np.cos(2 * np.pi * phase)
        patch = np.zeros(len(crest), bool)
        patch[piece.faces[piece.material == PATCH]] = True
        strength = np.where(patch, fade(0, 7, v["region"]), 0)
        v["outer"] += (0.001 * depth * strength * crest)[:, None] * v["normal"]
        turned = normals(v["outer"], piece.faces[(piece.material >= CLOTH) | (piece.material == PATCH)])
        share = (strength * fade(1, 9, abs(v["h"])))[:, None]
        mixed = v["normal"] + share * (turned - v["normal"])
        v["normal"] = mixed / np.linalg.norm(mixed, axis=1)[:, None]
