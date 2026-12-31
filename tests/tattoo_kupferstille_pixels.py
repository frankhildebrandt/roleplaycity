"""Check both hidden studio runs and print the on-model contact sheets."""

import re
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageStat

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/characters/ink"))
from flash import caption_font
from kupferstille.build import FIRST, MOTIFS


def bare_views():
    """Read the camera of each design from the studio test, so both always agree."""
    source = (ROOT / "tests/tattoo_kupferstille_graphics.lua").read_text(encoding="utf-8")
    table = source[source.index("local views = {"):source.index("local aim")]
    result = {}
    for row in re.findall(r"^    \{(.+)\},$", table, re.M):
        region, zoom, *ids = row.split(", ")
        for number in ids:
            result[int(number)] = f"bare-{region}-{round(float(zoom)*100)}"
    assert sorted(result) == list(range(FIRST, FIRST+len(MOTIFS)))
    return result


def stage(tag, body):
    """Exclude the toolbar, outfit buttons and all labels from the comparison."""
    with Image.open(ROOT / f"build/ink-kupferstille-{tag}-{body}.png") as image:
        image = image.convert("RGB")
        if image.size != (1200, 790):
            assert image.size == (2400, 1580), image.size
            image = image.resize((1200, 790), Image.Resampling.BOX)
        return image.crop((80, 115, 640, 675))


def visibility(body, bare):
    """Check opacity, network replay and full jacket coverage on the first sleeve face."""
    blank, half, full = stage(bare[322], body), stage("half", body), stage(322, body)

    def distance(image):
        return sum(ImageStat.Stat(ImageChops.difference(blank, image)).sum)

    ratio = distance(half)/distance(full)
    assert .38 < ratio < .62, (body, ratio)
    for expected, tag in ((half, "loaded"), (stage("jacket-before", body), "jacket")):
        difference = ImageChops.difference(expected, stage(tag, body))
        assert max(hi for _, hi in difference.getextrema()) <= 5, (body, tag)


def compare(body, bare):
    """Every start size must show ink around the click, with free skin and dark lines."""
    page = Image.new("RGB", (2400, 60+6*270), "#172931")
    draw = ImageDraw.Draw(page)
    face = caption_font()
    draw.text((18, 30), f"KUPFERSTILLE     /     MODELL {body}", "#98e3cf", face.font_variant(size=23), "lm")
    draw.text((2382, 30), "LINDENHOLM     /     321 – 380", "#fff4e3", face, "rm")
    for i, (name, _, _) in enumerate(MOTIFS):
        tag = FIRST+i
        shot, blank = stage(tag, body), stage(bare[tag], body)
        r, g, b = ImageChops.difference(shot, blank).split()
        depth = ImageChops.lighter(ImageChops.lighter(r, g), b)
        mask = depth.point(lambda v: 255 if v > 25 else 0)
        area = mask.histogram()[255]
        assert area > 700, (tag, body, "empty preview", area)
        left, top, right, bottom = mask.getbbox()
        assert left < 480 and right > 80 and top < 480 and bottom > 80, (tag, body, "missed click")
        # A grey wash would cover its box. Engraving leaves most of the skin untouched.
        assert area < .55*(right-left)*(bottom-top), (tag, body, "grey wash", area)
        # Compare the ink with its own patch of skin, away from the antialiased rims.
        ink = ImageStat.Stat(shot.convert("L"), depth.point(lambda v: 255 if v > 60 else 0)).mean[0]
        skin = ImageStat.Stat(blank.convert("L"), mask).mean[0]
        assert ink < .62*skin, (tag, body, "pale lines", ink, skin)
        cx, cy = (left+right)//2, (top+bottom)//2
        radius = min(280, 24+max(right-left, bottom-top)//2)
        cx, cy = (max(radius, min(560-radius, v)) for v in (cx, cy))
        x, y = 8+i % 10*240, 60+i//10*270
        crop = shot.crop((cx-radius, cy-radius, cx+radius, cy+radius))
        page.paste(crop.resize((224, 224), Image.Resampling.LANCZOS), (x, y))
        draw.text((x+112, y+244), f"{tag}   {name}", "#fff4e3", face.font_variant(size=17), "mm")
    page.save(ROOT / f"build/kupferstille-modell-{body}.png")


if __name__ == "__main__":
    views = bare_views()
    for rig in (1, 2):
        visibility(rig, views)
        compare(rig, views)
    print("PASS 120 studio placements, free skin, dark lines, half strength, network replay and jacket occlusion")
