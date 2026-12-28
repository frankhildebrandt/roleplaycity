"""Fit the moving skirt and the two leg openings to the same stride."""

import numpy as np

from complexion import fade


def right_share(x):
    """Carry the middle of the hem between the thighs without forcing a crease at the centre."""
    return 0.50 + 0.54 * (fade(-0.18, 0.18, x) - 0.50)


def side_weights(model, cut, points, side):
    """Fade from the hip to the shared lining at the top of each exposed leg."""
    if cut.hem < 0.30:
        return side
    hip = model.joints["thigh_r"][1]
    x, y = points[:, :2].T
    distance = y - cut.hem * hip
    scale = fade(0.219, 0.052, distance) * fade(hip - 0.09, hip - 0.175, y)
    return side + (right_share(x) - side) * scale


def leg_weights(model, cut, points):
    """Coordinate the hidden leg edges with the hem, preserving knee flexion and both ankles."""
    if cut.hem < 0.30:
        return model.weights
    joints = list(model.joints)
    columns = [joints.index(name) for name in ("thigh_l", "calf_l", "thigh_r", "calf_r")]
    hip = model.joints["thigh_r"][1]
    x, y = points[:, :2].T
    distance = y - cut.hem * hip
    ease = fade(-0.155, -0.014, distance) * fade(0.215, 0.264, y)
    area = model.weights[:, columns].sum(axis=1)
    bend = model.weights[:, columns[1::2]].sum(axis=1) / np.maximum(area, 1e-10)
    right = right_share(x)
    portion = np.column_stack(((1 - right) * (1 - bend), (1 - right) * bend, right * (1 - bend), right * bend))
    result = model.weights.copy()
    result[:, columns] += (portion * area[:, None] - result[:, columns]) * ease[:, None]
    if cut.support:
        press = cut.support * fade(-0.135, -0.02, distance) * fade(0.035, -0.05, points[:, 2])
        result *= 1 - press[:, None]
        result[:, joints.index("pelvis")] += press
    return np.maximum(result, 0)


def lap_ease(cut, male):
    """Reserve room under the palms for the tallest seated figure, including wide pleats."""
    if cut.hem < 0.30:
        return 0.040 if male else 0.008
    if cut.hem > 0.60:
        if cut.style == "sailor":
            return 0.061 if male else 0.073
        if cut.style == "tennis" and male:
            return 0.008
        return 0.024 if male else 0.045
    wide = fade(0.235, 0.35, cut.width)
    return 0.072 + 0.073 * wide if male else 0.024 + 0.046 * wide


def lap_flex(model, cut, y, z, flex, lined):
    """Let the fabric settle between the knees and the resting palms when seated."""
    hip, knee = model.joints["thigh_r"], model.joints["calf_r"]
    lap = fade(hip[1] - 0.07, hip[1] - 0.19, y) * fade(knee[1] - 0.055, knee[1] + 0.086, y)
    pressure = 0.110 if model.gender == "male" else 0.091
    pressure += np.maximum(-z - 0.15, 0) * 1.46 * fade(knee[1] + 0.10, knee[1] - 0.015, y)
    if lined:
        pressure += lap_ease(cut, model.gender == "male")
    pressure *= 1 - 0.28 * fade(-0.160, -0.115, z) * fade(knee[1] + 0.13, knee[1] + 0.04, y)
    if lined and cut.hem < 0.30:
        pressure += np.maximum(-z - 0.166, 0) * 1.75 * fade(knee[1] - 0.11, knee[1] + 0.035, y)
    flex -= pressure * lap * fade(0, -0.100, z)
    if cut.style in ("cocktail", "cabana", "punk"):
        flex -= 0.052 * fade(0, 0.057, z) * fade(knee[1] + 0.185, knee[1] + 0.103, y)
    return flex


def drape(model, cut, points, flex):
    """Keep the front hanging from the hips while the back rises with the returning heel."""
    x, y, z = points.T
    hip, knee = model.joints["thigh_r"][1], model.joints["calf_r"][1]
    side = x / cut.width
    train = cut.hem < 0.30
    if train:
        sway, sweep = 0.14, 0.087 - 0.12 * fade(0.33, 0.10, y)
        support, pressure, front, back = 0.58, 0.062, -0.042, 0.246
    elif cut.hem < 0.48:
        sway, sweep = 0.25, 0.145
        support, pressure, front, back = 0.54, 0.10, -0.010, 0.10
    else:
        sway, sweep = 0.40, 0.075
        support, pressure, front, back = 0.48, 0.076 if model.gender == "male" else 0.060, -0.055, 0.08
    thigh = fade(-0.12, 0.12, x)
    thigh += (0.50 + sway * side - thigh) * fade(hip + 0.04, hip - 0.19, y)
    calf = 0.50 + sweep * side

    # Release the pelvis before engaging both calves, keeping the four-joint limit.
    waist = 1 - flex
    hang = support * fade(-0.04, -0.325 if train else -0.30, z)
    waist += (hang - waist) * fade(knee + 0.18, knee - 0.12, y)
    waist *= 1 - fade(front - 0.105, front, z) * fade(hip - 0.025, hip - 0.115, y)
    lap = fade(hip - 0.07, hip - 0.19, y) * fade(knee - 0.10, knee + 0.005, y)
    lap *= fade(front, front - (0.042 if train else 0.055), z)
    waist = np.clip(waist + pressure * lap, 0, 1)
    bend = fade(knee + 0.30, knee - 0.055, y) if train else fade(knee + 0.29, knee - 0.07, y)
    bend *= fade(hip - 0.115, hip - 0.175, y) * fade(front, back, z)

    joints = list(model.joints)
    result = np.zeros((len(x), len(joints)))
    result[:, joints.index("pelvis")] = waist
    for name, upper, lower in (("l", 1 - thigh, 1 - calf), ("r", thigh, calf)):
        result[:, joints.index("thigh_" + name)] = (1 - waist) * (1 - bend) * upper
        result[:, joints.index("calf_" + name)] = (1 - waist) * bend * lower
    assert (np.count_nonzero(result > 1e-8, axis=1) <= 4).all()
    return result


def weights(model, points, cut, lined=False):
    """Spread each stride across the front and back while the side panels follow the nearer leg."""
    x, y, z = points.T
    hip, knee = model.joints["thigh_r"], model.joints["calf_r"]
    flex = np.clip(0.5 + (hip[1] - y) / 0.34, 0, 1)
    flex = lap_flex(model, cut, y, z, flex, lined)
    if lined and cut.hem < 0.60:
        return drape(model, cut, points, flex)
    cap = fade(0.022, -0.097, z)
    rear = 0.112 if cut.hem > 0.62 else 0.20
    hinge = knee[1] + rear - (rear - 0.125) * cap
    bend = fade(hinge, knee[1] - 0.066 - 0.121 * cap, y)
    blend = 0.121 + 0.092 * fade(hip[1] - 0.25, hip[1], y)
    lower = fade(knee[1] + 0.20, knee[1] - 0.14, y)
    right = fade(-blend, blend, x)
    right += (0.5 + 0.34 * x / max(0.28, abs(x).max()) - right) * lower
    if lined:
        right = side_weights(model, cut, points, right)
    result = np.zeros((len(x), len(model.joints)))
    joints = list(model.joints)
    result[:, joints.index("pelvis")] = 1 - flex
    # Where the pelvis still carries weight, triangulate the leg blend to fit four joints.
    left_calf = np.where(flex < 1, np.minimum(bend, 1 - right), (1 - right) * bend)
    for side, share, calf in (("l", 1 - right, left_calf), ("r", right, bend - left_calf)):
        result[:, joints.index("thigh_" + side)] = np.maximum(share - calf, 0) * flex
        result[:, joints.index("calf_" + side)] = calf * flex
    assert (np.count_nonzero(result > 1e-8, axis=1) <= 4).all()
    return result
