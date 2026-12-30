"""Shape the lower panels, from narrow kick pleats to flared, stepped overskirts."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from dresses.lining import hemline
from dresses.movement import settle
from dresses.shell import strip
from dresses.skirt import Skirt
from underwear.panels import BAND, CLOTH, LACE, STITCH


def edge(curve, angle):
    """Height of the pattern edge above the grain line, in metres."""
    if curve == "vent":
        return .047 * abs(np.sin(angle))**16
    if curve == "tails":
        return -.037 * np.cos(2 * angle)
    if curve == "overlap":
        return .074 * np.maximum(0, np.cos(angle - .56))**10 - .023 * np.sin(angle)
    if curve == "arc":
        return .026 * np.cos(angle + .62)
    if curve == "shell":
        return .018 * np.cos(8 * angle)
    if curve == "star":
        return .044 * np.abs(np.sin(5 * angle)) - .027
    if curve == "train":
        return .035 * np.cos(angle) - .055 * np.maximum(0, -np.cos(angle))**4
    if curve == "kite":
        return .052 * np.arcsin(np.sin(4 * angle)) / (np.pi / 2)
    assert curve == "level"
    return 0


def intervals(cut, length):
    """Subdivide the cloth between waistband, turned flounces and border seams."""
    marks = [(.012, 0, CLOTH)]
    if cut.belt:
        end = .012 + .001 * cut.belt
        marks.extend([(.016, .004, STITCH), (end, .005, BAND), (end + .004, 0, STITCH)])
    if cut.trim in ("flounce", "tiers"):
        for level in ((.40, .68) if cut.trim == "tiers" else (.74,)):
            at = length * level
            marks.extend([(at - .038, .008, CLOTH), (at, .021, CLOTH),
                          (at + .005, .020, BAND), (at + .009, 0, STITCH)])
    borders = {
        "rail": [(55, CLOTH), (36, BAND), (24, CLOTH), (17, BAND)],
        "pin": [(43, CLOTH), (39, STITCH), (25, CLOTH), (21, STITCH)],
        "braid": [(38, CLOTH), (32, STITCH), (12, BAND), (6, STITCH)],
        "lace": [(52, CLOTH), (48, BAND), (0, LACE)],
        "fringe": [(68, CLOTH), (56, BAND)],
    }
    border = borders.get(cut.trim, [(15, CLOTH), (9, STITCH)])
    marks.extend((length - mm * .001, 0, trim) for mm, trim in border)
    if cut.trim != "lace":
        marks.append((length, 0, CLOTH))
    last, loft = 0, 0
    for drop, lift, role in marks:
        assert drop > last
        steps = max(1, round((drop - last) / .036)) if role == CLOTH else 1
        for step in range(1, steps):
            t = step / steps
            yield last + (drop - last) * t, loft + (lift - loft) * t, role
        yield drop, lift, role
        last, loft = drop, lift


def panel_roles(skirt):
    """Assign the contrast gores by segment so sewn boundaries stay sharp after posing."""
    angle = skirt.angle + np.pi / len(skirt.angle)
    if skirt.cut.trim == "gore":
        return np.where(np.cos(angle * (skirt.cut.folds // 2)) > .47, BAND, CLOTH)
    if skirt.cut.trim == "panel":
        return np.where(abs(np.cos(angle)) < .29, BAND, CLOTH)
    if skirt.cut.trim == "box":
        return np.where(np.cos(angle * skirt.cut.folds) < -.72, STITCH, CLOTH)


def fringe(shell, skirt, hem, normal):
    """Turn individual tassels over the lower border at alternating lengths."""
    for i in range(0, len(hem), 2):
        section = slice(i, i + 2)
        top = shifted(hem[section], .004 * normal[section] + [0, .046, 0])
        tip = shifted(hem[section], .013 * normal[section] - [0, .042 + .024 * np.cos(i), 0])
        tip += .35 * (tip.mean(axis=0) - tip)
        inside = shifted((top + tip) / 2, -.006 * normal[section])
        shell.facing([top, tip], [BAND if i % 4 else STITCH], inside, closed=False)


def sew(shell, model, waist, cut):
    """Carry the rig weights of each draped row through the added folds and hems."""
    skirt = Skirt(model, cut, shell.rows[0][waist])
    angle = skirt.angle
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    height = edge(cut.edge, angle)
    roles = panel_roles(skirt)
    previous = None
    for drop, lift, role in intervals(cut, skirt.length):
        t = drop / skirt.length
        row = skirt.ring(drop)
        row[:, 1] += height * fade(.24, 1, t)
        if cut.trim == "box":
            lift += .011 * np.tanh(3 * np.cos(cut.folds * angle)) * fade(.18, .86, t)
        elif cut.trim == "gore":
            lift += .024 * np.maximum(0, np.cos((cut.folds // 2) * angle)) * fade(.38, 1, t)
        elif cut.trim in ("tiers", "flounce"):
            lift *= 1 + .38 * np.sin(angle * cut.folds + 6 * t)
        row[:, :3] += np.asarray(lift)[..., None] * radial
        settle(model, cut, row)
        current = shell.add(row)
        if previous is None:
            shell.sew(waist, current[::-1])
        elif roles is not None and role == CLOTH and drop > .10:
            shell.panel(strip(previous, current), np.repeat(roles, 2)[:, None])
        else:
            shell.band(previous, current, role)
        previous = current
    hemline(shell, previous)
    if cut.trim == "fringe":
        fringe(shell, skirt, row, radial)
