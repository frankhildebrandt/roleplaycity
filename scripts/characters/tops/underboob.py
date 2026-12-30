"""Bake the Underboob / Cutout tops collection (cuts 230-244) for both adult rigs."""

import argparse
from pathlib import Path
import sys
from typing import NamedTuple

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from complexion import fade
from dresses.details import line, placket
from dresses.shell import loops, unit
from gltf import normals
from layers_mesh import Model, relax
from layers_trim import Facing
from source import OUTPUT
from tops import collars, edges, halters, hardware, sewing, tailor, waists
from underwear.block import Block
from underwear.bras import scoop
from underwear.build import pack
from underwear.finish import skin
from underwear.panels import BAND, CLOTH, LACE, SKIN, STITCH
from underwear.waist import Pattern

ASIDE = -5


class Cut(NamedTuple):
    """Pattern parameters in millimetres from the shoulder, sleeve in arm segments (0..2)."""

    style: str
    drop: int
    front: int
    back: int
    inside: int
    outside: int
    sleeve: float
    ease: int
    binding: int
    hem: int


CUTS = {
    # 1. Super-cropped fitted long-sleeve underboob top (Ref 1)
    230: Cut("ub_longsleeve", 138, 18, 8, 78, 0, 1.85, 7, 10, 9),
    # 2. Cropped open/buttoned collared shirt with wide cuffs & curved underboob hem (Ref 2)
    231: Cut("ub_shirt", 144, 108, -4, 76, 0, 1.88, 12, 8, 9),
    # 3. Super-cropped tank with asymmetric/scalloped arched underboob hem (Ref 3)
    232: Cut("ub_scallop", 138, 34, 24, 88, 134, 0, 7, 10, 9),
    # 4. Halter triangle top with wide horizontal underboob cutout window & ribbed waistband (Ref 4)
    233: Cut("ub_window_halter", 262, 102, 138, 66, 94, 0, 7, 10, 26),
    # 5. Racerback tank with front horizontal ladder/slit cutouts down the center (Ref 5)
    234: Cut("ub_ladder", 342, 34, 14, 82, 144, 0, 7, 10, 12),
    # 6. 3/4-sleeve raglan super-cropped underboob top (Ref 6)
    235: Cut("ub_raglan", 136, 20, 10, 82, 0, 1.22, 7, 10, 9),
    # 7. Short/cap-sleeve deep wide scoop-neck super-cropped underboob tee (Ref 7)
    236: Cut("ub_scoop_tee", 138, 90, 22, 106, 0, 0.34, 7, 13, 9),
    # 8. Sporty racerback/halter underboob crop top (Ref 9)
    237: Cut("ub_racer", 138, 48, 14, 80, 140, 0, 7, 11, 10),
    # 9. Loose free-hanging cropped long-sleeve sweatshirt with underboob hem (Ref 10)
    238: Cut("ub_sweatshirt", 148, 18, 8, 80, 0, 1.84, 24, 15, 13),
    # 10. High choker-collar halter underboob crop top with O-ring at neckband (Ref 11)
    239: Cut("ub_collar_ring", 136, -38, 124, 58, 88, 0, 7, 22, 9),
    # 11. Cross-wrap long-sleeve underboob top
    240: Cut("ub_wrap", 142, 94, 22, 88, 0, 1.78, 8, 11, 9),
    # 12. One-shoulder asymmetric super-cropped underboob top
    241: Cut("ub_one_shoulder", 138, 48, 66, 86, 146, 0, 7, 10, 9),
    # 13. Off-shoulder Carmen underboob crop with 3/4 sleeves
    242: Cut("ub_carmen", 138, 62, 54, 0, 0, 1.18, 8, 15, 10),
    # 14. Sleeveless center-laced underboob crop with metal eyelets
    243: Cut("ub_laced", 142, 52, 48, 92, 138, 0, 7, 10, 9),
    # 15. High-neck sleeveless underboob window top with lower underbust band
    244: Cut("ub_band_window", 204, 6, 20, 74, 136, 0, 7, 11, 15),
}


def refine_front(piece, x_max, y_low, y_high, step=8):
    """Split coarse front torso triangles before cutting tight windows or ladder slits."""
    v, patch = piece.values, -4
    box = np.maximum.reduce((abs(v["x"]) - x_max, y_low - v["y"], v["y"] - y_high)) + 300 * v["back"]
    piece.cut(box, patch)
    for offset in np.arange(-x_max, x_max + 1, step):
        piece.cut(piece.values["x"] - offset, patch, patch)
    for offset in np.arange(y_low, y_high + 1, step):
        piece.cut(piece.values["y"] - offset, patch, patch)
    piece.material[piece.material == patch] = CLOTH


def openings(cut, x, y, back):
    """Draft neck and armhole signed distances for each underboob top."""
    side, style = abs(x), cut.style
    if style in ("ub_window_halter", "ub_collar_ring"):
        hcut = cut._replace(style="halter_v" if style == "ub_window_halter" else "halter_high")
        neck, arm = halters.halter(hcut, x, y, back)
        if style == "ub_collar_ring":
            # Pull the choker band snugly around the throat.
            front = scoop(side, y, 56, 36, 24)
            rear = scoop(side, y, 56, 56, 22)
            neck = front + back * (rear - front)
        return neck, arm

    if style == "ub_carmen":
        level = -cut.front + (cut.front - cut.back) * back + 24 * fade(0, 165, side)
        return level - y, 179 - side

    if style == "ub_one_shoulder":
        front = np.maximum(x - cut.inside, np.maximum(-112, 0.56 * x - cut.front) - y)
        rear = np.maximum(x - cut.inside, np.maximum(-112, 0.52 * x - cut.back) - y)
        outer = np.where(x > 0, cut.outside + (182 - cut.outside) * np.clip((26 - y) / 165, 0, 1) ** 1.6, 179)
        return front + back * (rear - front), outer - side

    radius = 66
    front = scoop(side, y, cut.inside, -cut.front, radius)
    rear = scoop(side, y, cut.inside, -cut.back, 52)
    if style == "ub_shirt":
        vee = (1.72 * side - cut.front - y) / np.hypot(1.72, 1)
        front = np.maximum(vee, side - cut.inside)
    elif style == "ub_wrap":
        vee = (1.05 * abs(x + 12) - cut.front - y) / np.hypot(1.05, 1)
        front = np.maximum(vee, side - cut.inside)
    elif style == "ub_scoop_tee":
        front = scoop(side, y, cut.inside, -cut.front, 88)
    elif style == "ub_racer":
        front = scoop(side, y, cut.inside, -cut.front, 52)
        rear = scoop(side, y, cut.inside * fade(-28, 56, y), -cut.back, 24)
    elif style == "ub_ladder":
        rear = scoop(side, y, cut.inside * fade(-28, 56, y), -cut.back, 24)
    elif style == "ub_band_window":
        front = scoop(side, y, cut.inside, -cut.front, 42)
        rear = scoop(side, y, cut.inside, -cut.back, 38)

    outer = cut.outside
    if style in ("ub_racer", "ub_ladder"):
        outer = outer - back * 68 * fade(46, -42, y)
    descent = np.clip((26 - y) / 172, 0, 1)
    arm = (outer + (183 - outer) * descent ** 1.7 - side) if cut.outside else (179 - side)
    return front + back * (rear - front), arm


def hemline(cut, x, y, back):
    """Shape each underboob hem without ever clipping long sleeves in the bind pose."""
    side, style = abs(x), cut.style
    drop = cut.drop
    if style == "ub_shirt":
        # Open collared shirt arches high over the underboob & sides, dipping gently at center placket.
        front = drop + 22 * np.exp(-(side / 42) ** 2) - 18 * fade(40, 130, side)
        rear = drop + 38
        dist = y + front + back * (rear - front)
    elif style == "ub_scallop":
        # Asymmetric / scalloped underboob hem: dips lower on the wearer's right, arches across bust.
        asym = 46 * fade(-40, 145, -x) * (1 - back)
        arch = -10 * np.exp(-((side - 76) / 48) ** 2) * (1 - back)
        scallop = 4.5 * np.cos(0.11 * x) * (1 - back)
        dist = y + drop + asym + arch + scallop + 28 * back
    elif style == "ub_collar_ring":
        # Arched underboob hem: highest over the lower bust, curving down at the sides & back.
        arch = -10 * np.exp(-(side / 68) ** 2) + 32 * fade(95, 165, side)
        dist = y + drop + arch * (1 - back) + 42 * back
    elif style in ("ub_longsleeve", "ub_raglan", "ub_scoop_tee", "ub_racer", "ub_one_shoulder", "ub_carmen"):
        # Clean underboob crop: gently arches across front bust, sits lower in back.
        arch = -6 * np.exp(-((side - 75) / 52) ** 2)
        dist = y + drop + arch * (1 - back) + 26 * back
    elif style == "ub_sweatshirt":
        # Loose boxy sweatshirt: level across front underboob, slightly longer at sides/back.
        dist = y + drop + 24 * back
    elif style == "ub_wrap":
        dist = y + drop - 6 * np.exp(-((side - 75) / 50) ** 2) * (1 - back) + 28 * back
    elif style == "ub_laced":
        dist = y + drop + 14 * np.exp(-(side / 45) ** 2) * (1 - back) + 26 * back
    elif style == "ub_ladder":
        # Curved tank hem dipping slightly at center front like Ref 5.
        dist = y + drop + 22 * np.exp(-(side / 95) ** 2) * (1 - back) - 18 * back
    else:
        dist = y + drop
    return np.maximum(dist, side - 227)


def shape_piece(piece, block, cut):
    """Apply garment ease; give the loose sweatshirt a boxy free-hanging shell off the bust."""
    tailor.hip_weights(piece, block)
    v = piece.values
    points = piece.points
    x, y, z = points.T
    armhole = np.hypot(abs(x) - block.width, y - block.shoulder + 0.098)
    ease = 5 + (cut.ease - 5) * fade(0.045, 0.125, armhole)
    outward = relax(v["normal"], piece.faces, 5)
    outward[:, 0] *= fade(0, 0.045, abs(x))

    if cut.style == "ub_sweatshirt":
        # Free-hanging boxy sweatshirt: stands off the lower bust & ribs instead of clinging.
        drop_hang = fade(-60, -168, v["y"]) * fade(215, 145, abs(v["x"]))
        ease = ease + 14 * drop_hang
        # Soft sleeve volume & gentle folds on the boxy torso.
        angle = np.arctan2(x, -z - 0.035)
        wave = 2.5 * np.cos(7 * angle) * drop_hang
        ease = ease + wave
        v["outer"] = points + 0.001 * ease[:, None] * outward
        # Push front lower hem gently forward (-Z) so it hangs straight down off the bust apex.
        front = fade(-0.040, -0.115, z) * fade(-115, -168, v["y"]) * fade(175, 95, abs(v["x"]))
        v["outer"][:, 2] -= 0.014 * front
    elif cut.style == "ub_shirt":
        # Wide flared cuffs on the cropped collared shirt (Ref 2).
        arms = [i for i, name in enumerate(block.model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
        v["sleeve"] = v["weights"][:, arms].sum(axis=1)
        flare = fade(115, 0, v["arm"]) * fade(175, 240, abs(v["x"])) * fade(0.25, 0.85, v["sleeve"])
        ease = ease + 26 * flare
        v["outer"] = points + 0.001 * ease[:, None] * outward
    else:
        v["outer"] = points + 0.001 * ease[:, None] * outward


def cutouts(piece, cut):
    """Cut interior underboob windows and ladder slits cleanly with refined front geometry."""
    style = cut.style
    if style == "ub_window_halter":
        # Ref 4: Wide horizontal arched underboob window above the ribbed waistband.
        refine_front(piece, 138, -200, -108, step=8)
        v = piece.values
        x, y, back = abs(v["x"]), v["y"], v["back"]
        # Top edge arches gently upward at center; bottom edge is level above the waistband.
        top_edge = -122 - 22 * (x / 118) ** 2
        bot_edge = -188
        side_edge = 114
        # Smooth rounded rectangle / arched eye window.
        dx = np.maximum(0, x - (side_edge - 18))
        dy_top = np.maximum(0, y - (top_edge - 16))
        dy_bot = np.maximum(0, (bot_edge + 14) - y)
        inside = np.minimum(top_edge - y, np.minimum(y - bot_edge, side_edge - x))
        corner = 14 - np.hypot(dx, np.maximum(dy_top, dy_bot))
        window = np.where((dx > 0) & ((dy_top > 0) | (dy_bot > 0)), corner, inside)
        v["window"] = -window + 350 * back
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 8, BAND)
    elif style == "ub_band_window":
        # Sleek horizontal underboob window above a narrow underbust band.
        refine_front(piece, 135, -190, -114, step=8)
        v = piece.values
        x, y, back = abs(v["x"]), v["y"], v["back"]
        top_edge = -124 - 14 * (x / 116) ** 2
        bot_edge = -178
        inside = np.minimum.reduce((top_edge - y, y - bot_edge, 112 - x))
        v["window"] = -inside + 350 * back
        piece.cut(v["window"], SKIN)
        piece.binding(v["window"], 7, BAND)
    elif style == "ub_ladder":
        # Ref 5: Inverted-V triangle down the center front bridged by horizontal ladder straps.
        refine_front(piece, 128, -335, -45, step=7)
        v = piece.values
        # Triangle widens smoothly from y=-55 (half-width 14mm) down to y=-315 (half-width 106mm).
        half = np.interp(v["y"], [-325, -55], [108, 14])
        tri = np.maximum.reduce((abs(v["x"]) - half, -322 - v["y"], v["y"] + 54)) + 350 * v["back"]
        v["slit"] = tri
        # Set outside triangle aside, cut horizontal ladder bars inside, turn gaps into SKIN.
        piece.cut(-v["slit"], ASIDE)
        # Horizontal straps every 26mm, each 8mm tall.
        for level in np.arange(-306, -54, 26):
            piece.seam(piece.values["y"] - level, 8, BAND)
        piece.material[piece.material == CLOTH] = SKIN
        piece.material[piece.material == ASIDE] = CLOTH
        piece.binding(piece.values["slit"], 8, BAND)


def bands(piece, cut):
    """Apply clean bindings, raglan seams, waistbands and ribbing."""
    v, style = piece.values, cut.style
    piece.binding(v["neck"], cut.binding, BAND)
    hem_role = LACE if style == "ub_scallop" else BAND
    piece.binding(v["hem"], cut.hem, hem_role)

    cuff = {
        "ub_longsleeve": 16, "ub_shirt": 54, "ub_raglan": 18,
        "ub_scoop_tee": 14, "ub_sweatshirt": 28, "ub_wrap": 18, "ub_carmen": 18,
    }.get(style, 8)
    if cut.sleeve:
        torso = np.minimum(-v["y"] - 255, 260 - abs(v["x"]))
        v["arm"] = np.maximum(v["arm"], torso)
    piece.binding(v["arm"], cuff, BAND if style in ("ub_shirt", "ub_sweatshirt", "ub_raglan") else STITCH)

    if style == "ub_raglan":
        # Raglan shoulder seam lines (Ref 6).
        piece.seam(abs(v["x"]) - 94 + 0.62 * v["y"], 5, STITCH)
    elif style == "ub_window_halter":
        # Ribbed waistband seams below the horizontal window (Ref 4).
        for level in (-214, -234, -252):
            piece.seam(v["y"] - level, 3, STITCH)
    elif style == "ub_shirt":
        # Vertical princess dart seams & cuff topstitch (Ref 2).
        piece.seam(abs(v["x"]) - 72, 3, STITCH)
        piece.seam(v["arm"] - cuff - 6, 4, STITCH)
    elif style == "ub_sweatshirt":
        piece.seam(v["neck"] - cut.binding - 5, 4, STITCH)
        piece.seam(v["hem"] - cut.hem - 5, 4, STITCH)
    elif style == "ub_collar_ring":
        piece.seam(v["neck"] - cut.binding - 4, 4, STITCH)
    elif style == "ub_racer":
        piece.seam(v["hem"] - cut.hem - 5, 4, STITCH)


def draft(block, cut):
    """Build the top pattern block, apply ease, cut openings, hem and interior cutouts."""
    above = block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115
    piece = block.piece(above)
    x, y, z = piece.points.T
    x = x * 175 / block.width
    y = (y - block.shoulder) * 1000
    back = fade(-0.055, 0.008, z)
    neck, arm = openings(cut, x, y, back)
    if cut.sleeve:
        sleeve = tailor.cuff(piece.points, block.model.joints, cut.sleeve)
        sleeve = np.maximum(sleeve, 190 - abs(x))
        arm = sleeve
    else:
        arm = np.maximum(arm, np.minimum(-y - 168, 214 - abs(x)))
    hem = hemline(cut, x, y, back)
    v = piece.values
    v.update(x=x, y=y, back=back, neck=neck, arm=arm, hem=hem)
    shape_piece(piece, block, cut)
    tailor.waist(piece, block.hip)
    for edge in ("hem", "arm", "neck"):
        piece.cut(v[edge], SKIN)
    cutouts(piece, cut)
    bands(piece, cut)
    return piece


def fit_and_sew(piece, model, cut):
    """Pull tight bindings to the skin while keeping the loose sweatshirt hem and flared cuffs free."""
    v = piece.values
    thickness = 0.0018 if cut.style == "ub_sweatshirt" else 0.0012
    neck = fade(55, 5, v["neck"]) * fade(-265, -212, v["y"])
    arm = fade(48, 8, v["arm"])
    if cut.style == "ub_shirt":
        # Leave flared cuffs open on the shirt.
        arm *= 1 - fade(180, 218, abs(v["x"])) * fade(0.20, 0.84, v["sleeve"])
    arm *= np.maximum(fade(-250, -190, v["y"]), fade(210, 250, abs(v["x"])))
    bind = np.maximum(arm, neck)
    if cut.style != "ub_sweatshirt":
        hem = fade(50, 4, v["hem"]) * fade(245, 196, abs(v["x"]))
        bind = np.maximum(bind, hem)
    room = 0.003 * fade(320, 250, abs(v["x"]))
    offset = v["outer"] - piece.points
    excess = np.maximum(0, np.linalg.norm(offset, axis=1) - room - thickness)
    v["outer"] -= (bind * excess)[:, None] * unit(offset)
    v["clothNormal"] = normals(v["outer"], piece.faces)

    shell = sewing.surface(piece, model)
    band_verts = np.unique(piece.faces[piece.material == BAND])
    overlap = []
    for rim in loops(shell.faces[0]):
        fields = [f for f in ("neck", "arm", "hem", "window", "slit") if f in v]
        edge = min(fields, key=lambda field: np.median(abs(v[field][rim])))
        role = BAND if np.isin(rim, band_verts).mean() > 0.5 else STITCH
        if edge == "hem" and cut.style == "ub_sweatshirt":
            # Free-hanging sweatshirt hem with inward facing/lining!
            edges.open_rim(shell, piece, rim, thickness, role, lining=role, tilt=edges.hem_tilt(piece, rim))
            overlap.append(np.maximum(v["hem"] - 42, abs(v["x"]) - 220))
            continue
        if edge == "arm" and cut.style == "ub_shirt" and np.median(v["sleeve"][rim]) > 0.5:
            edges.open_rim(shell, piece, rim, thickness, role, lining=role)
            side = np.sign(v["x"][rim].mean())
            overlap.append(np.maximum.reduce((v["arm"] - 56, 100 * (0.28 - v["sleeve"]), -side * v["x"])))
            continue
        inside = shell.rows[0][rim]
        inside[:, :3] = piece.points[rim]
        shell.band(shell.add(inside), rim, role)
    if overlap:
        shell.underlap = np.minimum.reduce(overlap)
    return shell


def decorate(shell, block, cut, piece):
    """Attach collars, nape halter ties, O-rings, buttons and lacing."""
    style, y = cut.style, block.shoulder
    front = Facing(shell)
    if style in ("ub_window_halter", "ub_collar_ring"):
        # Every halter gets a real tied bow at the nape (never a flat bar).
        halters.nape(shell, piece, y)
    if style == "ub_collar_ring":
        # Ref 11: Front choker strap tab + metal O-ring at the neckband.
        front.tape(line([0, y + 0.036], [0, y + 0.010], 6), 0.016, BAND, 0.007)
        hardware.eyelet(front, 0, y + 0.005, radius=0.015, lift=0.009)
        front.button(0, y + 0.028, 0.004, 0.009)
    elif style == "ub_shirt":
        # Ref 2: Folded shirt collar + center placket + small shirt buttons.
        collars.collar(shell, y, "shirt")
        placket(front, y - 0.110, y - 0.158, 2)
        for x_off, depth in ((0.044, 0.062), (0.022, 0.092)):
            front.button(-x_off, y - depth, 0.005, 0.007)
    elif style == "ub_wrap":
        # Overlapping cross-wrap front fold.
        t = np.linspace(0, 1, 16)
        edge = np.column_stack((0.002 + 0.064 * t, y - 0.102 - 0.026 * t))
        fold = edge - np.column_stack((0.010 + 0.012 * np.sin(t * np.pi), 0.008 * (1 - t)))
        front.patch(fold, edge, CLOTH, 0.005, 4)
        front.tape(edge, 0.010, BAND, 0.008)
    elif style == "ub_laced":
        # Center-front eyelet lacing down to the underboob hem.
        levels = y - np.linspace(0.064, 0.130, 4)
        for side in (-1, 1):
            x_pos = side * 0.022
            front.tape(line([x_pos, levels[0] + 0.006], [x_pos, levels[-1] - 0.006], 14), 0.012, STITCH)
            for lv in levels:
                hardware.eyelet(front, x_pos, lv, radius=0.0045, lift=0.006)
            for i, (start, end) in enumerate(zip(levels, levels[1:])):
                a = x_pos * (-1) ** i
                front.tape(line([a, start], [-a, end], 5), 0.0045, BAND, 0.010 + side * 0.0012)


def bake(body, height, output):
    """Bake all Underboob tops (230-244) and their matching exposed skin + waist variants."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    pattern = Pattern(block)
    for index, cut in CUTS.items():
        piece = draft(block, cut)
        shell = fit_and_sew(piece, model, cut)
        decorate(shell, block, cut, piece)
        sewing.garment(model, f"top{index}", shell, piece, flat_trim=True)
        skin(piece, model, f"topTrim{index}")
        waists.variants(piece, block, pattern, index)
    pack(model.library)
    path = output / f"tops-underboob-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} tops, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, options.output)
    bake("female", 1.70, options.output)
