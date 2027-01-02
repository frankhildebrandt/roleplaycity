"""Office noticeboard with an original jacket block and pinned fabric swatches."""

from PIL import Image, ImageDraw

from finishes import BRASS, BRONZE, INK, MILK, WALNUT
from lettering import text


def draft(title="S C H N I T T   /   0 7"):
    img = Image.new("RGB", (432, 512), MILK)
    draw = ImageDraw.Draw(img)
    for i in range(0, 512, 16):
        draw.line((i, 0, i, 512), "#efe1c7")
        draw.line((0, i, 432, i), "#efe1c7")
    text(draw, (216, 39), title, "sans", 22, INK, 344)
    draw.line((30, 72, 402, 72), BRONZE, 2)
    for side in (-1, 1):
        def line(points, width=3, colour=INK):
            draw.line([(216 + side * x, y) for x, y in points], colour, width, "curve")
        line([(0, 112), (44, 113), (111, 146), (176, 406), (122, 423), (92, 267),
              (84, 279), (101, 448), (37, 448), (0, 429)])
        line([(35, 108), (64, 159), (43, 171), (61, 190), (0, 285), (28, 135), (35, 108)])
        line([(111, 146), (92, 267)])
        line([(22, 355), (74, 344), (76, 359), (24, 370), (22, 355)], 2)
        line([(65, 225), (46, 291), (51, 346)], 2, BRONZE)
        line([(136, 452), (136, 121)], 1, "#b45f45")
    for y in range(281, 430, 38):
        draw.ellipse((211, y, 221, y + 10), outline=INK, width=3)
    return img


def swatches():
    """Cut six distinct weave samples from a single sheet."""
    sheet = Image.new("RGB", (288, 192))
    draw = ImageDraw.Draw(sheet)
    for i, colour in enumerate(SAMPLES):
        x, y = i%3*96, i//3*96
        draw.rectangle((x, y, x+95, y+95), colour)
        for j in range(5, 92, 8):
            draw.line((x+4, y+j, x+91, y+j), MILK if i%2 else BRONZE)
            if i%3:
                draw.line((x+j, y+4, x+j, y+91), INK if i%2 else MILK)
    return sheet


SAMPLES = ("#a7bcad", "#25575b", "#da9744", "#e7bbab", "#964c48", "#434152")


def board(m, artwork=draft):
    m.box(WALNUT, (0, -0.024, 0.544), (1.922, 0.048, 1.088))
    m.box("#bd946e", (0, -0.046, 0.544), (1.844, 0.028, 1.014))
    m.panel(artwork, (-0.46, -0.067, 0.545), 0.76, 0.91)
    for i, colour in enumerate(SAMPLES):
        x, z = 0.114 + i % 3 * 0.29, 0.724 - i // 3 * 0.416
        m.box(colour, (x, -0.068, z), (0.25, 0.02, 0.304))
        if m.near:
            m.box(MILK, (x, -0.082, z + 0.141), (0.257, 0.014, 0.061))
        if m.fine:
            m.panel(swatches, (x, -.079, z-.015), .241, .264)
            face = m.parts[-1][1]
            face.uv0[:] = (face.uv0 * 88 + (4+i%3*96, 4+i//3*96)) / (288, 192)
            m.disc(BRASS, (x, -0.091, z + 0.148), 0.013, 0.018, "+y", 8)
            for dx in (-0.108, 0, 0.108):
                m.box(colour, (x + dx, -0.068, z - 0.157), (0.025, 0.018, 0.028), turn=(0, 45, 0))
