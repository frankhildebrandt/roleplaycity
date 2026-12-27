"""Fit the CC0 shoes03 leather independently of its original sewn-in socks."""

import numpy as np

from complexion import fade


def soles(mesh):
    """Follow the sole UV islands to separate leather uppers from the rubber and heel."""
    faces, uv = mesh.triangles.transpose(2, 0, 1)
    dark = np.zeros(len(mesh.uv), dtype=bool)
    dark[uv[mesh.positions[faces, 1] < 0.015]] = True
    while True:
        connected = uv[dark[uv].any(axis=1)]
        if dark[connected].all():
            return np.column_stack((dark, np.zeros(len(dark))))
        dark[connected] = True


def shoes(model):
    """Level the heel at the gait contact point and let only the toe box bend at the ball."""
    mesh = model.shoes
    v = mesh.uv[mesh.triangles[:, :, 1], 1]
    assert ((v.max(axis=1) < 0.198) | (v.min(axis=1) > 0.198)).all()
    mesh.triangles = mesh.triangles[v[:, 0] > 0.198]
    x, y, z = mesh.positions.T
    heel = model.joints["foot_r"][2] + 0.052
    ball = model.joints["ball_r"][2]
    rise = y[z > heel - 0.006].min()
    lift = rise * np.clip((z - ball) / (heel - ball), 0, 1)
    y[:] = np.maximum(0, y - lift * fade(0.10, 0.042, y))
    mesh.uv_detail = soles(mesh)
    weights = np.zeros((len(mesh.positions), len(model.joints)))
    bend = fade(ball + 0.046, ball + 0.001, z)
    for sign, side in ((-1, "l"), (1, "r")):
        leg = sign * x > 0
        weights[leg, list(model.joints).index("foot_" + side)] = 1 - bend[leg]
        weights[leg, list(model.joints).index("ball_" + side)] = bend[leg]
    model.library.part("footwear", mesh, mesh.positions, weights, "shoes03.jpg", visible=False)
