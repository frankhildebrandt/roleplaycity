"""Check the hollow hems of loose boxers and the bare thigh continuing behind them."""

from bottoms_legs import free_legs, hems
from tattoo_layers import Part
from underwear_assets import LOOSE, border
from wardrobe_assets import Library


def lower(library, parts, index, loose):
    """Return the seams left between the skin and the cloth, with loose legs tested on their own."""
    cloth, waist, legs = pieces = [parts[f"{key}{index}"] for key in ("briefs", "waist", "legs")]
    outline = border(*pieces)
    if not loose:
        assert len(border(*pieces, fitted=True)) == len(outline), index
        return outline
    name = f"briefs{index}"
    attrs = library.meshes[name]["primitives"][0]["attributes"]
    travel = library.read(attrs["_DRAPE"]) if "_DRAPE" in attrs else None
    return free_legs(name, cloth.keys, hems(library, name, cloth), outline, travel, legs)


def check(body):
    library = Library(f"underwear-{body}")
    parts = {name: Part(library, name) for name in library.meshes if name.startswith(("briefs", "waist", "legs"))}
    fitted = border(*(parts[f"{key}5"] for key in ("briefs", "waist", "legs")))
    for index in LOOSE:
        assert lower(library, parts, index, True) == fitted, index
    print(f"PASS {body} | {len(LOOSE)} loose boxers with hollow hems on 63 shapes")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
