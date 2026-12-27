"""Comb the CC0 hair surfaces and attach curved, tapered locks to their triangles."""

from types import SimpleNamespace

import numpy as np

from gltf import normals


def unit(v):
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-8)


def side_part(points, eyes, angle, lift):
    """Comb the diagonal fringe toward the temple while keeping the crown and back fixed."""
    x, y, z = (points - eyes).T
    depth = 0.075 - z
    fringe = np.clip(depth / 0.095, 0, 1) * np.exp(-((y + 0.024) / 0.087)**4)
    turn = angle * fringe
    dx = x * (np.cos(turn) - 1) + depth * np.sin(turn)
    dz = depth * (1 - np.cos(turn)) + x * np.sin(turn)
    return np.column_stack((dx, lift * fringe, dz))


def clear_frames(points, eyes, front):
    """Round the fringe over a smooth envelope around the frame, without lifting the whole cut."""
    x, y, z = (points - eyes).T
    depth = 0.065 - z
    radius = ((x / 0.096)**8 + (depth / (0.077 + eyes[2] - front))**8)**0.125
    stretch = np.clip(1 / np.maximum(radius, 0.5) - 1, 0, 0.51)
    band = np.exp(-((y - 0.005) / 0.062)**2) * np.clip(depth / 0.052, 0, 1)
    band *= np.clip((x + 0.078) / 0.060, 0, 1)
    return np.column_stack((x, np.zeros_like(y), -depth)) * (stretch * band)[:, None]


def attach(style, points, joints, weights):
    """Keep the scalp rigid and blend the loose lengths into a two-link chain."""
    amount = {"ponytail01": 0.90, "braid01": 0.55, "long01": 0.30, "bob02": 0.24, "bob01": 0.19}.get(style)
    if not amount:
        return
    _, y, z = (points - joints["hair"][1]).T
    loose = amount * np.clip((-y - 0.03) / 0.11, 0, 1)
    if style not in ("bob01", "bob02"):
        loose *= np.clip((z + 0.042) / 0.053, 0, 1)
    tip = np.clip((-y - 0.10) / 0.1, 0, 1)
    weights *= 1 - loose[:, None]
    weights[:, list(joints).index("hair")] = loose * (1 - tip)
    weights[:, list(joints).index("ends")] = loose * tip


def guide(mesh, points, flow):
    """Follow the length of an atlas strip rather than crossing a swept fringe."""
    ids = mesh.triangles[:, :, 0]
    uv = mesh.uv_detail[mesh.triangles[:, :, 1]]
    du = uv[:, 1:, 0] - uv[:, :1, 0]
    paths = points[ids[:, 2]] - points[ids[:, 0]]
    paths *= du[:, 0:1]
    paths -= du[:, 1:2] * (points[ids[:, 1]] - points[ids[:, 0]])
    directions = np.zeros_like(flow)
    for i in ids.T:
        aligned = (paths * flow[i]).sum(axis=1, keepdims=True) > 0
        np.add.at(directions, i, np.where(aligned, paths, -paths))
    return unit(flow + 4.5 * unit(directions))


def fringe_sheen(mesh, relative, flow):
    """Keep adjacent cards on the same highlight as the side fringe crosses the forehead."""
    _, y, z = relative.T
    blend = np.clip((0.012 - z) / 0.067, 0, 1) * np.clip((y + 0.06) / 0.077, 0, 1)
    blend = blend[:, None]
    radial = unit(relative * [1.32, 1, 0.94])
    mesh.normals = unit(mesh.normals + 3.5 * radial * blend)
    sweep = unit(np.cross(mesh.normals, [1.0, 0.84, 0.12]))
    aligned = np.where((sweep * flow).sum(axis=1, keepdims=True) < 0, -flow, flow)
    return unit(sweep * blend + aligned * (1 - blend))


def fringe(mesh, points):
    """Unwrap the curved front patch of bob02 along the sweep across the forehead."""
    ids, uv = mesh.triangles.reshape(-1, 2).T
    front = (mesh.uv[uv, 0] < 0.28) & (mesh.uv[uv, 1] < 0.32)
    x, y, _ = points[ids[front]].T
    mesh.uv_detail[uv[front]] = np.column_stack((x + 0.62 * y, 0.2 - y + 0.62 * x))


def swept(mesh, points, tie):
    """Fan the guides toward the tie, independent of how the scalp was unwrapped."""
    ids, uv = mesh.triangles.reshape(-1, 2).T
    x, y, z = points[ids].T
    cap = z < 0.09
    angle = np.arctan2(y[cap] - tie, np.abs(x[cap]))
    mesh.uv_detail[uv[cap]] = np.column_stack((0.068 * angle, z[cap]))


def comb(style, mesh, points, center):
    """Keep root directions continuous across texture seams and both sides of a part."""
    relative = points - center
    x, y, z = relative.T
    radial = unit(relative * [1.18, 1, 0.9])
    normal = normals(points, mesh.triangles[:, :, 0])
    normal *= np.where((normal * radial).sum(axis=1, keepdims=True) < 0, -1, 1)
    cap = np.clip((y + 0.05) / 0.05, 0, 1)[:, None]
    normal = unit(normal + 1.8 * radial * cap)
    crown = np.clip((y - 0.025) / 0.065, 0, 1)
    part = np.tanh((x - 0.022) * 90)
    front = np.clip(-z / 0.08, 0, 1)
    if style in ("short02", "short01"):
        lift = 1.04 if style == "short02" else 0.52
        axis = np.stack((part * crown, -1 + crown * (1 + lift * front), 0.55 + 0.28 * front), axis=1)
    elif style in ("short04", "ponytail01"):
        tie = 0.036 if style == "ponytail01" else 0
        axis = np.stack((-x, tie - y, 0.125 - z), axis=1)
        axis[z > 0.115] = [0, -1, 0.24]
    else:
        split = np.tanh((x + 0.015) * 70) if style == "long01" else part
        axis = np.stack((split * crown, -1 + 0.56 * crown, 0.18 - 2.2 * z), axis=1)
    flow = unit(axis - (axis * normal).sum(axis=1, keepdims=True) * normal)
    mesh.normals = normal
    # Atlas scale in metres. Swapping the U and V axes puts the parting across U.
    scale = {"short02": 0.44, "short01": 0.47, "short04": 0.49, "afro01": 0,
             "bob02": 0.92, "ponytail01": 0.61, "braid01": 0.66, "long01": 1.12,
             "short03": 0.67, "bob01": 0.86}
    across = style in ("short01", "short02", "braid01")
    mesh.uv_detail = (mesh.uv[:, ::-1] if across else mesh.uv) * scale[style]
    if style == "bob02":
        fringe(mesh, relative)
    if style in ("short04", "ponytail01"):
        swept(mesh, relative, tie)
    if style in ("bob01", "bob02", "short03", "braid01", "long01"):
        flow = guide(mesh, points, flow)
    return flow


def parting(points, mesh, center, flow):
    """Orient the highlight continuously across the part while hair still grows out on both sides."""
    relative = points - center
    x, y, _ = relative.T
    cap = np.clip((y + 0.015) / 0.08, 0, 1)[:, None]
    radial = unit(relative * [1.38, 1, 0.96])
    mesh.normals = unit(cap * radial + (1 - cap) * mesh.normals)
    across = np.column_stack((-2 * x, np.full_like(x, -0.08), np.ones_like(x)))
    strand = unit(np.cross(mesh.normals, across))
    aligned = np.where((strand * flow).sum(axis=1, keepdims=True) < 0, -flow, flow)
    mesh.uv_detail[:, 0] *= 1.65
    return unit(strand * cap + aligned * (1 - cap))


def locks(style, points, source, center, flow, weights, offsets, seed):
    """Grow small bundles along the scalp, inheriting the root's rig and head morphs."""
    rng = np.random.default_rng(seed)
    curly = style == "afro01"
    triangles = source.triangles[:, :, 0]
    count = 1350 if curly else 1050
    knots = 7 if curly else 5
    a, b, c = points[triangles].transpose(1, 0, 2)
    area = np.linalg.norm(np.cross(b - a, c - a), axis=1)
    samples = rng.choice(len(area), count, p=area / area.sum())
    roots = triangles[samples]
    uv = rng.random((count, 2))
    uv = np.where(uv.sum(axis=1, keepdims=True) > 1, 1 - uv, uv)
    bary = np.column_stack((uv, 1 - uv.sum(axis=1)))

    def at_root(data):
        return (data[roots] * bary[:, :, None]).sum(axis=1)

    def expand(values):
        return np.repeat(values, knots * 2, axis=0)

    origin = at_root(points)
    n = unit(at_root(source.normals))
    d = unit(at_root(flow))
    side = unit(np.cross(n, d))
    d = unit(d + side * rng.normal(0, 0.17, (count, 1)))
    cross = unit(np.cross(n, d))
    high = np.clip((origin[:, 1:2] - center[1] + 0.04) / 0.06, 0, 1)
    length = rng.uniform(0.012, 0.033, (count, 1))
    if style in ("ponytail01", "braid01", "bob01", "bob02", "long01"):
        length *= 1.8 - 0.8 * high
    width = rng.uniform(0.00035, 0.0010, (count, 1))
    lift = rng.uniform(0.0010, 0.0040, (count, 1))
    turn = rng.uniform(-0.003, 0.003, (count, 1))
    t = np.linspace(0, 1, knots)
    if curly:
        length *= 0.48
        phase = rng.uniform(0, 6.28, (count, 1)) + 7.8 * t
        arc = 0.0028 * np.sin(phase) + 0.003 * t
        curl = 0.003 * np.cos(phase)
    else:
        arc = lift * np.sin(t * 2.55) - 0.0004 - high * (t * length)**2 * 4.7
        curl = turn * t**2
    path = (origin[:, None] + d[:, None] * (length * t)[..., None] +
            n[:, None] * arc[..., None] + cross[:, None] * curl[..., None])
    tangent = unit(np.gradient(path, axis=1))
    across = unit(np.cross(n[:, None], tangent) + n[:, None] * rng.normal(0, 0.32, (count, 1, 1)))
    strip = across * (width * (1 - 0.92 * t**2))[..., None]
    vertices = np.stack((path - strip, path + strip), axis=2).reshape(-1, 3)
    first = np.arange(0, len(vertices), 2).reshape(count, knots)[:, :-1, None]
    faces = (first + [0, 1, 2, 1, 3, 2]).reshape(-1, 3)
    u = expand(np.arange(count)) + np.tile([0.01, 0.99], count * knots)
    coords = np.column_stack((u, np.tile(t.repeat(2), count)))
    mesh = SimpleNamespace(uv=coords, triangles=np.stack((faces, faces), axis=-1), normals=expand(n))
    texture_uv = source.uv[source.triangles[samples, :, 1]]
    mesh.secondary = expand((texture_uv * bary[:, :, None]).sum(axis=1))
    targets = {key: expand(at_root(delta)) for key, delta in offsets.items()}
    return mesh, vertices, expand(at_root(weights)), targets, np.repeat(tangent.reshape(-1, 3), 2, axis=0)
