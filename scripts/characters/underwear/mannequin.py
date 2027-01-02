"""Fit the tattoo atlas to a smooth, untextured dress form for surface 17."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import boundary, relax
from source import shape_bust, target
from underwear.block import Block
from underwear.finish import fit_back, skin, targets, unit
from underwear.panels import CLOTH, Panels


def round_front(piece, block, rows):
    """Use a single convex arc across the front, moving it uniformly for each body morph."""
    x, y, z = piece.points[rows].T
    y = y - block.shoulder + 0.130
    centre = (abs(x) < 0.035) & (abs(y) < 0.025) & (z < -0.110)
    blend = fade(0.145, 0.097, abs(x)) * fade(0.097, 0.050, abs(y)) * fade(-0.082, -0.127, z)
    curve = 1.4
    depth = np.median(z[centre]) + curve * (x*x + y*y)
    piece.points[rows, 2] += blend * (depth - z)
    normal = piece.values["normal"]
    arc = unit(np.column_stack((2 * curve * x, 2 * curve * y, -np.ones_like(x))))
    normal[rows] += blend[:, None] * (arc - normal[rows])
    for key in block.model.deltas:
        delta = piece.values[key][rows, 2]
        piece.values[key][rows, 2] += blend * (np.median(delta[centre]) - delta)


def shell(block):
    """Keep the original tattoo triangles but take every interior sample from the fitted helper."""
    model = block.model
    upper = model.points[model.faces, 1].mean(axis=1) > block.hip + 0.150
    patch = model.body.triangles[block.covered & upper]
    original = block.torso & block.original
    helper = block.faces[block.torso & ~original]
    faces = patch[:, :, 0]
    rim = boundary(faces)
    assert set(map(tuple, rim)) == set(map(tuple, boundary(helper)))

    combined = np.vstack((block.faces[original], faces))
    uv = np.vstack((block.uv[original], model.body.uv[patch[:, :, 1]]))
    piece = Panels(combined, uv, block.values)
    inside = np.setdiff1d(faces, rim)
    rows = np.searchsorted(np.unique(combined), inside)
    support = np.unique(helper)
    guide = relax(model.points, faces, 4, inside)
    offset = guide[inside, None] - block.values["points"][support]
    kernel = np.exp(-np.sum(offset**2, axis=2) / 0.025**2)
    kernel /= kernel.sum(axis=1, keepdims=True)
    for key, data in piece.values.items():
        data[rows] = kernel @ block.values[key][support]
        piece.values[key] = relax(data, piece.faces, 4, rows)
    round_front(piece, block, rows)
    return piece


def export(block):
    """Only the runtime tattoo mask may supply a texture. The GLB has a solid neutral material."""
    model = block.model
    piece = shell(block)
    fit_back(piece, block)
    uv, indices = np.unique(piece.uv.reshape(-1, 2), axis=0, return_inverse=True)
    corners = np.stack((piece.faces, indices.reshape(-1, 3)), axis=2)
    mesh = SimpleNamespace(uv=uv, triangles=corners, normals=unit(piece.values["normal"]))
    model.library.part("torso17", mesh, piece.points, piece.values["weights"], "",
                       targets=targets(piece, model), visible=False)
    doc = model.library.document
    doc["images"].pop()
    doc["textures"].pop()
    pbr = doc["materials"][-1]["pbrMetallicRoughness"]
    del pbr["baseColorTexture"]
    pbr["baseColorFactor"] = [1, 1, 1, 1]


def female_breast_deltas(model, inside, rows, total, falloff, base_points):
    """Build anatomical teardrop, lift and spacing morphs for the bare female torso."""
    count = len(model.source)
    mask = (1.0 - falloff)[:, None]

    def mix(specs):
        delta = np.zeros_like(model.points)
        for name, weight in specs:
            delta += weight * target(name, count) * model.scale
        return delta

    small_delta = mix((
        ("breast/female-young-averagemuscle-averageweight-mincup-averagefirmness", 0.85),
    ))
    large_delta = mix((
        ("breast/female-young-averagemuscle-averageweight-maxcup-averagefirmness", 0.42),
        ("breast/female-young-averagemuscle-averageweight-maxcup-minfirmness", 0.10),
        ("breast/breast-dist-decr", 0.15),
        ("breast/breast-point-decr", 0.18),
        ("breast/nipple-point-decr", 0.15),
    ))
    full_delta = mix((
        ("breast/female-young-averagemuscle-averageweight-maxcup-averagefirmness", 0.62),
        ("breast/female-young-averagemuscle-averageweight-maxcup-minfirmness", 0.20),
        ("breast/breast-dist-decr", 0.20),
        ("breast/breast-point-decr", 0.24),
        ("breast/nipple-point-decr", 0.20),
    ))
    # Lifting a large bare teardrop restores firmness and raises the lower pole gently.
    lift_delta = mix((
        ("breast/female-young-averagemuscle-averageweight-maxcup-minfirmness", -0.10),
        ("breast/female-young-averagemuscle-averageweight-averagecup-maxfirmness", 0.55),
        ("breast/breast-volume-vert-down", -0.15),
    ))
    close_delta = mix((("breast/breast-dist-decr", 0.60),))
    wide_delta = mix((("breast/breast-dist-incr", 0.55),))

    # Smoothly cap inward X movement against the widest full bust so left/right sides never cross x=0.
    full_world = base_points + full_delta
    sign = np.sign(base_points[:, 0])
    inward = -sign * close_delta[:, 0]
    room = np.maximum(0.0, np.abs(full_world[:, 0]) - 0.0025)
    capped = np.where(
        inward > 0,
        np.where(room > 1e-6, 0.72 * room * np.tanh(inward / (0.72 * np.maximum(room, 1e-6))), 0.0),
        inward,
    )
    close_delta[:, 0] = -sign * capped

    def pack(delta):
        out = np.zeros((total, 3))
        out[rows] = mask * delta[inside]
        return out

    return {
        "bustSmall": pack(small_delta),
        "bustLarge": pack(large_delta),
        "bustFull": pack(full_delta - large_delta),
        "bustLift": pack(lift_delta),
        "bustClose": pack(close_delta),
        "bustWide": pack(wide_delta),
    }


def refine_chest(piece, interior_rows):
    """Watertight tangent-plane 1-to-4 subdivision on the interior female chest, with 1-to-2/3 transition fans."""
    faces = piece.faces
    uvs = piece.uv
    interior = np.zeros(len(piece.points), dtype=bool)
    interior[interior_rows] = True
    x, y, z = piece.points.T
    chest_vert = interior & (y > 1.08) & (y < 1.36) & (z < -0.065) & (np.abs(x) < 0.175)
    chosen = chest_vert[faces].all(axis=1)
    if not chosen.any():
        return

    # Collect all undirected edges of chosen triangles.
    cf = faces[chosen]
    c_edges = np.stack((cf, np.roll(cf, -1, axis=1)), axis=-1).reshape(-1, 2)
    pairs, counts = np.unique(np.sort(c_edges, axis=1), axis=0, return_counts=True)
    start = len(piece.points)
    edge_id = {(int(a), int(b)): start + i for i, (a, b) in enumerate(pairs)}
    is_inner = counts == 2

    def curved_midpoints(pts):
        n = normals(pts, faces)
        a, b = pairs.T
        d = pts[b] - pts[a]
        proj_a = n[a] * (n[a] * d).sum(axis=1, keepdims=True)
        proj_b = n[b] * (n[b] * d).sum(axis=1, keepdims=True)
        mids = 0.5 * (pts[a] + pts[b])
        mids += 0.125 * (proj_b - proj_a) * is_inner[:, None]
        return mids

    base_pts = piece.points
    base_mids = curved_midpoints(base_pts)
    sculpt_keys = {"bustSmall", "bustLarge", "bustFull", "bustLift", "bustClose", "bustWide"}
    new_values = {}
    for key, data in piece.values.items():
        if key == "points":
            new_values[key] = np.vstack((data, base_mids))
        elif key in sculpt_keys:
            # Curve the target shape along its own tangent planes so large teardrops stay smooth.
            if key in ("bustFull", "bustLift"):
                ref_pts = base_pts + piece.values["bustLarge"]
                ref_mids = curved_midpoints(ref_pts)
                mids = curved_midpoints(ref_pts + data) - ref_mids
            else:
                mids = curved_midpoints(base_pts + data) - base_mids
            new_values[key] = np.vstack((data, mids))
        else:
            new_values[key] = np.vstack((data, data[pairs].mean(axis=1)))

    # Rebuild faces and UVs: 1-to-4 inside chosen, 1-to-2/3 on transition neighbours, unchanged elsewhere.
    out_faces, out_uv, out_mat = [], [], []
    for fi, (tri, tri_uv, mat) in enumerate(zip(faces, uvs, piece.material)):
        a, b, c = int(tri[0]), int(tri[1]), int(tri[2])
        ua, ub, uc = tri_uv
        m_ab = edge_id.get((a, b) if a < b else (b, a))
        m_bc = edge_id.get((b, c) if b < c else (c, b))
        m_ca = edge_id.get((c, a) if c < a else (a, c))
        splits = (m_ab is not None) + (m_bc is not None) + (m_ca is not None)
        if splits == 0:
            out_faces.append((a, b, c))
            out_uv.append((ua, ub, uc))
            out_mat.append(mat)
        elif splits == 3:
            uab, ubc, uca = 0.5 * (ua + ub), 0.5 * (ub + uc), 0.5 * (uc + ua)
            out_faces.extend(((a, m_ab, m_ca), (m_ab, b, m_bc), (m_ca, m_bc, c), (m_ab, m_bc, m_ca)))
            out_uv.extend(((ua, uab, uca), (uab, ub, ubc), (uca, ubc, uc), (uab, ubc, uca)))
            out_mat.extend((mat, mat, mat, mat))
        elif splits == 1:
            # Rotate so the single split edge is (v0, v1) with midpoint m.
            if m_ab is not None:
                v0, v1, v2, u0, u1, u2, m = a, b, c, ua, ub, uc, m_ab
            elif m_bc is not None:
                v0, v1, v2, u0, u1, u2, m = b, c, a, ub, uc, ua, m_bc
            else:
                v0, v1, v2, u0, u1, u2, m = c, a, b, uc, ua, ub, m_ca
            um = 0.5 * (u0 + u1)
            out_faces.extend(((v0, m, v2), (m, v1, v2)))
            out_uv.extend(((u0, um, u2), (um, u1, u2)))
            out_mat.extend((mat, mat))
        else:
            # Rotate so the unsplit edge is (v1, v2), with splits on (v0, v1)=m01 and (v2, v0)=m20.
            if m_bc is None:
                v0, v1, v2, u0, u1, u2, m01, m20 = a, b, c, ua, ub, uc, m_ab, m_ca
            elif m_ca is None:
                v0, v1, v2, u0, u1, u2, m01, m20 = b, c, a, ub, uc, ua, m_bc, m_ab
            else:
                v0, v1, v2, u0, u1, u2, m01, m20 = c, a, b, uc, ua, ub, m_ca, m_bc
            u01, u20 = 0.5 * (u0 + u1), 0.5 * (u2 + u0)
            out_faces.extend(((v0, m01, m20), (m01, v1, v2), (m01, v2, m20)))
            out_uv.extend(((u0, u01, u20), (u01, u1, u2), (u01, u2, u20)))
            out_mat.extend((mat, mat, mat))

    piece.faces = np.asarray(out_faces, dtype=faces.dtype)
    piece.uv = np.asarray(out_uv, dtype=uvs.dtype)
    piece.material = np.asarray(out_mat, dtype=piece.material.dtype)
    piece.values = new_values
    piece.values["weights"] /= piece.values["weights"].sum(axis=1, keepdims=True)
    # Keep the shared arm, neck and waist normals at the edge of the refined patch.
    rim = np.unique(boundary(piece.faces))
    smooth = normals(piece.points, piece.faces)
    smooth[rim] = piece.values["normal"][rim]
    piece.values["normal"] = smooth


def natural_torso(block, *, refine=True):
    """Share the original chest contours, morphs and boundary blends between skin and fitted cloth."""
    model = block.model
    upper = model.points[model.faces, 1].mean(axis=1) > block.hip + 0.150
    patch = model.body.triangles[block.covered & upper]
    original = block.torso & block.original
    faces = patch[:, :, 0]
    rim = np.unique(boundary(faces))
    combined = np.vstack((block.faces[original], faces))
    uv = np.vstack((block.uv[original], model.body.uv[patch[:, :, 1]]))
    piece = Panels(combined, uv, block.values)
    inside = np.setdiff1d(faces, rim)
    rows = np.searchsorted(np.unique(combined), inside)

    # Start from the natural MakeHuman body, softly refined for a natural female breast contour.
    points = model.points.copy()
    if model.gender == "female":
        shape_bust(points, model.scale, inside)

    # Blend from the tailored seam at the rim to the natural body over 45 mm.
    offset = model.points[inside, None] - model.points[rim]
    distances = np.linalg.norm(offset, axis=2)
    falloff = fade(0.045, 0.0, distances.min(axis=1))
    kernel = np.exp(-(distances / 0.014)**2)
    kernel /= kernel.sum(axis=1, keepdims=True)
    natural = dict(points=points, weights=model.weights, **model.deltas)
    for key, base in natural.items():
        seam = block.values[key][rim] - base[rim]
        piece.values[key][rows] = base[inside] + falloff[:, None] * (kernel @ seam)
    piece.values["weights"][rows] /= piece.values["weights"][rows].sum(axis=1, keepdims=True)

    if model.gender == "male":
        # Add subtle 3D nipple and areola relief on the flat male chest pole.
        smooth = normals(piece.points, piece.faces)
        for side in (-1.0, 1.0):
            apex = np.array([side * 0.09899, 1.3264, -0.14835])
            radial = np.linalg.norm(piece.points[rows] - apex, axis=1)
            relief = 0.0018 * np.exp(-(radial / 0.0045)**2) + 0.0005 * np.exp(-(radial / 0.011)**2)
            piece.points[rows] += relief[:, None] * smooth[rows]
    else:
        piece.values.update(female_breast_deltas(model, inside, rows, len(piece.points), falloff, points))
        if refine:
            refine_chest(piece, rows[falloff == 0])
    if model.gender == "male" or not refine:
        piece.values["normal"][rows] = normals(piece.points, piece.faces)[rows]
    return piece, np.unique(combined)


def export_bare(block):
    piece, _ = natural_torso(block)
    fit_back(piece, block)
    skin(piece, block.model, "torsoBare", CLOTH)


BUST_TARGETS = ("bustSmall", "bustLarge", "bustFull", "bustLift")


def shirt_block(model):
    """Keep shirts and undershirts on the same bust morphs as the cups beneath them."""
    block = Block(model)
    fit_cups(block, drape=True)
    return block


def fit_cups(block, *, drape=False):
    """Transfer the natural chest motion to the smooth cup block without disturbing seams or padding."""
    if block.model.gender != "female":
        return
    skin, _ = natural_torso(block, refine=False)
    points = block.values["points"]
    ids = np.unique(block.faces[block.torso & ~block.original])
    ids = ids[(points[ids, 2] < -0.035) & (points[ids, 1] > block.shoulder - 0.30)]
    distance = points[ids, None] - skin.points
    kernel = np.exp(-np.sum(distance**2, axis=2) / 0.018**2)
    kernel /= kernel.sum(axis=1, keepdims=True)
    if drape:
        # Continue the fabric below the cup instead of folding it back into the chest.
        below = fade(0.115, 0.175, block.shoulder - points[ids, 1])[:, None]
        above = np.exp(-np.sum((distance + [0, 0.034, 0])**2, axis=2) / 0.026**2)
        above /= above.sum(axis=1, keepdims=True)
    for name in BUST_TARGETS:
        delta = np.zeros_like(points)
        delta[ids] = kernel @ skin.values[name]
        if drape and name in ("bustLarge", "bustFull"):
            fall = above @ skin.values[name][:, 1:]
            delta[ids, 1:] += below * np.minimum(0, fall - delta[ids, 1:])
        delta[np.max(abs(delta), axis=1) < 0.00006] = 0
        block.values[name] = delta


def fit_torso(block):
    """Replace the tights helper above the waist while retaining the shared sleeve and waistband loops."""
    if block.model.gender != "female":
        return
    piece, ids = natural_torso(block, refine=False)
    keep = ~block.torso
    block.faces = np.vstack((block.faces[keep], ids[piece.faces]))
    block.uv = np.vstack((block.uv[keep], piece.uv))
    block.legs = np.append(block.legs[keep], np.zeros(len(piece.faces), dtype=bool))
    block.arms = np.append(block.arms[keep], np.zeros(len(piece.faces), dtype=bool))
    block.torso = ~(block.legs | block.arms)
    for name in (*block.values, *BUST_TARGETS):
        if name not in block.values:
            block.values[name] = np.zeros_like(block.model.points)
        block.values[name][ids] = piece.values[name]
