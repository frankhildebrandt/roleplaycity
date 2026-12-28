"""Measure how recorded people wait on the spot, for games/linden/character/animation/idle/styles.lua.

Usage: python3 -I scripts/characters/idle_reference.py DIRECTORY 137_28 137_41

The takes stay outside the repository. docs/standreferenzen.md names their source, licence and the chosen takes.
Angles are in degrees, ways in centimetres, times in seconds.
"""
import sys
from pathlib import Path

import numpy as np

sys.path.append(str(Path(__file__).parent))

from gait_bvh import read_positions
from gait_reference import FPS, METRES, angle, smooth

STILL = 0.20  # speed of an ankle in m/s below which the foot stands


def frame(positions):
    """Return the axes to the right and ahead of the hips for every frame, both level."""
    right = positions["RightUpLeg"] - positions["LeftUpLeg"]
    right[:, 1] = 0
    right /= np.linalg.norm(right, axis=1)[:, None]
    return right, np.stack([right[:, 2], np.zeros(len(right)), -right[:, 0]], axis=1)


def twist(upper, lower):
    """Return the turn of one level line against another, from -180 to 180."""
    turn = np.arctan2(upper[:, 0], upper[:, 2]) - np.arctan2(lower[:, 0], lower[:, 2])
    return (np.degrees(turn) + 180) % 360 - 180


def elbow(positions, side):
    upper = positions[f"{side}Arm"] - positions[f"{side}ForeArm"]
    lower = positions[f"{side}Hand"] - positions[f"{side}ForeArm"]
    cosine = np.sum(upper * lower, axis=1) / np.linalg.norm(upper, axis=1) / np.linalg.norm(lower, axis=1)
    return 180 - np.degrees(np.arccos(np.clip(cosine, -1, 1)))


def standing(positions):
    """Mark the frames in which both feet stay where they are."""
    speeds = [np.linalg.norm(np.gradient(positions[f"{side}Foot"], axis=0), axis=1) * FPS for side in ("Left", "Right")]
    return np.maximum(*speeds) < STILL


def measure(positions):
    right, ahead = frame(positions)
    feet = positions["RightFoot"] - positions["LeftFoot"]
    middle = (positions["RightFoot"] + positions["LeftFoot"]) / 2
    trunk = positions["Neck"] - positions["Hips"]
    shoulders = positions["RightArm"] - positions["LeftArm"]
    hips = positions["RightUpLeg"] - positions["LeftUpLeg"]
    face = positions["HeadEnd"] - positions["Head"]
    along = lambda line, axis: np.sum(line * axis, axis=1)
    curves = {
        "weight": 2 * along(positions["Hips"] - middle, right) / np.maximum(np.abs(along(feet, right)), 0.05),
        "side": 100 * along(positions["Hips"] - middle, right),
        "stance": 100 * np.abs(along(feet, right)), "stagger": 100 * along(feet, ahead),
        "hipRoll": angle(hips[:, 1], along(hips, right)),
        "shoulderRoll": angle(shoulders[:, 1], along(shoulders, right)),
        "shoulderYaw": twist(hips, shoulders),
        "lean": angle(along(trunk, ahead), trunk[:, 1]), "bend": angle(along(trunk, right), trunk[:, 1]),
        "nod": angle(along(face, ahead), face[:, 1]), "tilt": angle(along(face, right), face[:, 1]),
        "elbowL": elbow(positions, "Left"), "elbowR": elbow(positions, "Right"),
    }
    for side, sign in (("Left", -1), ("Right", 1)):
        hand = positions[f"{side}Hand"] - positions[f"{side}UpLeg"]
        curves[f"hand{side[0]}Out"] = 100 * sign * along(hand, right)
        curves[f"hand{side[0]}Ahead"] = 100 * along(hand, ahead)
        curves[f"hand{side[0]}Up"] = 100 * hand[:, 1]
    return curves


def shifts(weight, still):
    """Return start and length of every lasting change of the standing leg."""
    found, settled = [], None
    side = np.where(weight > 0.25, 1, np.where(weight < -0.25, -1, 0))
    leaving = 0
    for i, now in enumerate(side):
        if not still[i] or now == 0:
            continue
        if settled and now != settled:
            found.append((leaving / FPS, (i - leaving) / FPS))
        settled, leaving = now, i
    return found


def report(path):
    positions = {name: smooth(track, 6) * METRES for name, track in read_positions(path).items()}
    curves, still = measure(positions), standing(positions)
    print(f"{path.stem}: {len(still) / FPS:.1f} s, both feet still {100 * still.mean():.0f} %")
    for name, curve in curves.items():
        low, middle, high = np.percentile(curve[still], (5, 50, 95))
        print(f"  {name:12} {low:7.1f} {middle:7.1f} {high:7.1f}")
    print("  shifts", ", ".join(f"{start:.1f} s for {length:.1f} s" for start, length in shifts(curves["weight"], still)))


def main():
    for take in sys.argv[2:]:
        report(Path(sys.argv[1]) / f"{take}.bvh")


if __name__ == "__main__":
    main()
