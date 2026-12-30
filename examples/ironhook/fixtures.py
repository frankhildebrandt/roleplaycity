"""Station furniture in metres. The backs of wall fittings sit at Y = 0."""

from dataclasses import replace

from PIL import Image, ImageDraw

from examples.glow import screen
from examples.ironhook.prints import BOLD, DISPLAY, INK, PAPER, RED, SERIF, harbor, type_at

STEEL, BLACK, BLUE, BRASS = "#A0A9AB", "#202628", "#21526A", "#C3985A"


def case(m, print_image, w=1.4, h=2.1):
    """Keep the print interchangeable inside the brass and enamel frame."""
    y = (h + 0.14) / 2
    m.framed(BLACK, (0, -0.07, y), (w+0.14, 0.14, h+0.14), screen(print_image), (w, h), 0.016)
    if m.near:
        for sign in (-1, 1):
            m.box(BRASS, (0, -0.144, y+sign*(h/2+0.02)), (w+0.052, 0.01, 0.014))
            m.box(STEEL, (sign*(w/2+0.05), -0.144, y), (0.008, 0.01, h+0.068))
    if m.fine:
        for x in (-w/2, w/2):
            for z in (0.033, h+0.107):
                m.disc(STEEL, (x, -0.148, z), 0.011, 0.012, "+y", 14)
                m.box(BLACK, (x, -.155, z), (.014, .003, .003), turn=(0, 30, 0))
    m.solid("frame", (0, -0.07, y), (w+0.14, 0.14, h+0.14))


def edition():
    image = Image.new("RGB", (384, 480), "#DECDA8")
    d = ImageDraw.Draw(image)
    type_at(d, (192, 34), "Ledger News", 51, "#462E32", SERIF)
    d.rectangle((12, 65, 372, 89), "#462E32")
    type_at(d, (192, 77), "K L I N T    /    M O R N I N G   E D I T I O N", 14, PAPER, BOLD)
    type_at(d, (192, 135), "PORT LIGHTS UP", 62, INK, DISPLAY)
    image.paste(harbor().crop((500, 60, 1510, 489)).resize((360, 150)).convert("L"), (12, 171))
    for x in (12, 134, 256):
        for i in range(22):
            d.line((x, 333+i*6, x+110-(i%7)*3, 333+i*6), INK, 2)
    return image


def news(m):
    m.box(BLACK, (0, 0, 0.065), (0.63, 0.51, 0.13), 0.02)
    m.box(RED, (0, 0, 0.32), (0.26, 0.28, 0.44), 0.02)
    m.box("#96332B", (0, 0, 0.84), (0.6, 0.49, 0.75), 0.025)
    m.box(RED, (0, 0, 1.19), (0.64, 0.54, 0.09), 0.024)
    m.framed(BLACK, (0, -0.259, 0.809), (0.53, 0.039, 0.576), edition, (0.421, 0.526), 0.01)
    if m.near:
        m.box(STEEL, (0.163, -0.263, 1.122), (0.147, 0.048, 0.116), 0.007)
        m.box(BLACK, (0.163, -0.289, 1.134), (0.08, 0.006, 0.012))
        m.rail(STEEL, [(-0.2, -0.26, 1.12), (-0.2, -0.346, 1.12),
                       (0, -0.346, 1.12), (0, -0.26, 1.12)], 0.015, 0.03, 12)
    if m.fine:
        for z in (.61, .995):
            m.disc(STEEL, (-.262, -.26, z), .025, .107, sides=16)
        m.disc(STEEL, (.23, -.279, .806), .021, .018, "+y", 16)
        m.box(BLACK, (.23, -.289, .806), (.006, .004, .022))
    m.solid("box", (0, -0.021, 0.615), (0.62, 0.55, 1.23))


def phone(m):
    m.box(BLUE, (0, -0.036, 0.613), (0.654, 0.072, 1.13), 0.014)
    m.box(BLUE, (0, -0.236, 1.22), (0.68, 0.472, 0.1), 0.02)
    m.box(STEEL, (0, -0.237, 0.028), (0.68, 0.47, 0.056), 0.01)
    for x in (-0.314, 0.314):
        m.box(BLUE, (x, -0.206, 0.614), (0.04, 0.406, 1.134), 0.015)
    m.box(BLACK, (0, -0.15, 0.66), (0.443, 0.21, 0.802), 0.031)
    m.box(STEEL, (0.052, -0.259, 0.66), (0.293, 0.027, 0.736), 0.009)
    m.box(BLACK, (-0.158, -0.332, 0.736), (0.061, 0.068, 0.37), 0.019)
    for h in (0.553, 0.921):
        m.disc(BLACK, (-0.158, -0.315, h), 0.066, 0.129, "+y", 20)
        if m.fine:
            m.disc(STEEL, (-.158, -.378, h), .057, .013, "+y", 20)
            for dx, dz in ((0, 0), (.025, 0), (-.025, 0), (0, .025), (0, -.025)):
                m.disc(BLACK, (-.158+dx, -.385, h+dz), .007, .005, "+y", 8)
    if m.near:
        m.box(screen("#FFE5B3"), (0, -0.266, 1.166), (0.54, 0.2, 0.015))
        m.box("#354D48", (0.052, -0.278, 0.877), (0.241, 0.019, 0.098))
        m.box(BLACK, (0.052, -0.281, 0.454), (0.151, 0.019, 0.098))
        m.box(BLACK, (0.104, -0.278, 0.977), (0.092, 0.015, 0.015))
        m.rail(BLACK, [(-0.16, -0.342, 0.547), (-0.21, -0.384, 0.127),
                       (-0.012, -0.38, 0.084), (0.012, -0.195, 0.3)], 0.011, 0.085)
    if m.fine:
        for i in range(3):
            for j in range(4):
                m.box(BLACK, (0.009+i*0.044, -0.286, 0.61+j*0.047), (0.033, 0.027, 0.036), .004)
        for i in range(6):
            m.box("#85B599", (-0.033+i*0.025, -0.29, 0.88), (0.016, 0.005, 0.042))
    m.solid("booth", (0, -0.231, 0.635), (0.68, 0.462, 1.27))


def perforations():
    image = Image.new("RGB", (192, 64), BLACK)
    draw = ImageDraw.Draw(image)
    for row in range(8):
        for x in range(4 + row % 2 * 4, 192, 8):
            y = row*8 + 4
            draw.ellipse((x-2, y-2, x+2, y+3), "#404949")
            draw.ellipse((x-2, y-2, x+2, y+1), "#101718")
    return image


def open_ring(m, finish, profile, sides):
    """Keep the rolled edges but omit both end caps so the bin stays hollow."""
    ring = m.lathe(finish, (0, 0, 0), profile, sides)
    z = ring.positions[ring.indices, 2]
    ring.indices = ring.indices[~((z == profile[0][1]).all(1) | (z == profile[-1][1]).all(1))]


def bin(m):
    sides = 40 if m.fine else 24
    body = [(0.235, 0), (0.235, 0.072), (0.28, 0.072), (0.28, 0.821),
            (0.16, 0.821), (0.16, 0.62), (0, 0.62)]
    shell = m.lathe(BLACK, (0, 0, 0), body, sides)
    if m.fine:
        outside = (shell.positions[:, :2]**2).sum(1) > .27**2
        wall = outside[shell.indices].all(1)
        uv = shell.uv0.copy()
        uv[:, 1] = (shell.positions[:, 2] - .072) / .749
        uv *= 2
        m.parts.append((perforations, replace(shell, uv0=uv, indices=shell.indices[wall])))
        shell.indices = shell.indices[~wall]
    lip = [(.278, .757), (.284, .76), (.284, .842), (.281, .854), (.274, .861), (.263, .864),
           (.179, .864), (.164, .859), (.155, .849), (.152, .831), (.152, .79), (.162, .786)]
    open_ring(m, STEEL, lip if m.fine else [lip[i] for i in (0, 1, 5, 6, 9, 11)], sides)
    if m.near:
        open_ring(m, BRASS, [(.279, .715), (.283, .717), (.283, .733), (.279, .735)], sides)
        m.disc(STEEL, (0, 0, 0.11), 0.282, 0.039, sides=sides)
    m.solid("bin", (0, 0, 0.43), (0.52, 0.52, 0.86))
