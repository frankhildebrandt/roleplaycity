"""Docklauf men's lasts. Each pattern is fitted to both adult rigs by the shoe baker."""

from .docklauf_parts import dress, leisure, punk, street, water, work
from .salon_parts.finish import smooth_upper

CUTS = {
    165: dress.wholecut,
    166: dress.monk,
    167: dress.button,
    168: dress.opera,
    169: dress.longwing,
    170: dress.beat,
    171: punk.picker,
    172: punk.steel,
    173: punk.zip_boot,
    174: punk.platform,
    175: street.puff,
    176: street.vert,
    177: street.shroud,
    178: street.terrace,
    179: street.viaduct,
    180: work.trawler,
    181: work.met_guard,
    182: work.logger,
    183: work.wedge,
    184: work.dial,
    185: leisure.driver,
    186: leisure.desert,
    187: leisure.felt,
    188: leisure.slide,
    189: water.split_toe,
    190: water.dinghy,
    191: water.paddle,
    192: water.kayak,
}


def build(s, cut):
    """Expose the fitted foot in low vamps and shorten the shin insert inside boots."""
    s.open = cut in (168, 185, 187, 188, 191)
    s.shaft = cut in (167, 170, 171, 173, 174, 176, 180, 181, 182, 183, 186, 189, 190)
    CUTS[cut](s)
    if not s.open:
        smooth_upper(s)
