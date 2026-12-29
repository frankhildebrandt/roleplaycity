"""One straight exterior flight. Pivot on the upper landing edge, facing downhill."""

from math import atan, degrees, hypot

import greenware as gw
from PIL import Image, ImageDraw

from arcade import PITCH, SPAN
from palette import BRASS, CORAL, HONEY, MINT, NAVY, OAK, PETROL, SEA, SHELL, WHITE

COUNT = 22
RUN = 6.38
APRON = .5
END = APRON + RUN
TREAD = RUN / COUNT
RISE = PITCH / COUNT


def treads():
    """Keep the staircase readable from the road with a single textured slope in LOD2."""
    image = Image.new("RGB", (48, 16*COUNT), OAK)
    draw = ImageDraw.Draw(image)
    for i in range(COUNT):
        y = 16*i
        draw.rectangle((0, y, 47, y+5), fill=SHELL)
        draw.rectangle((0, y+6, 47, y+8), fill=HONEY)
    return image


def balustrade(m, side):
    x = (SPAN/2-.073)*side
    pitch = degrees(atan(PITCH/RUN))
    for h, w, color in ((-.143, .336, NAVY), (.178, .099, SHELL), (.983, .109, PETROL),
                         (1.063, .061, HONEY)):
        m.box(color, (x, -APRON-RUN/2, PITCH/2+h), (.149, hypot(RUN, PITCH), w),
              turn=(pitch, 0, 0))
        m.box(color, (x, -APRON/2, PITCH+h), (.151, APRON+.025, w))
    for i in range(COUNT+1):
        y = APRON+i*TREAD
        h = PITCH-i*RISE
        if i % 2:
            m.box(MINT, (x, -y, h+.539), (.046, .047, .852), last=0)
        else:
            m.box(WHITE, (x, -y, h+.486), (.096, .095, 1.054), last=1)
            m.disk(BRASS, (x+.049*side, -y, h+.845), .022, .019, "x", 8, 0)
        if i % 6 == 0:
            m.box(PETROL, (x, -y, h/2), (.149, .151, h+.037), last=1)
    m.box(SHELL, (x, -.062, 2.466), (.144, .143, 4.931))
    m.box(PETROL, (x, -END, .428), (.191, .188, .856))
    m.box(CORAL, (x, -END, .979), (.204, .206, .259), .01, 1)
    m.box(BRASS, (x, -END, 1.131), (.212, .212, .047), last=1)
    skirts(m, side)


def skirts(m, side):
    """Clad the inaccessible undercroft and step down the camera barrier with the rail."""
    x = (SPAN/2-.073)*side
    panel = [(-END+.247, 0), (0, 0), (0, PITCH-.132), (-APRON, PITCH-.132)]
    m.put(PETROL, gw.loft([panel], .082, axis="-y", at=(x-.041, 0, 0), turn=(0, 0, 90)))
    for i in range(COUNT):
        y = APRON + (i+.5)*TREAD
        h = PITCH - (i+.5)*RISE - .239
        if h > 0:
            m.box(SEA, (x, -y, h/2), (.109, .032, h), last=0)
    m.box(NAVY, (x, -3.32, .105), (.176, 6.562, .21), last=1)
    name = "links" if side < 0 else "rechts"
    for i in range(4):
        start = APRON + RUN*i/4 if i else -.08
        end = APRON + RUN*(i+1)/4 if i < 3 else END+.103
        height = PITCH*(1-i/4)+1.146
        m.solid(name+str(i), (x, -(start+end)/2, height/2), (.166, end-start, height))


def flight(m):
    """Model the nosings about the continuous walking plane, never as blocking steps."""
    width = SPAN - .155
    m.box(OAK, (0, -APRON/2, PITCH-.06), (width, APRON, .139))
    m.box(SEA, (0, -.077, (PITCH-.121)/2), (width, .146, PITCH-.121))
    m.solid("abschluss", (0, -.073, (PITCH-.12)/2), (width, .133, PITCH-.12))
    for i in range(COUNT):
        z = (i+.5)*RISE
        y = -END + (i+.5)*TREAD
        m.box(SHELL, (0, y, z-RISE/2), (width, TREAD, RISE), last=1)
        m.box(OAK, (0, y-.011, z-.009), (width+.018, TREAD+.024, .053), last=1)
        m.box(HONEY, (0, y-TREAD/2, z), (width+.017, .056, .038), last=0)
    m.box(PETROL, (0, -APRON-RUN/2, PITCH/2-.197), (width, hypot(RUN, PITCH), .108),
          last=1, turn=(degrees(atan(PITCH/RUN)), 0, 0))
    m.box(treads, (0, -APRON-RUN/2, PITCH/2-.096), (width, hypot(RUN, PITCH), .19),
          first=2, turn=(degrees(atan(PITCH/RUN)), 0, 0))
    for side in (-1, 1):
        balustrade(m, side)
