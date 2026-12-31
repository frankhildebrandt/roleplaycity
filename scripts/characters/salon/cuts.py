"""Measurements of the open cuts. Heights are millimetres below the centre of the skull."""

from dataclasses import dataclass, field, replace


@dataclass(frozen=True)
class Cut:
    back: float                     # length at the middle of the back
    side: float                     # length beside the face
    part: float = 0.                # offset of the parting to the right
    face: tuple = (72, 0, -52)      # where the front strand falls free of the temple
    bow: float = 1.12               # how low the front strand crosses the temple
    volume: float = 14.             # lift over the skull
    front: float = .55              # share of the volume that reaches the face
    flare: float = 0.               # spread of the lower half
    curl: float = 0.                # turn of the tips, inwards when negative
    split: float = 0.               # share of each side that falls in front of the shoulder
    slope: tuple = (.95, 2.6)       # angles between which the side length turns into the back length
    wave: tuple = ()                # amplitude, wavelength and disorder
    tip: float = 10.                # length over which the ends thin out
    ragged: float = .03             # uneven share of the length
    layers: tuple = ()              # shorter overlays as (share of the length, extra lift, curl)
    fringe: tuple = ()              # height above the skull centre, half width, sweep and roughness
    bangs: tuple = ()               # length and outward curl of a parted fringe
    tendrils: float = 0.             # length of a thin strand that falls into the face on each side
    cropped: bool = False           # show the hairline with sideburns below short sides
    arch: tuple = ()                # height added to the front hairline, more of it at the parting, lift at the root
    tied: float = 0.                # share of each side at the front that belongs to a knot
    heavy: dict = field(default_factory=dict)   # other measurements for the side away from the parting

    def half(self, side):
        """Return the measurements of one side. The hair over a side parting may be longer and cross the forehead."""
        return replace(self, **self.heavy) if side * self.part < 0 else self

    def groups(self):
        """Return the parts of each side as (span from the face to the back, falls in front of the shoulder)."""
        if not self.split:
            return [((self.tied, 1.), False)]
        return [((self.tied, self.split), True), ((self.split - .05, 1.), False)]


CUTS = {
    "sidebob": Cut(back=112, side=112, part=-38, volume=17, curl=-8, tip=7, ragged=.02,
                   heavy=dict(face=(56, 2, -82), bow=1.30, volume=19)),
    "long": Cut(back=430, side=330, part=2, volume=14, flare=2, curl=5, wave=(4, 170, .2), tip=30, ragged=.05),
    "asym": Cut(back=80, side=76, part=-46, volume=21, curl=-8, tip=8, ragged=.03, slope=(1.0, 2.6),
                heavy=dict(side=124, face=(44, -14, -90), bow=1.42, volume=24)),
    "curtains": Cut(back=72, side=22, volume=16, front=.9, face=(76, 6, -58), bow=1.0, curl=-24, tip=34,
                    ragged=.14, slope=(1.3, 2.7), bangs=(46, 13), cropped=True),
    "mullet": Cut(back=205, side=-2, volume=15, slope=(1.75, 2.35), tip=26, ragged=.10, curl=5,
                  wave=(3, 95, .4), layers=((.6, 4, 5),), fringe=(26, .80, .10, 5), cropped=True),
    "page": Cut(back=92, side=84, volume=17, curl=-13, tip=6, fringe=(10, .92, 0, 1.5)),
    "micro": Cut(back=66, side=62, part=6, volume=15, curl=-6, tip=5, fringe=(33, .80, 0, 1.5)),
    "french": Cut(back=90, side=86, volume=17, curl=5, wave=(4, 84, .3), tip=14, ragged=.06,
                  fringe=(13, .84, .06, 4)),
    "blunt": Cut(back=102, side=106, part=10, volume=14, flare=-2, curl=-4, tip=5, ragged=.01),
    "aline": Cut(back=78, side=142, part=20, volume=15, flare=-3, curl=-4, tip=6, ragged=.02,
                 slope=(1.0, 2.9)),
    "stacked": Cut(back=74, side=108, part=24, volume=23, curl=-9, tip=9, ragged=.04, slope=(1.1, 2.5),
                   layers=((.74, 4, -5), (.52, 7, -4))),
    "lob": Cut(back=168, side=168, part=12, volume=15, flare=2, curl=4, tip=10),
    "wavy": Cut(back=122, side=122, part=24, volume=19, flare=6, wave=(7, 84, .22), tip=14, ragged=.05),
    "shag": Cut(back=178, side=150, volume=18, flare=4, curl=8, wave=(4, 96, .35), tip=26, ragged=.12,
                layers=((.66, 4, 8), (.42, 7, 8)), bangs=(30, 12)),
    "wolf": Cut(back=265, side=210, volume=18, curl=8, wave=(5, 110, .35), tip=40, ragged=.16, split=.44,
                layers=((.56, 5, 9), (.33, 8, 9)), bangs=(46, 14)),
    "butterfly": Cut(back=335, side=310, volume=19, flare=3, curl=10, wave=(4, 150, .2), tip=30, ragged=.07,
                     split=.46, layers=((.62, 5, 16), (.4, 8, 18)), bangs=(74, 20)),
    "fringe": Cut(back=340, side=330, volume=14, split=.44, tip=14, ragged=.03, fringe=(11, .86, 0, 1.5)),
    "beach": Cut(back=365, side=340, part=14, volume=17, flare=4, wave=(8, 116, .3), split=.46, tip=28,
                 ragged=.06),
    "sleek": Cut(back=390, side=365, volume=11, split=.46, tip=12, ragged=.02),
    "side": Cut(back=300, side=290, part=34, volume=21, flare=4, wave=(10, 120, .1), split=.46, tip=20,
                ragged=.04),
    "spiral": Cut(back=126, side=112, part=16, volume=24, front=.8, flare=14, tip=30, wave=(5, 40, .5)),
    "curls": Cut(back=318, side=286, part=12, volume=24, front=.8, flare=12, split=.46, tip=40, wave=(6, 56, .4)),
    "box": Cut(back=392, side=360, volume=10, front=.9, flare=4, split=.44),
    "braidbob": Cut(back=128, side=124, volume=10, front=.9, flare=6),
    "swept": Cut(back=440, side=330, part=-14, volume=14, front=.95, wave=(3, 190, .15), tip=40, ragged=.05,
                 tendrils=112, heavy=dict(side=575, tendrils=88, split=.74, volume=18, flare=9, tip=70, ragged=.08)),
    "full": Cut(back=262, side=238, volume=39, front=.46, face=(68, 0, -60), bow=1.2, flare=13, curl=-16, split=.62, tip=22, ragged=.04),
    "halfbun": Cut(back=300, side=280, volume=11, split=.46, wave=(5, 118, .3), tip=22, ragged=.05, tied=.13),
}
