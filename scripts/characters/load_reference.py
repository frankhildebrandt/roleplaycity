"""Compare how both arms swing while one hand carries a suitcase in public CMU takes.

Usage: python3 scripts/characters/load_reference.py DIRECTORY/70_03.bvh [...]

The takes stay outside the repository. docs/gangreferenzen.md names their source and licence.
"""
import sys
from pathlib import Path

import numpy as np
from gait_reference import FPS, METRES, SIDES, angle, read_positions, smooth


def course(hips):
    """Return the walking direction, its right side and the speed below the steps, also through a turn."""
    velocity = np.gradient(smooth(hips, 0.8), axis=0) * FPS
    velocity[:, 1] = 0
    speed = np.linalg.norm(velocity, axis=1)
    ahead = velocity / np.maximum(speed, 1e-6)[:, None]
    return ahead, np.stack([-ahead[:, 2], np.zeros(len(ahead)), ahead[:, 0]], axis=1), speed


def swings(position, ahead, right):
    """Yield the shoulder, elbow and outward angle of each arm in degrees."""
    for side, name in SIDES.items():
        upper = position[f"{name}ForeArm"] - position[f"{name}Arm"]
        lower = position[f"{name}Hand"] - position[f"{name}ForeArm"]
        shoulder = angle(np.sum(upper * ahead, axis=1), -upper[:, 1])
        yield side, shoulder
        yield side, angle(np.sum(lower * ahead, axis=1), -lower[:, 1]) - shoulder
        whole = upper + lower
        yield side, angle(np.sum(whole * right, axis=1) * (1 if side == "R" else -1), -whole[:, 1])


def inspect(path):
    position = {name: smooth(track, 6) * METRES for name, track in read_positions(path).items()}
    ahead, right, speed = course(position["Hips"])
    walking = speed > 0.6
    if walking.sum() < FPS:
        print(f"{path.stem:7} less than one second of walking")
        return
    columns = []
    for side, curve in swings(position, ahead, right):
        low, middle, high = np.percentile(curve[walking], (5, 50, 95))
        columns.append(f"{side} {middle:+4.0f} ±{(high - low) / 2:4.1f}")
    trunk = position["Neck"] - position["Hips"]
    lean = np.median(angle(np.sum(trunk * right, axis=1), trunk[:, 1])[walking])
    print(f"{path.stem:7} {speed[walking].mean():.2f} m/s | {'  '.join(columns)} | lean {lean:+.1f}")


if __name__ == "__main__":
    print("shoulder, elbow and outward angle of each arm, side lean of the trunk to the right, in degrees")
    for take in sys.argv[1:]:
        inspect(Path(take))
