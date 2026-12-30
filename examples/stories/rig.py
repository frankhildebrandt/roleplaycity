"""Stationary magnet crane and inclined sorting conveyor on open steel trestles."""

from math import cos, radians, sin, tau

from examples.glow import lamp
from examples.stories.paint import BONE, GOLD, INK, ORANGE, RUST, SEA, STEEL, ZINC, plaque
from examples.stories.salvage import OXIDE, PAINT, STEEL_PLATE, checks

CAB, GLASS, BELT = "#C84727", "#304F59", "#323333"


def magnet(m):
    for y in (-.62, .62):
        m.disk(INK, (13.81, y, 13.402), .573, .231, "y", 20)
        m.disk(GOLD, (13.81, y, 13.402), .373, .264, "y", 16, 1)
        m.tube(INK, [(13.81, y, 13.11), (13.81, y, 7.663)], .061)
    m.box(STEEL, (13.81, 0, 7.546), (.57, 1.53, .434))
    for i in range(3):
        a = i*tau/3
        m.tube(INK, [(13.81, 0, 7.58), (13.81+1.272*cos(a), 1.272*sin(a), 5.8)], .052)
    m.disk(INK, (13.81, 0, 5.181), 1.78, .383, sides=32)
    m.disk(GOLD, (13.81, 0, 5.561), 1.659, .41, sides=32)
    m.disk(STEEL, (13.81, 0, 5.82), 1.366, .18, sides=28, last=1)
    for i in range(16):
        a = i*tau/16
        m.box(INK, (13.81+1.636*cos(a), 1.636*sin(a), 5.574), (.115, .341, .38),
              turn=(0, 0, 22.5*i), last=1)
    for i in range(11):
        m.box((RUST, STEEL, ZINC, SEA)[i % 4], (13.81+.793*cos(i*2.7), .86*sin(i*2.7), 4.812),
              (2.68 if i % 2 else 1.284, .429, .637), turn=(11*cos(i), -17*sin(i*7), 29*i))
    m.solid("magnet", (13.81, 0, 5.117), (3.409, 3.409, 1.807))


def crane(m):
    m.box(STEEL_PLATE, (0, 0, .591), (5.124, 4.807, 1.182), .094, top=checks)
    for i in range(12):
        a = i*tau/12
        m.disk(ZINC, (2.139*cos(a), 2.139*sin(a), 1.21), .11, .073, sides=6, last=0)
    for h in (1.338, 3.957):
        m.disk(INK, (0, 0, h), 1.921, .11, sides=32, last=1)
    m.disk(CAB, (0, 0, 2.87), 1.883, 3.61, sides=24)
    m.disk(INK, (0, 0, 4.478), 2.209, .569, sides=24)
    m.box(GOLD, (-.809, 0, 5.023), (7.717, 5.073, .594))
    for s in (-1, 1):
        m.box(PAINT, (s*2.411, 0, .733), (.456, 4.38, .816), .038, last=1)
        m.box(INK, (-2.943, s*1.215, 6.144), (3.474, 2.359, 1.717), .083)
        for i in range(7):
            m.box(ZINC, (-4.246+i*.389, s*2.412, 6.093), (.142, .077, 1.242), last=1)
    m.box(CAB, (1.147, -1.568, 6.407), (2.992, 2.019, 2.247), .085)
    m.box(GLASS, (1.147, -1.568, 6.67), (3.056, 2.092, 1.232))
    m.box(BONE, (1.147, -1.568, 7.639), (3.369, 2.274, .276), .068)
    for x in (.184, 2.11):
        m.disk(INK, (x, -2.682, 7.616), .115, .142, "y", 16, 1)
        m.disk(lamp("#FFEDC4"), (x, -2.758, 7.616), .089, .037, "y", 16, 0)
    for i in range(4):
        m.box(CAB, (-.332+i*.996, -1.571, 6.672), (.115, 2.165, 1.417), last=1)
    plaque(m, (1.144, -2.626, 5.71), 2.324, "K  0 7", base=INK)
    for y in (-.76, .76):
        m.tube(CAB, [(-3.74, y, 5.3), (-1.107, y, 14.781), (2.27, y, 8.2)], .241)
        m.tube(INK, [(-4.42, y, 5.678), (-1.107, y, 14.781), (13.82, y, 13.458)], .077)
        for z in (7.932, 9.347):
            m.tube(CAB, [(-1.63, y, z), (13.81, y, z+3.68)], .189)
        for i in range(12):
            x = -1.63+i*1.287
            h = 7.932+i*.3067
            m.tube(GOLD, [(x, y, h), (x+.643, y, h+1.572), (x+1.287, y, h+.307)], .088, 1, sides=6)
        for z in (10.03, 12.1, 14.26):
            fraction = (14.781-z)/(14.781-5.3)
            left = -1.107-2.633*fraction
            right = -1.107+3.377*(14.781-z)/(14.781-8.2)
            m.box(ZINC, ((left+right)/2, y, z), (right-left, .14, .094), last=0)
        m.box(CAB, (-1.63, y, 7.414), (.397, .412, 1.147))
        m.disk(INK, (-1.63, y, 7.932), .265, .58, "y", 16, 1)
    for i in range(12):
        m.box(RUST, (-1.63+i*1.287, 0, 7.932+i*.3067), (.162, 1.831, .159), last=1)
    m.disk(lamp("#FF4709"), (-1.11, 0, 15.18), .188, .332, sides=10)
    m.box(INK, (-1.11, 0, 14.887), (.621, 1.759, .286))
    m.solid("sockel", (0, 0, .608), (5.232, 4.79, 1.216))
    m.solid("achse", (0, 0, 2.904), (3.591, 3.591, 3.562))
    m.solid("kabine", (-.814, 0, 6.187), (7.717, 5.116, 2.912))
    magnet(m)


def belt(m):
    angle = 19
    c, s = cos(radians(angle)), sin(radians(angle))

    def point(t, y=0, h=0):
        return t*c+h*s, y, 3.524-t*s+h*c

    def span(paint, t, y, h, size, last=2):
        m.box(paint, point(t, y, h), size, turn=(0, angle, 0), last=last)

    span(BELT, 0, 0, 0, (16.248, 2.511, .441))
    for t in (-8.112, 8.112):
        m.disk(BELT, point(t), .227, 2.524, "y", 24)
    for j in range(6):
        m.disk(STEEL, point((j-2.5)*2.56, h=-.324), .116, 2.752, "y", 12, 0)
    for y in (-1.322, 1.322):
        span(PAINT, 0, y, -.21, (16.28, .179, .611))
        span(GOLD, 0, y, .393, (16.37, .168, .373))
        for i, t in enumerate((-6.869, -3.69, -.51, 2.671, 5.85)):
            x, _, h = point(t, y, -.253)
            m.box(STEEL, (x, y, h*.5), (.232, .24, h))
            m.box(INK, (x, y, .105), (.531, .546, .209), last=1)
            m.solid(f"fuss{y}_{i}", (x, y, h*.5), (.285, .29, h))
            if i < 4:
                u, _, z = point(t+3.18, y, -.225)
                m.tube(STEEL, [(x, y, .24), (u, y, z)], .097, 1, sides=6)
        for t in (-8.112, 8.112):
            m.disk(INK, point(t, y), .354, .389, "y", 20)
            m.disk(ZINC, point(t, y*1.138), .186, .087, "y", 16, 1)
    for j in range(24):
        t = -7.79+j*.662
        span(ZINC, t, 0, .249, (.08, 2.454, .086), 1)
        if j % 3 != 1:
            y = sin(j*4.2)*.807
            if j%4 == 0:
                m.disk(OXIDE, point(t+.31, y, .404), .194, .716, "y", 16)
                m.disk(ZINC, point(t+.31, y, .404), .166, .738, "y", 16, 0)
            else:
                span((OXIDE, BONE, SEA, INK, GOLD)[j % 5], t+.31, y, .411, (.493, .716, .389))
            span(STEEL_PLATE, t+.353, -.672*cos(j*2.7), .324, (.414, .799, .266), 0)
    for j in range(8):
        x, _, z = point(-7.122+j*2.032)
        m.solid("band"+str(j), (x, 0, z), (2.029, 2.772, 1.49))


assets = {"story_magnetkran": crane, "story_sortierband": belt}
