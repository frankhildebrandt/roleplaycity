"""Sew one draped dress from a pattern and the function that decorates its front and back."""

from dresses.bindings import finish
from dresses.shell import Shell
from klint_dresses import skirts
from klint_dresses.notions import BodicePanel


def make(model, bodice, index, pattern, decorate, sew=skirts.sew):
    """Export the matching skin and the cloth. Heights on both panels count down from the shoulder to the waist."""
    shoulder = model.joints["upperarm_r"][1]
    shell = Shell()
    waist, edges = bodice.sew(shell, pattern, index)
    sew(shell, model, waist, pattern)
    front, back = BodicePanel(shell, shoulder), BodicePanel(shell, shoulder, back=True)
    before = shell.count
    decorate(index, front, back, (shoulder - bodice.waist) * 1000)
    assert shell.count > before, index
    finish(model, shell, edges, pattern)
    shell.export(model, f"dress{index}", draped=True)
