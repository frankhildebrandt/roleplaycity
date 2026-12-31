"""Laminated binding boards, plastic tabs and small metal fittings."""

from examples.finish import Finish


def board(m, width, depth):
    """Keep the contact plane flat where the wrapped edges roll under the board."""
    m.finishes = {
        "gold": Finish(.32, .81), "steel": Finish(.42, .65), "chrome": Finish(.24, .84),
        "silver": Finish(.31, .72), "ink": Finish(.45, .6), "navy": Finish(.52),
        "petrol": Finish(.42), "honey": Finish(.46), "turquoise": Finish(.46),
        "coral": Finish(.46), "lagoon": Finish(.46),
    }
    m.slab("navy", (0, 0, .003), (width, depth, .006), .011, bevel=.0018)


def distant_page(m, centre, width, depth, header):
    """Keep the letterhead and the paper in the binding palette beyond reading distance."""
    x, y, z = centre
    m.panel("navy", (x, y+(depth-header)/2, z), width, header, (-90, 0, 0))
    m.panel("cream", (x, y-header/2, z), width, depth-header, (-90, 0, 0))
