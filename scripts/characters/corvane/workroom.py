"""Prepare each fitting block once per rig, and only when a cut asks for it."""

from functools import cached_property

from dresses.bodice import Bodice
from underwear.block import Block
from underwear.waist import Pattern


class Workroom:
    def __init__(self, model):
        self.model = model

    @cached_property
    def block(self):
        """The fitted block for underwear, bodies, shirts and trousers."""
        return Block(self.model)

    @cached_property
    def waists(self):
        """The waistbands of all trousers, for the skin between them and a short top."""
        return Pattern(self.block)

    @cached_property
    def bodice(self):
        """The upper half of every dress and nightgown."""
        return Bodice(self.model)

    @property
    def shoulder(self):
        return self.model.joints["upperarm_r"][1]
