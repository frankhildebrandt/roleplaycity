"""Attach the individual finishes after the skirt and its open hem have been sewn."""

from dresses.applique import Surface

from . import concert, hardware, stage, tailoring


def decorate(shell, block, piece, skirt, hem):
    style = skirt.cut.style
    shoulder, width, waist = block.shoulder, block.width, skirt.waist
    front, back = Surface(shell), Surface(shell, back=True)
    if style == "concert":
        concert.mark(front, back, shoulder)
    elif style == "zip":
        tailoring.zipper(front, shoulder, hem)
    elif style == "chain":
        hardware.chains(front, hardware.backing(shell, piece, block.model, back=True), shoulder, width)
    elif style == "orbit":
        tailoring.orbit(front, hardware.backing(shell, piece, block.model), shoulder, waist, width)
    elif style == "corset":
        tailoring.corset(front, back, shoulder, waist)
    elif style == "cowl":
        tailoring.cowl(front, shoulder)
    elif style == "tails":
        tailoring.tails(front, back, hardware.backing(shell, piece, block.model), shoulder, waist)
    elif style == "studs":
        tailoring.belts(front, skirt, shoulder, width, waist)
    elif style == "fringe":
        stage.fan(front, shoulder)
        stage.fringe(shell, skirt)
    elif style == "slit":
        tailoring.gathered(front, waist)
    elif style == "prism":
        stage.prism(front, shoulder, width, waist)
