"""Common finishes and structural pieces, in metres with the doorway facing -Y."""

from math import atan2, degrees, dist, hypot

import greenware as gw
from examples.finish import Finish
from examples.glow import lamp
from examples.restaurant.model import Model

INK, IRON, ZINC, GLASS = "#192932", "#364953", "#92ABA7", "#436472"
BONE, BRASS, OAK, TAR = "#F5E9CE", "#E1AB51", "#925F3F", "#342F2A"
TEAL, SEA, RUST, RED = "#125255", "#2B817B", "#A45132", "#B4352D"
EMBER, LAMP = lamp("#FF632E"), lamp("#FFE0A0")

FINISHES = {
    IRON: Finish(.58, .54), ZINC: Finish(.36, .51), GLASS: Finish(.2, .28),
    BRASS: Finish(.47, .32), TEAL: Finish(.54), RED: Finish(.47),
}


class Dock(Model):
    def block(self, name, colour, at, size, bevel=0):
        self.solid(name, at, size)
        return self.box(colour, at, size, bevel)

    def beam(self, colour, start, end, width, height=None):
        """Use square sections for joists, angle irons and mast braces in any plane."""
        dx, dy, dz = (b-a for a, b in zip(start, end))
        pitch = degrees(atan2(-dz, hypot(dx, dy)))
        turn = (0, pitch, degrees(atan2(dy, dx)))
        centre = tuple((a+b)/2 for a, b in zip(start, end))
        return self.box(colour, centre, (dist(start, end), width, height or width), turn=turn)

    def face(self, colour, *points):
        """Thin stock such as a flag or an open hull can be seen from both sides."""
        triangles = [(0, i, i+1) for i in range(1, len(points)-1)]
        uv = [(0, 1), (1, 1), (1, 0), (0, 0)] if callable(colour) else None
        self.put(colour, gw.mesh(points, triangles, uv0=uv))
        self.put(colour, gw.mesh(points, [(a, c, b) for a, b, c in triangles], uv0=uv))

    def board(self, image, width, height):
        """Anchor an enamel sign at the centre of its back face."""
        self.framed(IRON, (0, -.047, 0), (width, .094, height), image,
                    (width-.074, height-.074), .014)
        if self.near:
            self.box(ZINC, (0, -.062, height/2+.026), (width+.08, .162, .052))
        if self.fine:
            for x in (-width/2+.09, width/2-.09):
                for z in (-height/2+.088, height/2-.088):
                    self.disc(BRASS, (x, -.1, z), .019, .018, "+y", 8)

    def waymark(self, image):
        """One double-sided enamel marker at the beginning of each trail."""
        self.block("post", TAR, (0, 0, 1.152), (.162, .162, 2.445))
        self.box(ZINC, (0, 0, 2.399), (.208, .208, .058))
        self.solid("panel", (0, -.108, 1.91), (2.15, .091, .586))
        self.framed(IRON, (0, -.108, 1.91), (2.15, .091, .586), image, (2.08, .525), .011, both=True)
        if self.near:
            self.box(IRON, (0, 0, .224), (.212, .211, .525))
            self.box(BRASS, (0, 0, 1.417), (.169, .171, .076))
        if self.fine:
            for x in (-.99, .99):
                self.disc(BRASS, (x, -.162, 1.91), .024, .027, "+y", 8)
