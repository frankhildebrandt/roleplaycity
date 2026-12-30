"""One pattern sheet: edges, seams for both halves and the loose parts of each half."""

from typing import Callable, NamedTuple


class Design(NamedTuple):
    neck: Callable
    leg: Callable
    seams: tuple = ()
    top: tuple = ()
    bottom: tuple = ()
    binding: float = 5
