"""Draw sportswear on a flat canvas that keeps its fields up to date through every cut."""

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from dresses.shell import loops
from gltf import normals
from layers_mesh import boundary
from corvane.active_fields import both
from corvane.active_hem import Hem
from underwear.flounces import spread, unit
from underwear.notions import anchor, fastener
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH

# Cloth that waits while another part of the piece is cut.
PATCH, WAIT, SEWN, HELD = -4, -5, -6, -7


class Canvas:
    """Carry the pattern coordinates of one piece through every cut."""

    def __init__(self, piece, block, *, lower=False):
        self.piece, self.block, self.lower = piece, block, lower
        x, y, z = piece.points.T
        if lower:
            x, y, back = 1000 * x, 1000 * (y - block.hip), fade(-0.080, 0.008, z)
        else:
            x, y, back = 175 * x / block.width, 1000 * (y - block.shoulder), fade(-0.055, 0.005, z)
        piece.values.update(x=x, y=y, back=back, raised=np.zeros_like(x))
        self.reach = (block.hip - block.model.joints["calf_r"][1]) / 0.440
        self.trim = None

    def __getattr__(self, name):
        """Read the current state of a field, also after later cuts have added points."""
        try:
            return self.piece.values[name]
        except KeyError:
            raise AttributeError(name) from None

    @property
    def side(self):
        """Measure millimetres from the middle, the same on both sides."""
        return abs(self.x)

    @property
    def depth(self):
        """Measure millimetres from the side seam towards the back."""
        return 1000 * self.piece.points[:, 2] + 30

    def mix(self, front, back):
        """Lead one field over the shoulder or the hip into another."""
        return front + self.back * (back - front)

    @property
    def front(self):
        """Limit a line or a panel to the front."""
        return 400 * (0.5 - self.back)

    @property
    def behind(self):
        """Limit a line or a panel to the back."""
        return 400 * (self.back - 0.5)

    def rings(self, wanted):
        """List the points of the shared edges that meet a condition on their pattern coordinates."""
        return [self.piece.points[ring] for ring in loops(self.piece.faces) if wanted(self.x[ring], self.y[ring])]

    def throat(self):
        """Measure the distance from the edge shared with the head."""
        ring, = self.rings(lambda x, y: y.min() > 40)
        share = np.linspace(0, 1, 12, endpoint=False)[:, None, None]
        edge = (ring + share * (np.roll(ring, -1, axis=0) - ring)).reshape(-1, 3)
        return 1000 * cKDTree(edge).query(self.piece.points)[0]

    def cuff(self):
        """Measure the distance from a flat section just inside the edges shared with both arms."""
        fields = []
        for ring in self.rings(lambda x, y: abs(x).min() > 190):
            centre = ring.mean(axis=0)
            axis = np.linalg.svd(ring - centre)[2][2]
            axis *= np.sign(axis[0] * centre[0])
            limit = np.min((ring - centre) @ axis)
            fields.append(1000 * (limit - (self.piece.points - centre) @ axis))
        return both(*fields)

    def inner(self):
        """Stay clear of the edges shared with the head and the arms, which no cut may divide."""
        return both(self.throat(), self.cuff()) - 6

    def _from(self, wanted):
        edges = [self.piece.points[ring] for ring in loops(self.piece.faces) if wanted(self.x[ring], self.y[ring])]
        share = np.linspace(0, 1, 12, endpoint=False)[:, None, None]
        rows = [ring + share * (np.roll(ring, -1, axis=0) - ring) for ring in edges]
        near = cKDTree(np.concatenate([row.reshape(-1, 3) for row in rows]))
        return 1000 * near.query(self.piece.points)[0]

    def split(self, field, role=CLOTH):
        """Lay an invisible edge into the cloth along a field."""
        self.piece.cut(field, role, role)

    def refine(self, field, step, axes=("x", "y")):
        """Lay a fine grid into the cloth wherever the field is positive, before a tight curve is cut."""
        self.piece.cut(-(field if self.lower else both(field, self.inner())), PATCH)
        for axis in axes:
            inside = np.unique(self.piece.faces[self.piece.material == PATCH])
            values = getattr(self, axis)[inside]
            for level in np.arange(values.min() + step, values.max(), step):
                self.piece.cut(getattr(self, axis) - level, PATCH, PATCH)
        self.piece.material[self.piece.material == PATCH] = CLOTH

    def shape(self, **fields):
        """Cut the outline. The leg openings of a bottom expose the skin of the legs."""
        self.piece.values.update(fields)
        for name in fields:
            self.piece.cut(self.piece.values[name], LEGS if self.lower and name == "hem" else SKIN)

    def harness(self, front, panel, lay, hang=None):
        """Build the back from a low panel and free straps. Both continue the front at the shoulder and the side seam.
        A strapless front hangs from its own straps. The hem has to be cut before."""
        piece = self.piece
        piece.values.update(bodice=front, body=front + np.clip(2 * self.back - 1, 0, 1) * (panel - front))
        self.shape(rim=self.inner())
        for half, field, straps in (("behind", "body", lay), ("front", "bodice", hang)):
            piece.cut(getattr(self, half), WAIT)
            piece.cut(-piece.values[field], SEWN)
            if straps:
                straps()
            piece.material[piece.material == CLOTH] = SKIN
            piece.material[piece.material == WAIT] = CLOTH
        piece.material[piece.material == SEWN] = CLOTH

    def strap(self, line, width):
        """Lay a free strap along a line. It is only used inside a harness."""
        self.piece.seam(line, width, SEWN)

    def bind(self, name, width, role=STITCH):
        """Edge an outline with tape."""
        self.piece.binding(self.piece.values[name], width, role)

    def limit(self, limits):
        """Hold back all cloth outside the given fields, one after the other, so that every corner stays sharp."""
        names = [f"limit{i}" for i in range(len(limits))]
        self.piece.values.update(zip(names, limits))
        for name in names:
            self.piece.cut(self.piece.values[name], HELD)

    def line(self, field, width, role, *limits):
        """Lay a strip along the zero line of a field. The skin role opens a slit instead."""
        self.piece.values["line"] = field
        self.limit(limits)
        self.piece.seam(self.piece.values["line"], width, role)
        self.free()

    def panel(self, role, *limits):
        """Set a panel of another material into the cloth where all fields are positive."""
        self.limit(limits)
        self.piece.material[self.piece.material == CLOTH] = role
        self.free()

    def free(self):
        """Return the cloth that was held back."""
        self.piece.material[self.piece.material == HELD] = CLOTH

    def lift(self, height):
        """Move the outside of the cloth away from the skin and remember where."""
        self.piece.values["outer"] += 0.001 * height[:, None] * self.normal
        self.piece.values["raised"] += height

    def pad(self, field, height, soft=8, role=CLOTH):
        """Raise the cloth inside a field by some millimetres, with a soft shoulder."""
        self.piece.values["pad"] = field
        self.split(self.pad_field, role)
        self.split(self.pad_field - soft, role)
        self.lift(height * np.clip(self.pad_field / soft, 0, 1))

    @property
    def pad_field(self):
        """Return the outline of the last pad."""
        return self.piece.values["pad"]

    def folds(self, phase, mask, height=3.5):
        """Raise a fold on every whole number of the phase. The mask fades from one to flat cloth at zero."""
        self.piece.values.update(phase=phase, mask=mask)
        visible = self.phase[self.mask > 0.02]
        self.piece.cut(40 * (0.02 - self.mask), PATCH)
        for level in np.arange(np.ceil(2 * visible.min()), 2 * visible.max()) / 2:
            self.piece.cut(40 * (self.phase - level), PATCH, PATCH)
        self.piece.material[self.piece.material == PATCH] = CLOTH
        self.lift(height * self.mask * (0.5 + 0.5 * np.cos(2 * np.pi * self.phase)))

    def lacing(self, half, low, high, pitch=26):
        """Cross flat cords over a closed panel in the middle of the front."""
        def inside():
            return self.front, half - self.side, self.y - low, high - self.y

        for middle in np.arange(low + pitch / 2, high, pitch):
            for sign in (-1, 1):
                self.line(self.y - middle - sign * self.x * pitch / (2 * half), 5, STITCH, *inside())
        self.panel(BAND, *inside())

    def loose(self):
        """Return the loose trim of this piece. It has to follow the last cut."""
        if self.trim is None:
            self.trim = Hem(self.piece, self.block)
        self.trim.piece = self.piece
        return self.trim

    def button(self, x, y, scale=1):
        """Sew a button onto the front."""
        trim, values = self.loose(), self.piece.values
        face, mix = anchor(self.piece, y, x)
        normal = unit(mix @ values["normal"][face])
        across = unit(np.cross([0, 1, 0], normal))
        frame = np.array([across, np.cross(normal, across), normal])
        root = {key: mix @ values[key][face] for key in trim.data}
        for local, faces, role in fastener(False):
            points = mix @ values["outer"][face] + 0.001 * scale * local @ frame
            trim.add(points, faces, role, spread(root, len(points)), np.zeros(len(points)))

    def tail(self, length, keep=None, *, curve=0):
        """Let a shirt hang below the waist as loose cloth. A curve shortens its sides by that share."""
        self.loose().hang(self.hem - 9, length, keep, curve=curve)

    def collar(self, height, keep=None, flare=0.5):
        """Stand a plain collar on the neckline."""
        self.loose().flounce(self.neck - 2, height, keep=keep, out=1, flare=flare, fold=0, rows=4, taper=0.004, swing=0)

    def finish(self):
        """Light raised cloth by its own surface and return the loose trim."""
        piece = self.piece
        faces = piece.faces[piece.material >= 0]
        inner = np.setdiff1d(faces[(self.raised[faces] > 0).any(axis=1)], boundary(faces))
        piece.values["normal"][inner] = normals(piece.values["outer"], faces)[inner]
        return self.trim
