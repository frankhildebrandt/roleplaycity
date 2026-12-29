"""Check the real studio captures and print all twelve placements on each adult rig."""

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps, ImageStat

from tattoo_atelier import ASSETS, ROOT, cell
from betrieb.build import FIRST, MOTIFS
from flash import caption_font


def stage(tag, body):
    """Exclude toolbar, title and clothing controls from the image comparison."""
    with Image.open(ROOT / f"build/ink-betrieb-{tag}-{body}.png") as shot:
        assert shot.size == (1200, 790)
        return shot.convert("RGB").crop((80, 115, 640, 675))


def coverage(shot, bare):
    """Keep isolated raster differences at clothing edges out of the stamp bounds."""
    r, g, b = ImageChops.difference(shot, bare).split()
    mask = ImageChops.lighter(r, ImageChops.lighter(g, b)).point(lambda v: 255 if v > 25 else 0)
    return mask.filter(ImageFilter.MedianFilter(3))


def imprint(shot, mask):
    """Retain the internal linework even on nearly circular silhouettes."""
    dark = ImageOps.invert(shot.convert("L"))
    return ImageChops.multiply(dark, mask).crop(mask.getbbox()).resize((32, 32), Image.Resampling.BOX)


def error(tile, actual, angle):
    """Positive studio angles rotate clockwise, opposite to Pillow's convention."""
    view = tile.rotate(-angle, expand=True)
    expected = imprint(view, view.getchannel("A"))
    return ImageStat.Stat(ImageChops.difference(actual, expected)).mean[0]


def upright(tile, actual, label):
    """Allow for a tilted limb, but reject mirrors and upside-down stamps."""
    def distance(source):
        return min(error(source, actual, angle) for angle in range(-15, 16, 5))

    normal = distance(tile)
    for wrong in (ImageOps.flip(tile), ImageOps.mirror(tile), tile.rotate(180)):
        assert normal < distance(wrong), label


def controls(art, body):
    """Measure low and half strength, adjusted size, position, pigment and journal playback."""
    bare, full = stage("bare-299", body), stage(299, body)

    def distance(shot):
        return sum(ImageStat.Stat(ImageChops.difference(shot, bare)).sum)

    for strength, low, high in ((5, .025, .08), (50, .38, .62)):
        ratio = distance(stage(f"strength-{strength}", body))/distance(full)
        assert low < ratio < high, (body, strength, ratio)
    adjusted = stage("adjusted", body)
    mask = coverage(adjusted, bare)
    ratio = mask.histogram()[255]/coverage(full, bare).histogram()[255]
    assert .5 < ratio < .85, (body, ratio)
    _, top, _, bottom = mask.getbbox()
    assert 290 < (top+bottom)/2 < 315, body
    tile, actual = cell(art, 299-FIRST), imprint(adjusted, mask)
    assert error(tile, actual, 37) < min(error(tile, actual, a) for a in (0, -37)), body

    def teal(shot):
        r, g, _ = shot.crop((225, 214, 335, 360)).split()
        return sum(ImageChops.subtract(g, r).histogram()[35:])

    assert teal(full) > 400 and teal(adjusted) < 10, body
    replay = ImageChops.difference(adjusted, stage("loaded", body))
    assert max(hi for _, hi in replay.getextrema()) <= 5, body


def compare(art, body):
    """Show the clicked skin patches in catalogue order, with the printed ID beneath each."""
    sheet = Image.new("RGB", (1088, 970), "#152a33")
    draw = ImageDraw.Draw(sheet)
    face = caption_font()
    draw.text((16, 31), f"FUNDSTÜCKE    /    MODELL {body}", "#98e3cf", face.font_variant(size=23), "lm")
    draw.text((1072, 31), "LINDENHOLM     /     297 – 308", "#fff4e3", face, "rm")
    for i, (name, _, _) in enumerate(MOTIFS):
        tag = FIRST+i
        shot = stage(tag, body)
        mask = coverage(shot, stage(f"bare-{tag}", body))
        assert mask.histogram()[255] > 4500, (tag, body, "empty preview")
        left, top, right, bottom = mask.getbbox()
        assert left < 280 < right and top < 280 < bottom, (tag, body, "missed click")
        upright(cell(art, i), imprint(shot, mask), (tag, body, "orientation"))
        if tag in (303, 307):
            worn = coverage(stage(f"outfit-{tag}", body), stage(f"outfit-bare-{tag}", body))
            visible = ImageChops.multiply(worn, mask).histogram()[255] / mask.histogram()[255]
            assert .3 < visible < .99, (tag, body, "strap coverage", visible)
        radius = max(124, 24+max(abs(v-280) for v in (left, top, right, bottom)))
        box = (280-radius, 280-radius, 280+radius, 280+radius)
        x, y = 8+i%4*272, 60+i//4*302
        sheet.paste(shot.crop(box).resize((256, 256), Image.Resampling.LANCZOS), (x, y))
        draw.text((x+128, y+277), f"{tag}   {name}", "#fff4e3", face, "mm")
    sheet.save(ROOT / f"build/betrieb-modell-{body}.png")


if __name__ == "__main__":
    with Image.open(ASSETS / "betrieb.png") as atlas:
        for rig in (1, 2):
            controls(atlas, rig)
            compare(atlas, rig)
    print("PASS 24 studio placements, orientation, clothing, strength, size, position, greyscale and replay")
