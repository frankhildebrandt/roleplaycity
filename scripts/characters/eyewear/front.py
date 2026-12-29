"""Form a continuous curved lens, its eyewire, brow and nose fittings."""

import numpy as np

from eyewear.finishes import glass
from eyewear.mesh import Part, outline, stitch


class Front:
    tolerance = .105
    temple_spread = 10

    def __init__(self, number, cut, *, maker=None, tint=None):
        self.number, self.cut = number, cut
        self.tint = tint or number
        self.frame, self.lens = Part(), Part()
        self.maker = (number - 2) % 16 // 4 if maker is None else maker
        self.metal = ("steel", "gold", "enamel", "rose")[self.maker]
        if number in (2, 5, 18, 33):
            self.metal = "gold"
        elif number in (7, 20, 24):
            self.metal = "copper"
        self.upper = outline(cut.upper, self.tolerance)
        x, y = self.upper[-1]
        self.lower = outline(f"M{x:g} {y:g} " + cut.lower, self.tolerance)
        self.rim = np.vstack((self.upper[:-1], self.lower))
        if cut.shield:
            assert self.upper[0, 0] == self.lower[-1, 0] == 0
        else:
            assert np.array_equal(self.upper[0], self.lower[-1])
            self.rim = self.rim[:-1]

    def depth(self, x):
        """Use a steeper base curve on sport fronts to shield the corners of the eyes."""
        return 169.5 + max(0, self.cut.bend - 15) * .27 - self.cut.bend * (x / 74) ** 2

    def bend(self, points):
        return np.column_stack((points, self.depth(points[:, 0])))

    def pane(self):
        """The two sides of a visor meet on the nose without an eyewire between them."""
        shape = self.rim
        centre = np.array([32, 8] if self.cut.shield else [36, 0])
        x, y = (shape - centre).T
        assert np.all(x*np.roll(y, -1) - y*np.roll(x, -1) < 0), self.number
        n = len(shape)
        rings = 3 if self.cut.shield else 2
        layers = [centre + (shape - centre)*i/rings for i in range(1, rings+1)]
        rows = np.arange(n*rings).reshape(rings, n) + 1
        rows = np.column_stack((rows, rows[:, 0]))
        fan = np.column_stack((np.zeros(n, int), rows[0, 1:], rows[0, :-1]))
        faces = np.vstack([fan, *(stitch(a, b) for a, b in zip(rows, rows[1:]))])
        points = self.bend(np.vstack((centre, *layers)))
        x, y, _ = points.T
        uv = glass(self.tint, .5 + .5*x/shape[:, 0].max(), (shape[:, 1].max()-y)/np.ptp(shape[:, 1]))
        self.lens.append(points, faces, uv)

    def wire(self):
        cut = self.cut
        path = self.bend(self.rim)
        if cut.rim in ("full", "brow"):
            if cut.rim == "brow":
                self.lens.sweep(path, 1.65, 2.1, self.metal, loop=True)
            else:
                x, y = self.rim.T
                width = cut.gauge * (1 + .26 * np.clip(y/15, 0, 1) * (x/68)**2)
                self.frame.sweep(path, width, cut.gauge*.76 + 1, cut.finish,
                                 loop=True, flat=cut.gauge > 3, sides=10)
        else:
            finish = "edge" if self.tint < 18 else "steel"
            self.lens.sweep(path, .82, 1.75, finish, loop=not cut.shield, sides=6)
        if cut.rim in ("upper", "brow", "lower"):
            line = self.bend(self.lower if cut.rim == "lower" else self.upper)
            gauge = cut.gauge * np.interp(np.linspace(0, 1, len(line)), [0, .24, .81, 1], [.72, 1, 1.16, .86])
            self.frame.sweep(line, gauge, cut.gauge*.8, cut.finish, flat=True, sides=10)

    def pins(self):
        """Set matching brass studs in the brow or a pearl and rose pin in a swept wing."""
        if self.number in (6, 9, 22, 23):
            offsets, finishes = (7, 11), ("gold", "gold")
        elif self.number in (14, 31, 32):
            offsets, finishes = (12, 16), ("pearl", "rose")
        else:
            return
        arc = self.upper[::-1]
        distance = np.r_[0, np.cumsum(np.linalg.norm(np.diff(arc, axis=0), axis=1))]
        for offset, finish in zip(offsets, finishes):
            x, y = (np.interp(offset, distance, axis) for axis in arc.T)
            z = self.depth(x) + .38 * self.cut.gauge + (.1 if self.cut.rim == "brow" else .62)
            self.lens.stud((x, y, z), (1.22, 1.22, .65), finish)

    def bridge(self):
        """Join the nasal edges. Separate top bars and screw heads stay undyed."""
        x, y = self.upper[0]
        if self.cut.shield:
            self.frame.sweep(self.bend(self.lower[-4:]), 3.4, 4.5, "grip", flat=True)
            return
        kind = self.cut.bridge
        gauge = self.cut.gauge
        if kind == "key":
            curve = [[0, 10], [.44*x, 10], [.74*x, 9], [.84*x, y+1], [x, y]]
        else:
            rise = 1 if kind in ("flat", "straight") else 4
            curve = [[0, y+rise], [.45*x, y+rise*.9], [.82*x, y+rise*.4], [x, y]]
        width = max(2.1, min(5.8, gauge))
        line = self.bend(np.array(curve))
        self.frame.sweep(line, width, width + .5, self.cut.finish, flat=gauge > 3)
        if kind in ("double", "flat"):
            end = self.upper[np.argmin(abs(self.upper[:, 0] - 22))]
            bar = self.bend(np.array([[0, end[1]], end]))
            self.lens.sweep(bar, 2.1 if kind == "double" else 3.5, 2.7, self.metal, flat=True)
        if self.cut.rim == "bare":
            self.mount(x, y, 1)

    def mount(self, x, y, side):
        """Clamp a drilled rimless lens from the front with a contrasting pivot."""
        end = x + side*4
        z = self.depth(end)
        self.frame.sweep([(x, y, self.depth(x)), (end, y, z+1)], 3.1, 2.5, "polish")
        self.lens.stud((end, y, z+2.2), (1.25, 1.25, .65), self.metal)

    def rest(self):
        """A narrow bent shank carries the contact pad on each side of the nose."""
        x, y = self.upper[0] if not self.cut.shield else (8, 3)
        line = [(x, y, self.depth(x)), (x, 0, self.depth(x)-5), (7.3, -4, 156)]
        self.lens.sweep(line, 1.1, 1.2, "pad", axis=(1, 0, 0), sides=6)
        self.lens.stud((7.2, -4.7, 155), (1.5, 3.7, 2.65), "pad")

    def build(self):
        self.wire()
        self.pins()
        self.bridge()
        self.rest()
        self.pane()
