"""Leave the woven swim shorts open while retaining the fitted seams of the top and waist."""

from tops.sewing import sew, surface
from underwear import hems


def swim_shell(piece, model, style):
    """Use the trouser facing on the two loose openings. Preserve the existing close-fitting suits."""
    if style not in ("boxer", "board", "guard", "spa", "reef", "current", "outrigger"):
        return sew(piece, model)
    shell = surface(piece, model)
    leg = piece.values["leg"]
    rims = hems.openings(shell.faces[0], leg)
    hems.underlap(piece, rims, hem="leg", height="h")
    hems.turn(shell, piece, rims, leg, style, folded=style == "guard")
    return shell
