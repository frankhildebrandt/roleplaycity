"""Finish each dress around the knees, heels and hands after weighting the shared skirt."""

import numpy as np

from complexion import fade


def clear_hands(points, hip, gender, depth):
    """Press the side folds under the fingertips throughout the breathing cycle."""
    x, y, z = points.T
    reach = 0.217 if gender == "male" else 0.122
    palm = fade(-0.045, 0.085, hip - y) * fade(reach + 0.22, reach - 0.01, hip - y)
    side = fade(-0.215, -0.119, z) * fade(0.085, 0, z)
    x -= np.sign(x) * depth * palm * side * fade(0.085, 0.16, abs(x))


def release_train(points, hip, knee):
    """Roll the train upward without giving the hem more influence from the calves."""
    _, y, z = points.T
    rear = fade(0.023, 0.220, z)
    room = 0.052 * fade(hip, knee + 0.08, y) * fade(0.15, knee, y)
    z += rear * (room + 0.064 * fade(hip - 0.14, 0.13, y))
    y += 0.062 * rear * fade(knee + 0.03, 0.17, y)


def short_hem(model, cut, row, hip):
    """Free the back of a mini from the swinging heel, keeping the opaque thigh lining."""
    x, y, z = row[:, :3].T
    level = fade(hip - 0.105, hip - 0.26, y)
    back, front = fade(0.01, 0.105, z) * level, fade(-0.02, -0.16, z) * level
    joints = list(model.joints)
    weights = row[:, 15:]
    waist = weights[:, joints.index("pelvis")]
    left = weights[:, joints.index("thigh_l")]
    right = weights[:, joints.index("thigh_r")]
    shift = 0.80 * back * ((0.50 - 0.22 * x) * (left + right) - right)
    left -= shift
    right += shift
    z += 0.045 * back
    y += 0.070 * back
    if cut.style == "sailor":
        y += 0.045 * front
    clear_hands(row[:, :3], hip, model.gender, 0.018)
    support = 0.035 * front
    if cut.hem < 0.66:
        knee = fade(hip - 0.12, hip - 0.26, y) * fade(0.225, 0.17, abs(x)) * fade(-0.02, -0.16, z)
        support += 0.045 * knee
        y += 0.021 * front + 0.024 * (level - back)
    carry = support / np.maximum(1 - waist, 1e-8)
    weights *= (1 - carry)[:, None]
    waist += carry


def walking_hem(model, cut, row, hip, knee):
    """Round the knee line over the leading leg and keep the side seams close to vertical."""
    x, y, z = row[:, :3].T
    midi = cut.hem < 0.48
    reach = 0.118 if model.gender == "male" else 0.083
    level = fade(hip - 0.15, knee + 0.055, y)
    front = fade(0.085, -0.115, z)
    z += (0.082 if midi else 0.020) * fade(0.03, 0.14, z) * fade(hip - 0.035, knee + 0.04, y)
    z -= (0.030 if midi else reach) * fade(-0.03, -0.15, z) * fade(hip - 0.18, knee - 0.015, y)
    clear_hands(row[:, :3], hip, model.gender, 0.018 if midi else 0.014)
    room = (0.030 if midi else 0.014) * fade(0.33, 0.24, cut.width) * fade(0.055, 0.185, abs(x))
    x += np.sign(x) * room * fade(hip - 0.18, knee + 0.01, y)
    if midi:
        y += 0.054 * fade(-0.02, -0.16, z) * fade(hip - 0.14, knee + 0.015, y)
    else:
        y += (0.058 if model.gender == "male" else 0.042) * level * (0.85 + 0.15 * front)
        press = 0.14 * level * fade(-0.04, -0.18, z)
        row[:, 15:] *= 1 - press[:, None]
        row[:, 15 + list(model.joints).index("pelvis")] += press


def finish_edge(model, cut, points, hip, knee):
    """Reserve room along the low side of bias cuts and around narrower knee seams."""
    x, y, z = points.T
    hem = hip * cut.hem
    edge = fade(hem + 0.19, hem + 0.055, y)
    if cut.style in ("fan", "punk"):
        width = 0.023 if cut.style == "fan" else 0.012
        x += width * np.sign(x) * edge * fade(0.043, 0.16, abs(x))
    elif cut.style == "sundress":
        z -= 0.018 * edge * fade(-0.02, -0.16, z)
    elif cut.style == "sheath" and model.gender == "male":
        y += 0.034 * edge * fade(-0.02, -0.16, z) * fade(0.21, 0.095, abs(x))
    if cut.style in ("sundress", "sheath") and model.gender == "male":
        side = fade(-0.14, -0.024, z) * fade(0.12, 0.20, abs(x))
        x += 0.009 * np.sign(x) * side * fade(hip - 0.22, knee + 0.17, y)


def settle(model, cut, row):
    """Finish the dress only after aligning the hem to the shared knee and ankle pivots."""
    hip, knee = model.joints["thigh_r"][1], model.joints["calf_r"][1]
    points = row[:, :3]
    if cut.hem < 0.30:
        clear_hands(points, hip, model.gender, 0.023)
        release_train(points, hip, knee)
    elif cut.hem >= 0.60:
        short_hem(model, cut, row, hip)
    else:
        walking_hem(model, cut, row, hip, knee)
    finish_edge(model, cut, points, hip, knee)
