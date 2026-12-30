"""Cut two lined sleeveless shells, preserving the shirt's skinning and shape keys."""

from types import SimpleNamespace

import numpy as np

from duty_mesh import Tailor
from garments import Library, dense
from salon.skull import displacement
from source import OUTPUT

ATLAS = (1024, 816)
EQUIPMENT_OFFSET = 288


def clip(faces, margin, cloth):
    """Split crossing edges once and interpolate all vertex channels together."""
    triangles = []
    cuts = {}
    extra = []
    for face in faces:
        polygon = []
        for a, b in zip(face, (face[1], face[2], face[0])):
            if margin[a] >= 0:
                polygon.append(a)
            if (margin[a] >= 0) != (margin[b] >= 0):
                edge = min(a, b), max(a, b)
                if edge not in cuts:
                    t = margin[a] / (margin[a] - margin[b])
                    cuts[edge] = len(cloth) + len(extra)
                    extra.append(cloth[a] + t*(cloth[b]-cloth[a]))
                polygon.append(cuts[edge])
        for i in range(2, len(polygon)):
            triangles.append((polygon[0], polygon[i-1], polygon[i]))
    ids, indices = np.unique(triangles, return_inverse=True)
    return np.vstack([cloth, extra])[ids], indices.reshape(-1, 3)


def panels(faces, cloth, margin, depth):
    """Raise the cloth along the chest, shoulder and sides and bind each cut with a dark edge."""
    data, tris = clip(faces, margin, cloth)
    outer = data.copy()
    outer[:, :3] += depth * outer[:, 3:6]
    u, v = outer[:, 6:8].T
    rear = data[tris, 2].mean(axis=1) > -15
    horizontal = np.where(rear[:, None], 768+u[tris], 256-u[tris])
    uv = np.stack((horizontal, v[tris]), axis=-1)
    edges = np.vstack((tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]))
    _, first, counts = np.unique(np.sort(edges, axis=1), axis=0, return_index=True, return_counts=True)
    rim = edges[first[counts == 1]]
    a, b = np.arange(0, 2*len(rim), 2), np.arange(1, 2*len(rim), 2)
    walls = np.column_stack((b, a, a+2*len(rim), b, a+2*len(rim), b+2*len(rim))).reshape(-1, 3)
    side = np.broadcast_to([20, 550], (len(walls), 3, 2))
    return (np.vstack([outer, outer[rim.ravel()], data[rim.ravel()]]),
            np.vstack([tris, walls + len(outer)]), np.vstack([uv, side]))


def hardware(cloth, cx, cy, w, h, lift):
    """Fit a bevelled case to the local chest plane. Share skin weights across its rigid face."""
    x, y = cloth[:, 6:8].T
    u, v = 256-x-cx, y-cy
    near = (cloth[:, 2] < -60) & (abs(u) < w*.65) & (abs(v) < h*.65)
    anchors = cloth[near]
    uv = np.column_stack([u[near], v[near], np.ones(len(anchors))])
    plane = np.linalg.lstsq(uv, anchors[:, :3], rcond=None)[0]
    plane[:2, 2] = np.clip(plane[:2, 2], -.42, .42)
    plane[2, 2] = np.min(anchors[:, 2] - uv[:, :2] @ plane[:2, 2])
    center = anchors.mean(axis=0)
    points, faces, atlas = [], [], []
    for inset, depth in [(2, 7), (0, lift-4), (4, lift)]:
        a, b = w/2-inset, h/2-inset
        ring = [(-a+5, -b), (a-5, -b), (a, -b+5), (a, b-5),
                (a-5, b), (-a+5, b), (-a, b-5), (-a, -b+5)]
        offset = len(points)
        for i, (du, dv) in enumerate(ring):
            sample = center.copy()
            sample[:3] = [du, dv, 1] @ plane
            sample[2] -= depth
            points.append(sample)
            if offset:
                j, k = offset+i, offset+(i+1)%8
                faces.extend([(j-8, k-8, k), (j-8, k, j)])
                atlas.extend([[[20, 550]]*3, [[20, 550]]*3])
    for i in range(1, 7):
        faces.append((offset, offset+i, offset+i+1))
        atlas.append([(cx+ring[j][0], cy+ring[j][1]+EQUIPMENT_OFFSET) for j in (0, i, i+1)])
    return np.array(points), np.array(faces)[:, ::-1], np.array(atlas)[:, ::-1]


def vest(pack, cloth, faces, names, armor):
    x, y = cloth[:, 6:8].T
    front = cloth[:, 2] < -15
    opening = np.interp(abs(x), [0, 55, 89], [182, 149, 0] if armor else [211, 159, 0])
    width = np.interp(y, [110, 220, 290, 330], [155, 146, 174, 245])
    neckline = np.where(front, opening, np.interp(abs(x), [0, 62, 89], [125, 108, 0]))
    margin = np.minimum.reduce([y-neckline, width-abs(x), 538-y])
    depth = 22 if armor else 10
    parts = [panels(faces, cloth, margin, depth)]
    if armor:
        parts.extend([
            hardware(cloth, 175, 377, 79, 145, 55),
            hardware(cloth, 256, 334, 70, 87, 47),
            hardware(cloth, 263, 454, 70, 116, 55),
            hardware(cloth, 337, 454, 70, 116, 55),
        ])
    points, indices, atlas = [], [], []
    offset = 0
    for data, tris, uv in parts:
        points.append(data)
        indices.append(tris + offset)
        atlas.append(uv)
        offset += len(data)
    points, indices = np.vstack(points), np.vstack(indices)
    uv, mapped = np.unique(np.vstack(atlas).reshape(-1, 2), axis=0, return_inverse=True)
    uv /= ATLAS
    assert np.all((uv >= 0) & (uv <= 1))
    mesh = SimpleNamespace(uv=uv, triangles=np.stack((indices, mapped.reshape(-1, 3)), axis=-1))
    targets = {key: points[:, 8+i*3:11+i*3] for i, key in enumerate(names)}
    pack.part("kcpdArmor" if armor else "kcpdSafety", mesh, points[:, :3]*.001,
              points[:, 8+3*len(names):], f"duty-kcpd-vest-{2 if armor else 1}.jpg", targets=targets, visible=False)


def bake(body):
    """Use the installed shirt as the sole fit reference, leaving all legacy uniforms untouched."""
    pack = Tailor(body).pack
    model = Library(OUTPUT / f"duty-{body}.glb")
    src = next(m for m in model.document["meshes"] if m["name"] == "duty1")
    part, = src["primitives"]
    attr = part["attributes"]
    xyz = model.read(attr["POSITION"]).astype(float)*1000
    faces = model.read(part["indices"]).reshape(-1, 3)
    uv = model.read(attr["TEXCOORD_0"])*[1536, 768]
    u, v = uv[faces].mean(axis=1).T
    faces = faces[(u < 1024) | ((v < 180) & (u < 1320))]
    bones = dense(model.document, model.source, attr["JOINTS_0"])
    weights = np.zeros((len(xyz), len(model.document["skins"][0]["joints"])))
    np.add.at(weights, (np.arange(len(xyz))[:, None], bones), model.read(attr["WEIGHTS_0"]))
    targets = [displacement(model, t["POSITION"]) for t in part["targets"]]
    short = body == "female"
    x = xyz[:, 0] * (1.08 if short else 1)
    y = (1536 if short else 1620) - xyz[:, 1]
    normal = np.column_stack([xyz[:, 0]*.58, np.maximum(145-y, 0)*1.6, xyz[:, 2]+17])
    normal /= np.linalg.norm(normal, axis=1, keepdims=True)
    cloth = np.column_stack([xyz, normal, x, y, *targets, weights])
    ids, welded = np.unique(xyz, axis=0, return_index=True, return_inverse=True)[1:]
    for armor in (False, True):
        vest(pack, cloth[ids], welded.ravel()[faces], src["extras"]["targetNames"], armor)
    pack.save(OUTPUT / f"kcpd-{body}.glb")
