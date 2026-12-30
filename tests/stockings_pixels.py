"""Compare screenshots from stockings_graphics.lua without a machine-specific golden image."""

import argparse
from pathlib import Path

import numpy as np
from PIL import Image


def interior(mask):
    """Leave three logical pixels for filtered edges on both standard and HiDPI screens."""
    radius = max(1, round(3 * len(mask) / 900))
    for axis in (0, 1):
        mask = np.logical_and.reduce([np.roll(mask, i, axis) for i in range(-radius, radius + 1)])
    return mask


def shin_contrast(plain, ink):
    """Measure tattoo contrast between the cuff and the reinforced foot on both bodies."""
    delta = np.abs(plain.astype(float) - ink).max(axis=2)
    rows = np.vsplit(delta, 2)
    values = []
    for row in rows:
        shins = row[int(len(row) * 0.41):int(len(row) * 0.73)]
        values.append([tile.mean() for tile in np.hsplit(shins, 4)])
    return np.array(values)


def unchanged(a, b, message):
    """Permit isolated one- or two-level rounding differences in an 8-bit render."""
    error = np.abs(a.astype(np.int16) - b).max(axis=-1)
    assert error.max() <= 2 and error.mean() < 0.0001, message


def check_yarn(read, body):
    """The upper pattern bits and the second sampler must both survive an outfit change."""
    samples = []
    for page in range(1, 5):
        for row in np.vsplit(read(f"yarn-{body}-{page}"), 2):
            for example in np.hsplit(row, 6):
                h, w = example.shape[:2]
                calf = example[h*2//5:h*5//6:3, w//8:7*w//8:3]
                samples.append(calf.astype(np.int16))
    for i, current in enumerate(samples, 17):
        for j, previous in enumerate(samples[:i-17], 17):
            contrast = np.abs(current - previous).max(axis=2)
            assert np.mean(contrast > 12) > 0.015, f"Indistinguishable yarn {body} / {i} and {j}"


def check_motifs(sheet):
    """Find both ears and embroidery on the front of each leg above the knee."""
    for cat, row in zip((True, False), np.vsplit(sheet, 2)):
        front = np.hsplit(row, 2)[0]
        h, w = front.shape[:2]
        for leg in np.hsplit(front[h//3:2*h//3, w//4:-w//4], 2):
            red, green, blue = leg.transpose(2, 0, 1)
            thread = (leg.min(axis=2) >= 128) & (np.ptp(leg, axis=2) < 30)
            assert thread.mean() > 0.002, "Missing embroidery"
            if cat:
                pink = (red > 140) & (green > 74) & (blue > green) & (red > 1.15 * green)
                assert pink.mean() > 0.001, "Missing pink ear lining"
            else:
                assert np.ptp(np.where(thread)[0]) > len(leg) / 2, "Missing long cross stitch"


def check(folder):
    def read(name):
        with Image.open(folder / f"stockings-{name}.png") as image:
            return np.asarray(image)[:, :, :3]

    for body in (1, 2):
        check_yarn(read, body)
        check_motifs(read(f"overknees-{body}"))
    reference, reference_ink = read("reference"), read("reference-ink")
    worn, worn_ink = read("worn"), read("worn-ink")
    tattoo = np.abs(reference.astype(np.int16) - reference_ink).max(axis=2) > 2
    cloth = np.abs(reference.astype(np.int16) - worn).max(axis=2) > 2
    exposed, covered = interior(~cloth), interior(cloth)
    unchanged(worn_ink[exposed], reference_ink[exposed], "Skin or exposed tattoo changed")
    unchanged(worn_ink[covered], worn[covered], "Ink visible through fabric")

    for row in np.vsplit(cloth, 2):
        short, knee, lace, straps = np.hsplit(row, 4)
        assert not short[:len(short) // 2].any(), "Short sock affected the knee"
        assert short.sum() < knee.sum() < straps.sum() < lace.sum()
    for area in (exposed, covered):
        for row in np.vsplit(area & tattoo, 2):
            assert all(tile.sum() > 100 for tile in np.hsplit(row, 4)), "Missing reference tattoo"
    contrast = shin_contrast(read("sheer"), read("sheer-ink")) / shin_contrast(reference, reference_ink)
    assert np.allclose(contrast[:, :2], [0.57, 0.79], atol=0.05), contrast
    fine, coarse = contrast[:, 2:].T
    assert ((0.35 < fine) & (fine < coarse) & (coarse < 0.99)).all(), contrast
    plain, ink = read("high"), read("high-ink")
    unchanged(np.hsplit(plain, 4)[1], np.hsplit(ink, 4)[1], "Ink leaked through the extra-high welt")
    for row in np.vsplit(np.abs(plain.astype(np.int16) - ink).max(axis=2) > 2, 2):
        thigh, _, net, moon = np.hsplit(row, 4)
        assert thigh.any() and net.any() and moon.any(), "Missing exposed ink or ink beneath sheer styles"
    print(f"PASS stockings | {(exposed & tattoo).sum()} exposed ink pixels, {(covered & tattoo).sum()} covered")
    print("Tattoo contrast through sheers, fine mesh and coarse mesh", contrast.round(3).tolist())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?", default=Path("build"))
    check(parser.parse_args().folder)
