"""Check both hidden studio runs and print the on-model contact sheets."""

from pathlib import Path
import sys

from PIL import Image, ImageChops, ImageDraw, ImageStat

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/characters/ink"))
from flash import caption_font
from schicht.build import MOTIFS

# Camera numbers in ID order, from the forearm at 265 to the back at 296.
REGIONS = (29, 25, 16, 43, 42, 37, 35, 25, 26, 43, 25, 33, 33, 26, 45, 45,
           25, 37, 25, 42, 26, 29, 37, 16, 26, 25, 43, 37, 16, 16, 35, 16)


def stage(tag, body):
    """Exclude the toolbar, outfit buttons and all labels from the comparison."""
    with Image.open(ROOT / f"build/ink-schicht-{tag}-{body}.png") as image:
        assert image.size == (1200, 790)
        return image.convert("RGB").crop((80, 115, 640, 675))


def visibility(body):
    """Check opacity, network replay, full jacket coverage and partial back coverage."""
    bare = stage("bare-25", body)
    half = stage("half", body)
    full = stage(281, body)

    def distance(image):
        return sum(ImageStat.Stat(ImageChops.difference(bare, image)).sum)

    ratio = distance(half)/distance(full)
    assert .38 < ratio < .62, (body, ratio)
    for expected, tag in ((half, "loaded"), (stage("jacket-before", body), "jacket")):
        difference = ImageChops.difference(expected, stage(tag, body))
        assert max(hi for _, hi in difference.getextrema()) <= 5, (body, tag)

    def area(after, before):
        diff = ImageChops.difference(stage(after, body), stage(before, body))
        return sum(diff.convert("L").histogram()[26:])

    visible = area("outfit-296", "outfit-bare") / area(296, "bare-16")
    assert .40 < visible < .85, (body, visible)


def compare(body):
    """Check each preset against its own bare region and show the actual clicked area."""
    page = Image.new("RGB", (1920, 1144), "#172931")
    draw = ImageDraw.Draw(page)
    face = caption_font()
    draw.text((18, 30), f"SCHICHTWECHSEL     /     MODELL {body}", "#98e3cf", face.font_variant(size=23), "lm")
    draw.text((1902, 30), "LINDENHOLM     /     265 – 296", "#fff4e3", face, "rm")
    for i, region in enumerate(REGIONS):
        tag = 265+i
        shot = stage(tag, body)
        r, g, b = ImageChops.difference(shot, stage(f"bare-{region}", body)).split()
        mask = ImageChops.lighter(ImageChops.lighter(r, g), b)
        mask = mask.point(lambda v: 255 if v > 25 else 0)
        assert mask.histogram()[255] > 4500, (tag, body, "empty preview")
        left, top, right, bottom = mask.getbbox()
        assert left < 280 < right and top < 280 < bottom, (tag, body, "missed click")
        radius = max(124, 24+max(abs(v-280) for v in (left, top, right, bottom)))
        box = (280-radius, 280-radius, 280+radius, 280+radius)
        x, y = 8+i%8*240, 60+i//8*270
        page.paste(shot.crop(box).resize((224, 224), Image.Resampling.LANCZOS), (x, y))
        label = f"{tag}   {MOTIFS[i][0]}"
        draw.text((x+112, y+244), label, "#fff4e3", face.font_variant(size=17), "mm")
    page.save(ROOT / f"build/schicht-modell-{body}.png")


if __name__ == "__main__":
    for rig in (1, 2):
        visibility(rig)
        compare(rig)
    print("PASS 64 studio placements, half strength, network replay, jacket and strap occlusion")
