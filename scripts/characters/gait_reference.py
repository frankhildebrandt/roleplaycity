"""Measure average strides of CMU takes for tests/animation_reference.lua.

Usage: python3 -I scripts/characters/gait_reference.py DIRECTORY walk=07_01,07_02 jog=35_17,35_18

The takes stay outside the repository. docs/gangreferenzen.md names their source, licence and the chosen takes.
Angles are in degrees, ways in centimetres. A cycle starts as the left heel lands.
"""
import sys
from pathlib import Path

import numpy as np

sys.path.append(str(Path(__file__).parent))

from gait_bvh import read_positions

FPS = 120
METRES = 0.0254 / 0.45  # published scale of the database
SAMPLES = 40
MIRRORED = {"pelvisYaw", "pelvisRoll", "shoulderYaw", "hipSide"}  # change sign when left and right swap
DRIFTING = {"hipUp", "hipSide"}
SIDES = {"L": "Left", "R": "Right"}


def smooth(track, cutoff=12):
    """Remove everything above the cutoff frequency without shifting the phase."""
    reach = np.arange(-60, 61)
    window = np.sinc(2 * cutoff / FPS * reach) * np.hamming(len(reach))
    window /= window.sum()
    padded = np.concatenate([2 * track[:1] - track[60:0:-1], track, 2 * track[-1:] - track[-2:-62:-1]])
    return np.stack([np.convolve(column, window, "valid") for column in padded.T], axis=1)


def travel(hips):
    """Return the steady path below the hips, its direction and its speed."""
    frames = np.arange(len(hips))
    path = np.stack([np.polyval(np.polyfit(frames, column, 3), frames) for column in hips.T], axis=1)
    velocity = np.gradient(path, axis=0) * FPS
    velocity[:, 1] = 0
    speed = np.linalg.norm(velocity, axis=1)
    return path, velocity / np.maximum(speed, 1e-6)[:, None], speed


def angle(opposite, adjacent):
    return np.degrees(np.arctan2(opposite, adjacent))


def measure(positions):
    """Return every curve of a take and the speed for each frame."""
    path, ahead, speed = travel(positions["Hips"])
    right = np.stack([-ahead[:, 2], np.zeros(len(ahead)), ahead[:, 0]], axis=1)
    along = {name: np.sum((track - path) * ahead, axis=1) for name, track in positions.items()}
    across = {name: np.sum((track - path) * right, axis=1) for name, track in positions.items()}
    height = {name: track[:, 1] for name, track in positions.items()}

    def limb(upper, lower):
        return angle(along[lower] - along[upper], height[upper] - height[lower])

    def line(name, difference):
        return angle(difference[f"Right{name}"] - difference[f"Left{name}"], across[f"Right{name}"] - across[f"Left{name}"])

    curves = {
        "pelvisYaw": line("UpLeg", along), "pelvisRoll": line("UpLeg", height), "shoulderYaw": line("Arm", along),
        "trunk": -limb("Neck", "Hips"), "hipUp": height["Hips"] * 100, "hipSide": across["Hips"] * 100,
    }
    for side, name in SIDES.items():
        curves[f"thigh{side}"] = limb(f"{name}UpLeg", f"{name}Leg")
        curves[f"knee{side}"] = curves[f"thigh{side}"] - limb(f"{name}Leg", f"{name}Foot")
        curves[f"arm{side}"] = limb(f"{name}Arm", f"{name}ForeArm")
        curves[f"elbow{side}"] = limb(f"{name}ForeArm", f"{name}Hand") - curves[f"arm{side}"]
    return curves, speed


def landings(positions, name, speed):
    """Return the frames at which a foot comes to rest: its slowest part nearly stands still."""
    parts = [np.linalg.norm(np.gradient(positions[f"{name}{part}"], axis=0), axis=1) for part in ("Foot", "ToeBase")]
    resting = np.minimum(*parts) * FPS < 0.28 * speed + 0.12
    return [i for i in range(3, len(resting) - 3) if resting[i:i + 3].all() and not resting[i - 3:i].any()]


def opposite(name):
    return name[:-1] + {"L": "R", "R": "L"}[name[-1]] if name[-1] in SIDES else name


def cut(curves, start, end, side):
    """Sample one stride. Strides of the right foot are mirrored, slow drift is taken out."""
    frames, times = np.arange(len(curves["hipUp"])), np.linspace(start, end, SAMPLES + 1)
    stride = {}
    for name in curves:
        curve = np.interp(times, frames, curves[opposite(name) if side == "R" else name])
        if name in DRIFTING:
            curve = curve - np.linspace(curve[0], curve[-1], SAMPLES + 1)
            curve = curve - curve[:-1].mean()
        stride[name] = curve[:-1] * (-1 if side == "R" and name in MIRRORED else 1)
    return stride


def strides(path):
    """Return the curves and speeds of all complete strides of a take."""
    positions = {name: smooth(track) * METRES for name, track in read_positions(path).items()}
    curves, speed = measure(positions)
    found = []
    for side, name in SIDES.items():
        landed = landings(positions, name, speed)
        for start, end in zip(landed, landed[1:]):
            if 0.45 < (end - start) / FPS < 1.8:
                found.append((cut(curves, start, end, side), speed[start:end].mean()))
    return found


def mean(curves):
    return {name: np.mean([curve[name] for curve in curves], axis=0) for name in curves[0]}


def fold(curves):
    """Average both halves of a cycle, as the right side repeats the left one half a cycle later."""
    folded = {}
    for name, curve in curves.items():
        if name[-1] == "R":
            continue
        other = np.roll(curves[opposite(name)], -SAMPLES // 2) * (-1 if name in MIRRORED else 1)
        folded[name.removesuffix("L")] = (curve + other) / 2
    return folded


def describe(name, curve):
    """Write the harmonic that carries the movement the way the Lua reference does."""
    wave = 2 if name in {"hipUp", "trunk"} else 1
    harmonic = np.fft.rfft(curve)[wave] / len(curve) * 2
    peak = -np.angle(harmonic) / (2 * np.pi * wave) % (1 / wave)
    return f"{name:12} wave = {wave}, size = {abs(harmonic):.1f}, peak = {peak:.2f}, mean = {curve.mean():.1f}"


def report(directory, group, takes):
    measured = {take: strides(directory / f"{take}.bvh") for take in takes}
    used = {take: found for take, found in measured.items() if found}
    speeds = [speed for found in used.values() for _, speed in found]
    print(f"{group}: {len(used)} takes, {len(speeds)} strides, {np.mean(speeds):.2f} m/s")
    for name, curve in mean([fold(mean([curves for curves, _ in found])) for found in used.values()]).items():
        print("  " + describe(name, curve))


def main():
    directory = Path(sys.argv[1])
    for argument in sys.argv[2:]:
        group, takes = argument.split("=")
        report(directory, group, takes.split(","))


if __name__ == "__main__":
    main()
