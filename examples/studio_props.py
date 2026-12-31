"""One packed finish per instrument, plus the studio's existing illuminated display."""

from math import cos, pi, sin

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from examples.finish import Finish, normals
from examples.glow import Glow
from examples.restaurant.export import append, material
from objects.output import Batch, Output

RUBBER = ("#202225", .83, 0)
IRON = ("#42494e", .38, .68)
NICKEL = ("#bfc1b9", .27, .91)
BRASS = ("#cfaa71", .34, .84)
BLACK = ("#161a1e", .48, 0)


def pixels(data):
    return Image.fromarray(np.clip(np.rint(data), 0, 255).astype("uint8"))


class Sheet:
    """Draw colour, packed finish and physical height independently in pixel coordinates."""

    def __init__(self, x, y, columns, *, map_size=(256, 256)):
        self.map_size = map_size
        self.palette = x, y, columns
        self.rgb = Image.new("RGB", (512, 512), "#34393a")
        self.orm = Image.new("RGB", self.rgb.size, (255, 135, 0))
        self.height = Image.new("L", self.rgb.size, 128)

    def swatches(self, levels):
        """Reserve small flat patches for the machined parts, shared across distances."""
        points = {}
        x, y, columns = self.palette
        for model in levels:
            for paint, _ in model.parts:
                if isinstance(paint, tuple) and paint not in points:
                    colour, rough, metal = paint
                    u, v = x + len(points) % columns * 24, y + len(points) // columns * 24
                    assert u + 24 <= self.rgb.width and v + 24 <= self.rgb.height
                    rect = u, v, u+23, v+23
                    ImageDraw.Draw(self.rgb).rectangle(rect, colour)
                    ImageDraw.Draw(self.orm).rectangle(rect, Finish(rough, metal).packed)
                    points[paint] = (u+12, v+12)
        return points

    def source(self, levels):
        """Use the restaurant exporter's material and vertex paths with a custom relief map."""
        assert not any(m.boxes for m in levels), "Use the full exporter for models with colliders"
        out = Output()
        points = self.swatches(levels)
        # Average the fine slopes before reducing the maps, then restore unit length.
        relief = normals(self.height, Finish(.5, depth=1.1))
        vectors = np.asarray(relief.resize(self.map_size, Image.Resampling.BOX))/127.5-1
        vectors /= np.linalg.norm(vectors, axis=2, keepdims=True)
        vectors[abs(vectors) < .012] = 0
        finish = self.orm.resize(self.map_size, Image.Resampling.BOX)
        packed = pixels(np.rint(np.asarray(finish)/4)*4)
        body = material(out, self.rgb, maps=(packed, pixels(127.5+127.5*vectors)))
        screens = {}
        for lod, model in enumerate(levels):
            groups = {body: Batch(out, body, True)}
            for paint, part in model.parts:
                if isinstance(paint, Glow):
                    if paint not in screens:
                        index = material(out, paint.paint(), paint.strength)
                        out.doc["materials"][index]["pbrMetallicRoughness"]["roughnessFactor"] = .24
                        screens[paint] = index
                    index = screens[paint]
                    if index not in groups:
                        groups[index] = Batch(out, index, True)
                    append(groups[index], part, part.uv0)
                else:
                    uv = part.uv0 if paint is None else np.broadcast_to(points[paint], part.uv0.shape)
                    append(groups[body], part, uv / self.rgb.size)
            out.level(lod, groups)
            out.doc["nodes"][-1]["name"] = f"LOD{lod}_visual"
        return out.encode()


def strip(n):
    """Connect two matching open contours, keeping the UV seam at their endpoints."""
    return [tri for i in range(n) for tri in ((i, i+1, i+n+2), (i, i+n+2, i+n+1))]


class Shell:
    """Stack rounded profiles with true circular corners and independent edge chamfers."""

    def __init__(self, m, size, radius, *, at=None, turn=None):
        self.model, self.placement = m, dict(at=at, turn=turn)
        steps = (4, 1, 0)[m.lod]
        self.count = steps + 1
        self.corners = np.repeat([(1, 1), (-1, 1), (-1, -1), (1, -1)], self.count, axis=0)
        angles = [pi/2*(i+j/steps) for i in range(4) for j in range(steps+1)] if steps else []
        self.radial = np.array([(cos(a), sin(a)) for a in angles]) if steps else self.corners
        self.half, self.radius = np.array(size)/2, radius

    def ring(self, z, inset):
        xy = self.corners*(self.half-self.radius) + self.radial*(self.radius-inset)
        return np.column_stack((xy, np.full(len(xy), z)))

    def walls(self, profile):
        """Each row gives elevation, inset and finish of the band below it."""
        for (z, a, _), (h, b, paint) in zip(profile, profile[1:]):
            low, high = self.ring(z, a), self.ring(h, b)
            for i in range(4):
                indices = (i*self.count + np.arange(self.count+1)) % len(low)
                points = np.vstack((low[indices], high[indices]))
                uv = None
                if callable(paint):
                    run = np.linalg.norm(np.diff(low[indices], axis=0), axis=1)
                    uv = paint(i, np.r_[0, run.cumsum()])
                normal = None
                if self.count > 1:
                    sides = np.column_stack((self.radial[indices]*(h-z), np.full(len(indices), b-a)))
                    normal = np.tile(sides/np.linalg.norm(sides, axis=1)[:, None], (2, 1))
                shape = gw.mesh(points, strip(self.count), uv0=uv, normals=normal, **self.placement)
                self.model.put(paint if uv is None else None, shape)

    def cap(self, z, inset, paint, *, bottom=False, window=None, offset=(0, 0)):
        """Close a profile or frame an inset screen with a single outward skin."""
        points = self.ring(z, inset)
        n = len(points)
        if window:
            xy = self.corners[::self.count]*np.array(window)/2 + offset
            inner = np.column_stack((xy, np.full(4, z)))
            points = np.vstack((points, inner))
            faces = [(i, (i+1) % n, n+i//self.count) for i in range(n)]
            faces += [((i+1)*self.count % n, n+(i+1) % 4, n+i) for i in range(4)]
        else:
            faces = [(0, i, i+1) for i in range(1, n-1)]
        if bottom:
            faces = [(c, b, a) for a, b, c in faces]
        uv = None
        if callable(paint):
            uv, paint = paint(points[:, :2]), None
        self.model.put(paint, gw.mesh(points, faces, uv0=uv, **self.placement))
