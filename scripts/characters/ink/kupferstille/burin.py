"""An engraver's needle for the Kupferstille series.

Shapes use the 256-unit drawing space shared by all sheets. Line weights are millimetres on the skin,
so a wrist piece and a full sleeve show the same stroke next to each other.
"""

from cmath import phase, rect
from math import ceil, degrees, hypot, pi, radians, sin
from random import Random
import re

from PIL import Image, ImageChops, ImageDraw

SIDE = 512
SPACE = 256
SCALE = 8

# Skin texels cover 0.5 to 1.4 mm. Anything thinner than HAIR turns grey instead of finer.
BOLD, CONTOUR, FINE, HAIR = 2.9, 2.1, 1.6, 1.25


def trace(data):
    """Flatten M, L, Q, C, S and Z. S runs a smooth curve through every following point."""
    if not isinstance(data, str):
        return [list(data)]
    paths, points, command = [], [], None
    parts = re.findall(r"([MLQCSZ])([^MLQCSZ]*)", data)
    for command, body in parts:
        n = [float(v) for v in re.findall(r"-?\d*\.?\d+", body)]
        nodes = [complex(a, b) for a, b in zip(n[::2], n[1::2])]
        if command == "M":
            points = [nodes[0]]
            paths.append(points)
            points.extend(nodes[1:])
        elif command == "L":
            points.extend(nodes)
        elif command == "Z":
            points.append(points[0])
        elif command == "S":
            points.extend(spline([points[-1]] + nodes)[1:])
        else:
            size = 2 if command == "Q" else 3
            for i in range(0, len(nodes), size):
                points.extend(bezier(points[-1], *nodes[i:i+size]))
    return paths


def bezier(a, b, c, d=None):
    for i in range(1, 25):
        t = i/24
        s = 1-t
        yield (s*s*a + 2*s*t*b + t*t*c) if d is None else (s**3*a + 3*s*s*t*b + 3*s*t*t*c + t**3*d)


def spline(nodes, closed=False):
    """Centripetal enough for hand-placed nodes: a uniform Catmull-Rom curve."""
    n = len(nodes)
    at = (lambda i: nodes[i % n]) if closed else (lambda i: nodes[max(0, min(n-1, i))])
    result = [nodes[0]]
    for i in range(n if closed else n-1):
        a, b, c, d = at(i-1), at(i), at(i+1), at(i+2)
        for k in range(1, 13):
            t = k/12
            result.append(.5*(2*b + (c-a)*t + (2*a-5*b+4*c-d)*t*t + (3*b-a-3*c+d)*t**3))
    return result


def loop(text):
    """A closed smooth outline through the listed points."""
    n = [float(v) for v in text.split()]
    return spline([complex(a, b) for a, b in zip(n[::2], n[1::2])], True)


def resample(points, count):
    """Even steps along the length, including both ends."""
    total = [0.0]
    for a, b in zip(points, points[1:]):
        total.append(total[-1]+abs(b-a))
    result, i = [], 0
    for k in range(count):
        want = total[-1]*k/max(1, count-1)
        while i < len(points)-2 and total[i+1] < want:
            i += 1
        step = total[i+1]-total[i]
        result.append(points[i] + (points[i+1]-points[i])*((want-total[i])/step if step else 0))
    return result


def length(points):
    return sum(abs(b-a) for a, b in zip(points, points[1:]))


class Burin:
    """Every local frame draws into the same mask. A frame scales shapes but never the needle."""

    def __init__(self, image, unit, origin=0j, axis=1+0j, flip=False):
        self.image, self.unit = image, unit
        self.origin, self.axis, self.flip = origin, axis, flip
        self.pen = ImageDraw.Draw(image)

    def at(self, x=0, y=0, angle=0, scale=1, flip=False):
        axis = self.axis*rect(scale, radians(-angle if self.flip else angle))
        return Burin(self.image, self.unit, self.project(complex(x, y)), axis, self.flip != flip)

    def sides(self, x=128):
        """The same half twice, reflected about a vertical line."""
        return self, self.at(2*x, 0, flip=True)

    def project(self, z):
        return self.origin + self.axis*(-z.conjugate() if self.flip else z)

    def pixels(self, points):
        return [(z.real*SCALE, z.imag*SCALE) for z in map(self.project, points)]

    def mm(self, value):
        """Millimetres on the skin expressed in this frame's own coordinates."""
        return value*self.unit/abs(self.axis)

    def width(self, weight):
        return max(1.0, weight*self.unit*SCALE)

    def line(self, data, weight=CONTOUR, ink=255):
        """An even stroke with round ends."""
        w = self.width(weight)
        for points in trace(data):
            px = self.pixels(points)
            self.pen.line(px, ink, round(w), joint="curve")
            for x, y in (px[0], px[-1]):
                self.pen.ellipse((x-w/2, y-w/2, x+w/2, y+w/2), ink)

    def cut(self, data, weight=FINE, start=.25, end=.25, ink=255):
        """Press in the middle and lift towards the given fractions of the weight."""
        for points in trace(data):
            size = length(self.pixels_complex(points))
            if size < 1:
                continue
            count = max(4, ceil(size/7))
            path = resample(self.pixels_complex(points), count)
            for i, z in enumerate(path):
                t = i/(count-1)
                edge = start+(1-start)*sin(pi*min(t, .5)) if t < .5 else end+(1-end)*sin(pi*min(1-t, .5))
                r = max(.5, self.width(weight)*edge/2)
                if i:
                    self.pen.line((last.real, last.imag, z.real, z.imag), ink, max(1, round(2*r)))
                self.pen.ellipse((z.real-r, z.imag-r, z.real+r, z.imag+r), ink)
                last = z

    def pixels_complex(self, points):
        return [self.project(z)*SCALE for z in points]

    def solid(self, data, ink=255):
        for points in trace(data):
            if len(points) > 2:
                self.pen.polygon(self.pixels(points), ink)

    def shape(self, data, weight=CONTOUR):
        """Clear what lies behind a closed form, then trace its edge."""
        self.solid(data, 0)
        for points in trace(data):
            self.line(points+[points[0]], weight)

    def dot(self, x, y, weight=FINE, ink=255):
        """A pricked point with its diameter in millimetres."""
        z, r = self.project(complex(x, y))*SCALE, self.width(weight)/2
        self.pen.ellipse((z.real-r, z.imag-r, z.real+r, z.imag+r), ink)

    def ring(self, x, y, radius, weight=FINE, fill=0):
        """A circle in drawing units. By default its inside covers what is behind it."""
        z = self.project(complex(x, y))*SCALE
        r, w = radius*abs(self.axis)*SCALE, self.width(weight)
        if fill is not None:
            self.pen.ellipse((z.real-r, z.imag-r, z.real+r, z.imag+r), fill)
        r += w/2
        self.pen.ellipse((z.real-r, z.imag-r, z.real+r, z.imag+r), outline=255, width=round(w))

    def disc(self, x, y, radius, ink=255):
        z, r = self.project(complex(x, y))*SCALE, radius*abs(self.axis)*SCALE
        self.pen.ellipse((z.real-r, z.imag-r, z.real+r, z.imag+r), ink)

    def along(self, data, spacing, offset=0):
        """Local frames at even distances, with x along the curve."""
        for points in trace(data):
            step = offset
            for a, b in zip(points, points[1:]):
                size = abs(b-a)
                while step < size:
                    z = a+(b-a)*(step/size)
                    yield self.at(z.real, z.imag, degrees(phase(b-a)))
                    step += spacing
                step -= size

    def spread(self, data, count, ends=True):
        """A fixed number of frames along one curve."""
        points = trace(data)[0]
        nodes = resample(points, count if ends else count+2)
        for i, z in enumerate(nodes):
            if not ends and i in (0, count+1):
                continue
            a, b = nodes[max(0, i-1)], nodes[min(len(nodes)-1, i+1)]
            yield self.at(z.real, z.imag, degrees(phase(b-a)))

    def beads(self, data, radius, gap=.6, weight=FINE):
        """A string of open pearls. The spacing closes up evenly at both ends."""
        for points in trace(data):
            total = length(points)
            count = max(2, round(total/(2*radius+self.mm(weight)+gap))+1)
            for z in resample(points, count):
                self.ring(z.real, z.imag, radius, weight)

    def points(self, data, spacing=None, weight=FINE):
        """A dotted line, three needle widths apart unless told otherwise."""
        for points in trace(data):
            count = max(2, round(length(points)/(spacing or self.mm(3.6)))+1)
            for z in resample(points, count):
                self.dot(z.real, z.imag, weight)

    def ribs(self, first, second, count=None, start=0, end=1, weight=HAIR, taper=(1, .3), bow=0):
        """Contour hatching: strokes from one edge towards the other, following the form between them."""
        a, b = trace(first)[0], trace(second)[0]
        count = count or max(2, round(max(length(a), length(b))/self.mm(4.3)))
        for i, (p, q) in enumerate(zip(resample(a, count), resample(b, count))):
            reach = end(i/(count-1)) if callable(end) else end
            u, v = p+(q-p)*start, p+(q-p)*reach
            m = (u+v)/2 + (v-u)*1j*bow
            self.cut([u] + list(bezier(u, m, v)), weight, *taper)

    def clip(self, data, paint):
        """Draw on a separate plate and keep only what falls inside the closed form."""
        plate = Image.new("L", self.image.size)
        paint(Burin(plate, self.unit, self.origin, self.axis, self.flip))
        stencil = Image.new("L", self.image.size)
        draw = ImageDraw.Draw(stencil)
        for points in trace(data):
            draw.polygon(self.pixels(points), 255)
        box = stencil.getbbox()
        if box:
            part = ImageChops.multiply(plate.crop(box), stencil.crop(box))
            self.image.paste(ImageChops.lighter(self.image.crop(box), part), box)

    def hatch(self, data, angle=45, gap=4.4, weight=HAIR, taper=(.6, .6), wave=0):
        """Parallel cuts across a closed form, with a gap in millimetres that stays open on the skin."""
        points = [z for path in trace(data) for z in path]
        cx = (min(z.real for z in points)+max(z.real for z in points))/2
        cy = (min(z.imag for z in points)+max(z.imag for z in points))/2
        reach = max(hypot(z.real-cx, z.imag-cy) for z in points)
        step = self.mm(gap)

        def paint(plate):
            q = plate.at(cx, cy, angle)
            for i in range(-ceil(reach/step), ceil(reach/step)+1):
                y = i*step
                q.cut(f"M{-reach:.3f} {y:.3f} Q0 {y+wave:.3f} {reach:.3f} {y:.3f}", weight, *taper)
        self.clip(data, paint)

    def stipple(self, data, density, gap=3.4, weight=FINE, seed=1):
        """Prick a staggered grid where the density, a function of local x and y, asks for it."""
        points = [z for path in trace(data) for z in path]
        left, right = min(z.real for z in points), max(z.real for z in points)
        top, bottom = min(z.imag for z in points), max(z.imag for z in points)
        step, chance = self.mm(gap), Random(seed)

        def paint(plate):
            for j in range(ceil((bottom-top)/step/.87)+1):
                for i in range(ceil((right-left)/step)+1):
                    x = left+(i+j%2*.5+chance.uniform(-.22, .22))*step
                    y = top+(j*.87+chance.uniform(-.2, .2))*step
                    if chance.random() < density(x, y):
                        plate.dot(x, y, weight*chance.uniform(.8, 1.05))
        self.clip(data, paint)


def render(paint, size, boost=1.0):
    """One byte of coverage per pixel. Previews may press harder without moving a line."""
    image = Image.new("L", (SPACE*SCALE, SPACE*SCALE))
    # A tile for a whole limb has fewer pixels per millimetre and is viewed from further away.
    paint(Burin(image, boost*max(1, size/500)**.6*SPACE/size))
    return image.resize((SIDE, SIDE), Image.Resampling.BOX)
