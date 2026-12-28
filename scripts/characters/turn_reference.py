"""Compare turning steps and shoulder lead in public CMU BVH takes."""
import sys
from pathlib import Path

import numpy as np
from gait_reference import FPS, METRES, read_positions, smooth


def heading(position, joint):
    """Estimate the horizontal orientation from the corresponding left and right joints."""
    right = position["Right" + joint] - position["Left" + joint]
    return np.degrees(np.unwrap(np.arctan2(-right[:, 2], right[:, 0])))


def inspect(path):
    position = {key: smooth(v, 5) * METRES for key, v in read_positions(path).items()}
    hips, shoulders = (heading(position, part) for part in ("UpLeg", "Arm"))
    lead = (shoulders - hips + 180) % 360 - 180
    speed = np.linalg.norm(np.gradient(position["Hips"][:, [0, 2]], axis=0), axis=1) * FPS
    angular = np.gradient(hips) * FPS
    turn = np.argmax(abs(angular))
    print(
        f"{path.stem} | yaw {hips[-1] - hips[0]:+.0f} deg | peak {angular[turn]:+.0f} deg/s "
        f"at {turn / FPS:.2f} s | shoulder lead {lead[turn]:+.1f} deg | "
        f"speed at peak {speed[turn]:.1f} m/s | top speed {max(speed):.1f} m/s"
    )


if __name__ == "__main__":
    for take in sys.argv[1:]:
        inspect(Path(take))
