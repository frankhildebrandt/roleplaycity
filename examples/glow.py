"""Finishes that shine at dusk. By day they look like the paint or print they are made of."""

from dataclasses import dataclass

from objects.glb import GLOW


@dataclass(frozen=True)
class Glow:
    """Use it in place of a colour or a print. A strength of one equals a white wall in the shade."""
    paint: object
    strength: float


def lamp(paint):
    return Glow(paint, 4)


def sign(paint):
    return Glow(paint, 2.2)


def screen(paint):
    return Glow(paint, 1.2)


def unwrap(paint):
    """Return the colour or print together with its strength, zero for an ordinary finish."""
    return (paint.paint, paint.strength) if isinstance(paint, Glow) else (paint, 0)


def emit(out, material, strength):
    """Let a textured glTF material emit its own base colour. Return the same material."""
    material["emissiveFactor"] = [1, 1, 1]
    material["emissiveTexture"] = material["pbrMetallicRoughness"]["baseColorTexture"]
    material["extensions"] = {GLOW: {"emissiveStrength": strength}}
    out.doc["extensionsUsed"] = [GLOW]
    return material
