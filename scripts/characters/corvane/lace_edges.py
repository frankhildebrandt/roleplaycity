"""Closer elastics for the shaped edges of the lace series."""

from contextlib import contextmanager

from underwear import elastic


@contextmanager
def fine(spacing=0.010):
    """Sample the sewn elastics more closely, so that they follow petals, steps and leaves around their corners."""
    usual, elastic.SPACING = elastic.SPACING, spacing
    try:
        yield
    finally:
        elastic.SPACING = usual
