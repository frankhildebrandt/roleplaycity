"""Additional joinery profiles for the restaurant kit. Author in metres, Z up, -Y front."""

from math import cos, pi, sin

import greenware as gw
from greenware.geom import profile_rounded_rect

from examples.restaurant.model import Model


class Salon(Model):
    def slab(self, paint, at, size, radius):
        """Extrude a rounded horizontal slab about its centre."""
        x, y, z = at
        w, d, h = size
        outline = profile_rounded_rect(w, d, radius, corner_steps=(4, 2, 1)[self.lod])
        self.put(paint, gw.loft([outline], h, at=(x, y, z - h/2), crease_deg=65))

    def arch(self, paint, at, w, h, depth=0):
        """Round-headed frame or matching UV print, mounted by its lower back edge."""
        radius, n = w/2, self.sides(24)
        outline = [(-radius, 0), (radius, 0)]
        outline += [(radius*cos(pi*i/n), h - radius + radius*sin(pi*i/n)) for i in range(n+1)]
        if depth:
            self.put(paint, gw.loft([outline], depth, axis="-y", at=at, crease_deg=48))
        else:
            points = [(x, 0, z) for x, z in outline]
            uv = [(.5+x/w, 1-z/h) for x, z in outline]
            faces = [(0, i, i+1) for i in range(1, len(points)-1)]
            self.put(paint, gw.mesh(points, faces, uv0=uv, at=at))

    def trim(self, paint, at, w, h, thick, depth):
        """A raised rectangular moulding centred on a vertical front."""
        x, y, z = at
        for sign in (-1, 1):
            self.box(paint, (x, y, z+sign*(h-thick)/2), (w, depth, thick))
            self.box(paint, (x+sign*(w-thick)/2, y, z), (thick, depth, h-2*thick))

    def wall(self, name, paint, at, size):
        """Use the same measurements for the finished wall and its collision box."""
        self.box(paint, at, size)
        self.solid(name, at, size)
