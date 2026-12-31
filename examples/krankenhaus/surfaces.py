"""Small opaque, repeating construction finishes for the static model shader."""

from math import cos, sin, tau
from random import Random

from PIL import Image, ImageColor, ImageDraw, ImageFilter

from glazes import bell, bouquet
from palette import PAINT


def swatches():
    image = Image.new("RGB", (128, 128))
    draw = ImageDraw.Draw(image)
    assert len(PAINT) <= 64
    for i, colour in enumerate(PAINT.values()):
        x, y = 16 * (i % 8), 16 * (i // 8)
        draw.rectangle((x, y, x + 15, y + 15), "#" + colour)
    return image


def hardware():
    """Match the reception swatches without adding batches for brass or enamel."""
    rough = {"brass": .32, "petrol": .37, "marine": .48, "foam": .51, "frost": .47,
             "aqua": .45, "jade": .54, "snow": .39, "chalk": .43, "rubber": .86,
             "lightoak": .56, "birch": .56, "darkwood": .61}
    image = Image.new("RGB", (8, 8), (255, 255, 0))
    for i, key in enumerate(PAINT):
        metal = 255 if key == "brass" else 0
        image.putpixel((i % 8, i // 8), (255, round(255 * rough.get(key, 1)), metal))
    return image


def masonry(paving=False):
    rng = Random(731)
    rows = 8 if paving else 12
    height = 512 if paving else 256
    image = Image.new("RGB", (512, height), "#b0a99b" if paving else "#e2b393")
    draw = ImageDraw.Draw(image)
    colours = (["#d7cdbb", "#d3c8b7", "#d1c7b7", "#d7d0bc", "#ded3bb"] if paving else
               ["#c27051", "#bc6148", "#b25b44", "#ca7653", "#ac5642", "#d07f60", "#c2694e"])
    w = 128 if paving else 64
    for j in range(rows):
        top = round(j * height / rows) + 1
        bottom = round((j + 1) * height / rows) - 2
        for i in range(-1, 512 // w):
            x = i * w + (j % 2) * w // 2
            draw.rounded_rectangle((x + 1, top, x + w - 2, bottom), 2, fill=rng.choice(colours))
            draw.line((x + 2, top, x + w - 3, top), "#e8dfcb" if paving else "#de9371")
            draw.line((x + 2, bottom, x + w - 3, bottom), "#c0b9ab" if paving else "#984832")
    return image


def wood(planks=False):
    rng = Random(391)
    image = Image.new("RGB", (256, 256), "#e5b178" if not planks else "#f0d7b3")
    draw = ImageDraw.Draw(image)
    for i in range(240):
        y = rng.randrange(256)
        phase, freq = rng.random() * tau, rng.choice([1, 2, 3])
        line = [(x, y + 1.5 * sin(x * tau / 256 * freq + phase)) for x in range(0, 257, 4)]
        colours = ("#e5c7a1", "#f7debd", "#eed0a6") if planks else ("#e4ac73", "#dca26a", "#ebba83")
        draw.line(line, rng.choice(colours))
    if planks:
        for i in range(6):
            y, x = round(256 * i / 6), (97 * i) % 256
            draw.line((0, y, 255, y), "#c7a887")
            draw.line((0, y + 1, 255, y + 1), "#fff0d6")
            draw.line((x, y, x, y + 42), "#cbab86")
    return image


def counter():
    """Reserve the bottom 16% for hand wear. The projecting slats use clean grain above it."""
    image = Image.new("RGB", (1100, 160))
    grain = wood().resize((467, 467))
    for x in range(-231, image.width, grain.width):
        image.paste(grain, (x, -2))
    polish = Image.new("L", image.size)
    d = ImageDraw.Draw(polish)
    rng = Random(197)
    for x in (357, 412, 620, 702, 825, 951):
        for i in range(14):
            u, v = x + rng.randint(-27, 24), rng.randint(143, 160)
            d.ellipse((u - 18, v - 5, u + 20, v + 5), rng.randint(93, 196))
    polish = polish.filter(ImageFilter.GaussianBlur(3))
    polish.paste(0, (0, 0, image.width, 134))
    image.paste("#ffe3b5", (0, 0, *image.size), polish)
    finish = Image.new("RGB", image.size, (255, 143, 0))
    finish.paste((255, 54, 0), (0, 0, *image.size), polish)
    d = ImageDraw.Draw(image)
    for i in range(34):
        x, y = rng.randrange(529, 974), rng.randrange(136, 157)
        d.line((x, y, x + rng.randint(3, 11), y + rng.randint(-2, 1)), rng.choice(("#ffe2aa", "#c1824d")))
    return image, finish.resize((275, 40), Image.Resampling.LANCZOS)


def terrazzo():
    rng = Random(51)
    image = Image.new("RGB", (512, 512), "#eae6d9")
    draw = ImageDraw.Draw(image)
    for i in range(1600):
        x, y = rng.randrange(512), rng.randrange(512)
        r = rng.choice([1, 1, 2, 3, 4])
        points = [(x + r * cos(i * 1.7), y + r * sin(i * 1.7)) for i in range(4)]
        draw.polygon(points, rng.choice(["#d5c9b9", "#c1cfca", "#e7d2b8", "#fff6e6", "#dcdacc"]))
    for p in (0, 128, 256, 384):
        draw.line((0, p, 511, p), "#c8caba")
        draw.line((p, 0, p, 511), "#c8caba")
    return image


def tiles():
    image = Image.new("RGB", (256, 256), "#afc8c3")
    d = ImageDraw.Draw(image)
    colors = ("#cee6df", "#e7f2eb", "#e3efea", "#dcefe9", "#d5e8e4")
    for i in range(6):
        for j in range(6):
            x, y = round(i * 256 / 6), round(j * 256 / 6)
            shade = colors[(3 * i + j + i * j) % len(colors)]
            d.rounded_rectangle((x + 1, y + 1, x + 41, y + 41), 2, fill=shade)
            d.line((x + 3, y + 2, x + 39, y + 2), "#f6fff9")
    return image


def weave(colour, stripe=False):
    """Interlaced threads with a repeating herringbone and optional woven bands."""
    base = ImageColor.getrgb("#" + PAINT[colour])
    image = Image.new("RGB", (96, 96))
    for y in range(96):
        for x in range(96):
            bias = x if x % 24 < 12 else -x
            value = (6, 2, -6, -2)[(y + bias) % 4]
            if stripe and x % 48 in (0, 1, 5):
                value += 18
            image.putpixel((x, y), tuple(c + value for c in base))
    return image


def finish(metal=False):
    """Drawn steel grain or a finely stippled off-white powder coat."""
    rng = Random(87)
    base = ImageColor.getrgb("#" + PAINT["steel" if metal else "porcelain"])
    image = Image.new("RGB", (64, 64), base)
    d = ImageDraw.Draw(image)
    for i in range(650):
        x, y = rng.randrange(64), rng.randrange(64)
        tone = rng.choice((-8, -4, 4, 8)) if metal else rng.choice((-6, -3, 5))
        d.line((x, y, x + (rng.randrange(4, 30) if metal else 0), y), tuple(c + tone for c in base))
    return image


def foliage():
    """Three leaf colours share the same midrib and feathered lateral veins."""
    image = Image.new("RGB", (192, 96))
    d = ImageDraw.Draw(image)
    for i, key in enumerate(("bud", "leaf", "pine")):
        x = i * 64 + 32
        base = ImageColor.getrgb("#" + PAINT[key])
        d.rectangle((x - 32, 0, x + 31, 95), base)
        d.rectangle((x - 32, 0, x, 95), tuple(c - 9 for c in base))
        for y in range(18, 106, 10):
            d.line([(x - 30, y - 18), (x, y), (x + 30, y - 18)], tuple(c + 17 for c in base))
        d.line((x, 0, x, 95), tuple(c + 40 for c in base), 2)
    return image


def generate(folder):
    top, polished = counter()
    dome, brass = bell()
    flowers, glaze = bouquet()
    carton = Image.new("RGB", (4, 64), (255, 255, 0))
    carton.paste((255, 148, 0), (0, 48, 4, 64))
    for name, sheet in {
        "lack": swatches(), "klinker": masonry(), "pflaster": masonry(True), "esche": wood(),
        "ablage": top, "politur": polished, "beschlag": hardware(), "karton": carton,
        "glocke": dome, "messing": brass, "strauss": flowers, "glasur": glaze,
        "dielen": wood(True), "terrazzo": terrazzo(), "fliesen": tiles(),
        "polster": weave("tealcloth"), "bezug": weave("linen"), "decke": weave("sky", True),
        "vorhang": weave("jade", True), "edelstahl": finish(True), "emaille": finish(),
        "laub": foliage(),
    }.items():
        sheet.save(folder / (name + ".png"))
