"""Puts the pictures of check3d rundgang on contact sheets, one row with four directions per place."""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

WIDTH, HEIGHT, GAP, ROWS = 480, 270, 4, 5


def places(folder: Path) -> list[tuple[str, list[Path]]]:
    rows: dict[str, dict[int, Path]] = {}
    for picture in sorted(folder.glob("*.png"), key=lambda p: p.stat().st_mtime):
        name, hour, direction = picture.stem.rsplit("-", 2)
        rows.setdefault(f"{name} {hour}", {})[int(direction)] = picture
    return [(name, [views[i] for i in range(4)]) for name, views in rows.items() if len(views) == 4]


def sheet(rows: list[tuple[str, list[Path]]]) -> Image.Image:
    image = Image.new("RGB", (WIDTH * 4, (HEIGHT + GAP) * len(rows)))
    draw = ImageDraw.Draw(image)
    for row, (name, views) in enumerate(rows):
        top = row * (HEIGHT + GAP)
        for column, view in enumerate(views):
            picture = Image.open(view).convert("RGB").resize((WIDTH, HEIGHT), Image.Resampling.LANCZOS)
            image.paste(picture, (column * WIDTH, top))
        draw.rectangle((0, top, 170, top + 14), fill="black")
        draw.text((4, top + 1), name, fill="white")
    return image


def main() -> None:
    if len(sys.argv) != 3:
        sys.exit("Usage: arrivals_sheet.py <pictures> <sheets>")
    found, output = places(Path(sys.argv[1])), Path(sys.argv[2])
    output.mkdir(parents=True, exist_ok=True)
    for start in range(0, len(found), ROWS):
        sheet(found[start:start + ROWS]).save(output / f"bogen-{start // ROWS:02d}.jpg", quality=88)
    print(len(found), "places")


if __name__ == "__main__":
    main()
