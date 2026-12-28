"""Read the joint positions of a BVH take."""
from dataclasses import dataclass, field

import numpy as np

AXES = "XYZ"


@dataclass
class Joint:
    name: str
    parent: str | None
    offset: np.ndarray | None = None
    channels: list[str] = field(default_factory=list)


def read_skeleton(lines):
    """Return the joints in file order, parents first, and the index of the MOTION line."""
    joints, open_joints, name = [], [], None
    for index, line in enumerate(lines):
        match line.split():
            case ["MOTION", *_]:
                return joints, index
            case ["ROOT" | "JOINT", name]:
                pass
            case ["End", _]:
                name = f"{open_joints[-1].name}End"
            case ["{"]:
                parent = open_joints[-1].name if open_joints else None
                joints.append(Joint(name, parent))
                open_joints.append(joints[-1])
            case ["}"]:
                open_joints.pop()
            case ["OFFSET", *numbers]:
                open_joints[-1].offset = np.array(numbers, dtype=float)
            case ["CHANNELS", _, *channels]:
                open_joints[-1].channels = channels
    raise ValueError("The take has no motion")


def turn(axis, degrees):
    """Return one rotation matrix around a main axis for every frame."""
    angle = np.radians(degrees)
    matrix = np.tile(np.eye(3), (len(angle), 1, 1))
    u, v = (axis + 1) % 3, (axis + 2) % 3
    matrix[:, u, u] = matrix[:, v, v] = np.cos(angle)
    matrix[:, v, u] = np.sin(angle)
    matrix[:, u, v] = -np.sin(angle)
    return matrix


def read_positions(path):
    """Return the world position of every joint for every frame, without the T-pose of the first frame."""
    lines = path.read_text().splitlines()
    joints, motion = read_skeleton(lines)
    frames = np.array([line.split() for line in lines[motion + 3:] if line.strip()], dtype=float)[1:]
    values = iter(frames.T)
    rotations, positions = {}, {}
    for joint in joints:
        rotation = np.tile(np.eye(3), (len(frames), 1, 1))
        position = np.tile(joint.offset, (len(frames), 1))
        for channel in joint.channels:
            axis = AXES.index(channel[0])
            if channel.endswith("position"):
                position[:, axis] += next(values)
            else:
                rotation = rotation @ turn(axis, next(values))
        if joint.parent:
            above = rotations[joint.parent]
            position = positions[joint.parent] + np.einsum("nij,nj->ni", above, position)
            rotation = above @ rotation
        rotations[joint.name], positions[joint.name] = rotation, position
    return positions
