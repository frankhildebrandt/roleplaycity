"""Transfer the original body's UV seams to a continuous, tailored surface."""

from collections import defaultdict
from heapq import heappop, heappush

import numpy as np


def directed(faces):
    return zip(faces.ravel(), np.roll(faces, -1, axis=1).ravel())


def traces(edges):
    """Split the two shoulder seams, spine and three-way seat seam at their endpoints."""
    todo = {(i, j) for i in edges for j in edges[i]}
    while todo:
        a = min(i for i, j in todo if len(edges[i]) != 2)
        b = min(j for i, j in todo if i == a)
        path = [a, b]
        todo.remove((a, b))
        todo.remove((b, a))
        while len(edges[b]) == 2:
            c, = edges[b] - {a}
            todo.remove((b, c))
            todo.remove((c, b))
            path.append(c)
            a, b = b, c
        yield path


def follow(edges, positions, guide, start, end, blocked):
    """Route a cut along the closest connected edges without touching unrelated hems."""
    ids = np.array(list(edges))
    gap = np.linalg.norm(positions[ids, None] - guide, axis=2).min(axis=1)
    cost = dict(zip(ids, 1 + (gap / 0.012)**2))
    queue = [(0.0, start, [start])]
    seen = set()
    while queue:
        length, i, path = heappop(queue)
        if i == end:
            return path
        if i in seen:
            continue
        seen.add(i)
        for j in edges[i]:
            if j == end or j not in blocked and j not in seen:
                distance = np.linalg.norm(positions[i] - positions[j])
                heappush(queue, (length + distance * (cost[j] + cost[i]), j, path + [j]))
    raise ValueError("No matching seam")


def along(points):
    d = np.linalg.norm(np.diff(points, axis=0), axis=1)
    return np.r_[0, d.cumsum()] / d.sum()


def borders(model, points, faces, source):
    """Pair the matching boundary rings exactly. Keep both UV addresses at every split edge."""
    corners, uv = source.transpose(2, 0, 1)
    old = dict(zip(directed(corners), directed(uv)))
    bound = {key: model.body.uv[list(pair)] for key, pair in old.items() if key[::-1] not in old}
    splits, links = defaultdict(set), defaultdict(set)
    for (i, j), (u, v) in old.items():
        if old.get((j, i), (v, u)) != (v, u):
            splits[i].add(j)
    for i, j in directed(faces):
        links[i].add(j)
    blocked = set(np.array(list(bound)).ravel())
    ids = np.array(list(links))
    anchor = {i: i if i in links else ids[np.linalg.norm(points[ids] - model.points[i], axis=1).argmin()]
              for i in splits if len(splits[i]) != 2}
    for path in traces(splits):
        coords = model.points[path]
        seam = follow(links, points, coords, anchor[path[0]], anchor[path[-1]], blocked)
        blocked.update(seam)
        for _ in range(2):
            distance, t = along(model.points[path]), along(points[seam])
            pairs = [old[i, j] for i, j in zip(path, path[1:])]
            span = model.body.uv[[item[0] for item in pairs] + [pairs[-1][1]]]
            chart = np.array([np.interp(t, distance, axis) for axis in span.T]).T
            for i, j, a, b in zip(seam, seam[1:], chart, chart[1:]):
                bound[i, j] = (a, b)
            path.reverse()
            seam.reverse()
    return bound


def flatten(points, faces, pins):
    """Use positive angle weights so the curved shoulder seams stay inside their UV borders."""
    refs = {edge: n for n, edge in enumerate(directed(faces))}
    corners = np.arange(faces.size).reshape(-1, 3)
    next_id = np.roll(corners, -1, axis=1).ravel()
    parent = np.arange(faces.size)
    for (i, j), k in refs.items():
        if (i, j) not in pins:
            a = next_id[refs[j, i]]
            parent[parent == parent[k]] = parent[a]
    ids, index = np.unique(parent, return_inverse=True)
    fixed = np.zeros(len(ids), bool)
    xy = np.zeros((len(ids), 2))
    for edge, pair in pins.items():
        i = refs[edge]
        for j, uv in zip([i, next_id[i]], pair):
            assert not fixed[index[j]] or np.allclose(xy[index[j]], uv)
            fixed[index[j]], xy[index[j]] = True, uv
    v = points[faces]
    a, b = (np.roll(v, by, axis=1) - v for by in (-1, 1))
    u, w = (np.linalg.norm(t, axis=2) for t in (a, b))
    half = np.linalg.norm(np.cross(a, b), axis=2) / (u*w + (a*b).sum(axis=2))
    matrix = np.zeros((len(ids), len(ids)))
    for by in (-1, 1):
        other = np.roll(index.reshape(faces.shape), by, axis=1)
        np.add.at(matrix, (index, other.ravel()), (half**1.5).ravel())
    matrix -= np.diag(matrix.sum(axis=1))
    xy[~fixed] = np.linalg.solve(matrix[~fixed][:, ~fixed], -matrix[~fixed] @ xy)
    return xy[index.reshape(faces.shape)]


def chart(model, points, faces, covered):
    """Reuse the original UV islands without sharing a single texel between exposed panels."""
    source = model.body.triangles[covered]
    uv = flatten(points, faces, borders(model, points, faces, source))
    a, b, c = uv.transpose(1, 0, 2)
    area = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (c[:, 0] - a[:, 0]) * (b[:, 1] - a[:, 1])
    if not np.all(area < -1e-8) or not np.all((uv >= 0) & (uv <= 1)):
        raise ValueError("Folded or missing skin coordinates")
    return uv
