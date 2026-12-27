"""Wrap the PNG renditions from sips in a multi-size Windows ICO directory."""

import struct
import sys
from pathlib import Path


def pack(source: Path, destination: Path) -> None:
    icons = sorted((int(path.stem), path.read_bytes()) for path in source.glob("*.png"))
    directory = bytearray(struct.pack("<HHH", 0, 1, len(icons)))
    images = bytearray()
    offset = len(directory) + 16 * len(icons)
    for size, data in icons:
        edge = 0 if size == 256 else size
        directory.extend(struct.pack("<4B2H2I", edge, edge, 0, 0, 1, 32, len(data), offset + len(images)))
        images.extend(data)
    destination.write_bytes(directory + images)


if __name__ == "__main__":
    pack(Path(sys.argv[1]), Path(sys.argv[2]))
