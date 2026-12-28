"""Draw the four Lindenholm makers' marks with the tattoo studio's vector pen."""

from pathlib import Path
import re
import sys

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from ink.inkpen import CELL, SCALE, Pen
from source import ROOT


def kaimetrik(p):
    """A copper sextant pivot and a K cut into a graduated arc."""
    p = p.at(-7, 0)
    p.solid("M31 34 L64 34 L64 222 L31 222 Z")
    p.solid("M93 93 L156 30 L203 30 L116 116 Z")
    p.solid("M71 151 L94 128 L188 222 L141 222 Z")
    p.solid("M110 128 L133 105 L199 171 Q224 115 189 68 L212 45 "
            "Q272 125 205 223 Z", 128)
    p.dot(77, 120, 21, 0)
    p.dot(77, 120, 14, 128)
    p.line("M209 99 L233 93 M215 133 L238 134", 5, 0)


def bogenkoje(p):
    """Two arches and a pair of round spectacles above the sweep of a boat."""
    p.solid("M22 146 L22 95 C22 27 100 8 128 60 C156 8 234 27 234 95 L234 146 "
            "Q192 199 128 150 Q64 199 22 146")
    for half in p.sides():
        half.dot(78, 115, 36, 0)
        half.dot(78, 115, 19, 128)
    p.line("M109 112 Q128 97 147 112", 12, 0)
    p.solid("M27 169 Q128 226 229 169 Q204 225 128 225 Q52 225 27 169", 128)


def flutlauf(p):
    """A swept F cut back by a breaking wave."""
    p.solid("M18 224 L97 38 L240 38 L225 73 L123 73 L109 105 L194 105 "
            "L180 137 L95 137 L58 224")
    p.solid("M77 224 C106 159 137 148 176 153 Q214 159 242 123 "
            "Q222 185 177 184 Q140 177 116 224", 128)
    p.solid("M14 137 L28 105 L49 105 L36 137 M38 83 L57 38 L79 38 L61 83", 128)


def faltlicht(p):
    """Fold two theatre gels around a four-point flash."""
    for half in p.sides():
        half.solid("M122 91 Q80 41 16 32 L34 123 L94 136 Z")
        half.solid("M34 134 L91 146 L51 216 Z", 128)
        half.solid("M63 220 L122 150 L122 183 Z")
        half.solid("M38 52 L92 119 L117 96 Q86 65 38 52", 128)
    p.spark(128, 121, 18, 128)


def marks():
    """Use the same RGB pairs as the in-game catalogue."""
    source = (ROOT / "games/linden/brands/optics.lua").read_text(encoding="utf-8")
    entries = re.findall(r'brand\("([a-z]+)", "([^"]+)", 0x(\w+), 0x(\w+)', source)
    for (key, name, ink, accent), draw in zip(entries, (kaimetrik, bogenkoje, flutlauf, faltlicht), strict=True):
        assert key == draw.__name__
        mask = Image.new("L", (CELL * SCALE,) * 2)
        draw(Pen(mask))
        art = Image.new("RGBA", mask.size)
        for value, rgb in ((128, accent), (255, ink)):
            art.paste("#" + rgb, (0, 0, *mask.size), mask.point(lambda n: 255 if n == value else 0))
        yield key, name, art.resize((512, 512), Image.Resampling.BOX)


if __name__ == "__main__":
    directory = ROOT / "assets/brands"
    directory.mkdir(parents=True, exist_ok=True)
    for key, _, image in marks():
        image.save(directory / f"{key}.png", optimize=True)
