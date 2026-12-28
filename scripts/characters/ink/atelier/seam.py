"""Keep a repeatable 224-pixel strip inside a padded 256-pixel tattoo cell."""

from PIL import ImageOps

from inkpen import SCALE


def finish_band(p):
    """Mirror the two joining columns to cancel subpixel rounding, then continue both ends."""
    image = p.mask
    left, right, bleed = 16*SCALE, 240*SCALE, 6*SCALE
    join = 2*SCALE
    image.paste(ImageOps.mirror(image.crop((left, 0, left+join, image.height))), (right-join, 0))
    image.paste(image.crop((right-bleed, 0, right, image.height)), (left-bleed, 0))
    image.paste(image.crop((left, 0, left+bleed, image.height)), (right, 0))
    image.paste(0, (0, 0, left-bleed, image.height))
    image.paste(0, (right+bleed, 0, image.width, image.height))
