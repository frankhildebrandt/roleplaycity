"""Render the second set of 32 original flash designs with the game's vector pen."""

from pathlib import Path

from PIL import Image

import blackout
import flash
import cathedral
import portrait
import riot
from inkpen import CELL, SCALE, Pen

ROOT = Path(__file__).resolve().parents[3]
MOTIFS = riot.SHEET + cathedral.SHEET + portrait.SHEET + blackout.SHEET


def render(paint):
    """Keep the pigment and the monochrome stencil registered at every edge."""
    canvas = Image.new("RGBA", (CELL*SCALE, CELL*SCALE))
    paint(Pen(canvas))
    return canvas.resize((CELL, CELL), Image.Resampling.BOX)


def swatches(atlas):
    """Match the native pigment ramps in the gallery, including the two-tone legacy flash."""
    colours = (0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32)
    result = Image.new("RGBA", (16*96, 32*96))
    small = atlas.resize((8*96, 4*96), Image.Resampling.LANCZOS)
    grey = small.convert("RGB").convert("L", (0.25, 0.5, 0.25, 0))
    alpha = small.getchannel("A")
    for i, colour in enumerate(colours):
        channels = []
        for shift in (16, 8, 0):
            dark = colour >> shift & 255
            channels.append(grey.point([round(dark+(205-dark)*v/255) for v in range(256)]))
        result.paste(Image.merge("RGBA", (*channels, alpha)), (0, i*384))
    result.paste(small, (768, 0))
    result.paste(Image.merge("RGBA", (grey, grey, grey, alpha)), (768, 384))
    old = flash.atlas().resize((768, 384), Image.Resampling.LANCZOS).getchannel("A")
    gradient = Image.new("RGBA", old.size)
    for y in range(384):
        t = (y%96+.5)/96
        rgb = tuple(round(a+(b-a)*t) for a, b in zip((218, 41, 91), (18, 101, 184)))
        gradient.paste(rgb, (0, y, 768, y+1))
    gradient.putalpha(old)
    result.paste(gradient, (768, 768))
    return result


def build():
    """Write all three colour modes from a single set of paths."""
    atlas = Image.new("RGBA", (CELL*8, CELL*4))
    names = []
    for i, (name, paint) in enumerate(MOTIFS):
        tile = render(paint)
        left, top, right, bottom = tile.getbbox()
        assert min(left, top, CELL-right, CELL-bottom) >= 5, (name, tile.getbbox())
        atlas.paste(tile, (i%8*CELL, i//8*CELL))
        names.append(f'    "{name}",\n')
    path = ROOT / "assets/characters/ink"
    atlas.save(path / "nocturne.png")
    swatches(atlas).save(path / "swatches.png")
    (ROOT / "games/linden/tattoos/nocturne.lua").write_text(
        "return {\n" + "".join(names) + "}\n", encoding="utf-8")


if __name__ == "__main__":
    build()
