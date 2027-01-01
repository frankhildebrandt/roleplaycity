"""Cut the original 48 kHz takes into compact mono game effects. Requires NumPy."""

import argparse
import wave
from pathlib import Path

import numpy as np

import steps

RATE = 24000
SPLASHES = {
    "wet": ("bewegung", (0.711, 1.36, 1.96, 2.53, 3.09, 3.69, 4.28)),
}
SHOTS = {
    "open": ("tueren", 0.465, 1.93),
    "close": ("tueren", 3.78, 4.98),
    "car": ("tueren", 7.5, 8.82),
    "coins": ("tueren", 11.97, 12.54),
    "bag": ("dinge", 0.294, 0.93),
    "zip": ("dinge", 1.18, 1.798),
    "take": ("dinge", 9.483, 10.105),
    "drop": ("dinge", 7.999, 8.74),
    "cap": ("dinge", 16.079, 16.545),
    "tap": ("dinge", 17.036, 17.401),
    "start": ("motor", 0.46, 2.72),
    "brake": ("reifen", 5.425, 6.068),
}
# Keep the loops at different lengths so they rarely meet at the same instant.
LOOPS = {
    "surf": ("brandung", 0.1, 18.8, 1.05),
    "wind": ("wetter", 0.4, 12.90, 1.12),
    "rain": ("wetter", 13.72, 24.7, 1.52),
    "idle": ("motor", 3.2, 8.62, 0.38),
    "engine": ("reifen", 12.72, 18.10, 0.24),
    "road": ("reifen", 6.32, 12.02, 0.42),
}


def read(path):
    with wave.open(str(path), "rb") as wav:
        if wav.getframerate() != RATE * 2 or wav.getsampwidth() != 2:
            raise ValueError(f"{path} requires 48 kHz signed 16-bit PCM")
        samples = np.frombuffer(wav.readframes(wav.getnframes()), dtype="<i2")
        mono = samples.reshape(-1, wav.getnchannels()).mean(axis=1) / 32768
    # Anti-alias before halving the sample rate.
    lowpass = np.sinc(0.45 * np.arange(-48, 49)) * np.hanning(97)
    return np.convolve(mono, lowpass / lowpass.sum(), mode="same")[::2]


def cut(take, start, end, overlap=0):
    if not 0 <= start < end <= len(take) / RATE:
        raise ValueError(f"Bad cue {start}..{end}")
    clip = take[round(start * RATE):round(end * RATE)]
    clip = clip - clip.mean()
    if overlap:
        n = round(overlap * RATE)
        angle = np.linspace(0, np.pi / 2, n)
        clip[-n:] = clip[-n:] * np.cos(angle) + clip[:n] * np.sin(angle)
        clip = clip[n:]
    else:
        fade = 96 if end - start < 0.4 else 504
        clip[:fade] *= np.linspace(0, 1, fade)
        n = min(len(clip) // 3, 2880)
        clip[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    return clip


def render(folder, name, clip):
    # Match the most audible 40 ms rather than amplifying the silence in short takes.
    frames = clip[:len(clip) // 960 * 960].reshape(-1, 960)
    loud = np.sqrt((frames * frames).mean(axis=1)).max()
    peak = np.max(np.abs(clip))
    if not peak or not loud:
        raise ValueError(f"Silent effect {name}")
    samples = np.rint(clip * min(0.15 / loud, 0.76 / peak) * 32767)
    with wave.open(str(folder / f"{name}.wav"), "wb") as wav:
        wav.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        wav.writeframes(samples.astype("<i2").tobytes())


def electric():
    """Make a looping traction motor effect with winding noise and a faint gear whine."""
    count = 3 * RATE
    angle = np.arange(count) * (2 * np.pi / count)
    shaft = 387 * angle + 0.4 * np.sin(angle * 4) + 0.11 * np.sin(angle * 19)
    rotor = np.sin(2 * shaft) + 0.28 * np.sin(7 * shaft) + 0.19 * np.sin(11 * shaft)
    bins = np.fft.rfftfreq(count, 1 / RATE)
    air = np.fft.rfft(np.random.default_rng(42).standard_normal(count))
    air *= np.exp(-((bins - 860) / 520) ** 2) * np.minimum(bins / 260, 1)
    return 0.38 * rotor + np.fft.irfft(air)


def thunder(seconds, spread, dull, seed):
    """Add up the shocks of a jagged bolt, whose parts arrive one after the other, and the echo of the land.

    The spread is the time between the nearest and the farthest part. Air takes the high tones on a long way,
    dull is the cutoff in hertz.
    """
    random = np.random.default_rng(seed)
    count = round(seconds * RATE)
    shocks = np.zeros(count)
    arrivals = np.sort(spread * random.random(260) ** 1.7)
    for claps in (0.0, 0.31 * spread, 0.62 * spread):
        arrivals = np.concatenate([arrivals, claps + 0.05 * random.random(30)])
    for start in arrivals:
        width = round(RATE * random.uniform(0.004, 0.016))
        at = round(start * RATE)
        wave_ = np.linspace(1, -1, width) * random.uniform(0.2, 1) * np.exp(-1.6 * start / spread)
        shocks[at:at + width] += wave_[:max(0, count - at)]
    moments = np.arange(count) / RATE
    bins = np.fft.rfftfreq(2 * count, 1 / RATE)
    echo = random.standard_normal(count) * np.exp(-moments * 5 / seconds) * np.minimum(moments / 0.02, 1)
    rolling = np.fft.irfft(np.fft.rfft(shocks, 2 * count) * np.fft.rfft(echo, 2 * count))[:count]
    tone = 1 / (1 + (bins / dull) ** 2) * np.minimum(bins / 30, 1)
    direct = np.fft.irfft(np.fft.rfft(shocks, 2 * count) * tone)[:count]
    rolling = np.fft.irfft(np.fft.rfft(rolling, 2 * count) * tone / (1 + bins / 90))[:count]
    clip = direct / np.max(np.abs(direct)) + 1.3 * rolling / np.max(np.abs(rolling))
    return clip * np.minimum((seconds - moments) / (0.4 * seconds), 1) ** 2


def alarm():
    """Ten alternating beeps of a walk-through metal detector, as long as its lamps flash."""
    moments = np.arange(round(3.2 * RATE)) / RATE
    beat, inside = np.divmod(moments, 1 / 3)
    pitch = np.where(beat % 2 == 0, 1240.0, 985.0)
    tone = sum(np.sin(2 * np.pi * n * pitch * inside) / n ** 1.4 for n in (1, 3, 5))
    return tone * np.clip(np.minimum(inside / 0.006, (0.207 - inside) / 0.012), 0, 1)


def horn():
    """Two turns of the horns on an ambulance, a fourth apart. Both pitches end on a full wave, so the loop is seamless."""
    moments = np.arange(round(1.6 * RATE)) / RATE
    beat, inside = np.divmod(moments, 0.8)
    pitch = np.where(beat == 0, 440.0, 585.0)
    tone = sum(np.sin(2 * np.pi * n * pitch * inside + 0.4 * n) * np.exp(-((n - 3.5) / 5) ** 2) for n in range(1, 13))
    beating = 1 + 0.12 * np.sin(2 * np.pi * 6.25 * inside)
    return tone * beating * np.minimum(np.minimum(inside / 0.03, (0.8 - inside) / 0.03), 1)


def melody(seconds, notes, partials, ring, swell=0.004):
    """Strike small bells or bars one after the other. Each note names its start, its pitch in hertz and its strength.

    Partials name a multiple of the pitch, a strength and how much faster than the note it dies away.
    """
    moments = np.arange(round(seconds * RATE)) / RATE
    clip = np.zeros(len(moments))
    for start, pitch, strength in notes:
        after = np.maximum(moments - start, 0)
        for multiple, share, haste in partials:
            tone = np.sin(2 * np.pi * pitch * multiple * after) * np.exp(-after * haste / ring)
            clip += strength * share * tone * np.minimum(after / swell, 1)
    return clip * np.minimum((seconds - moments) / 0.05, 1)


BELL = [(1, 1.0, 1.0), (2.76, 0.45, 2.2), (5.4, 0.2, 4.0)]
BAR = [(1, 1.0, 1.0), (4, 0.3, 3.0), (9.2, 0.08, 6.0)]
REED = [(1, 1.0, 1.0), (2, 0.5, 1.2), (3, 0.36, 1.4), (4, 0.16, 1.8)]


def carillon():
    """Play a short rising and falling phrase on the bells of the quay, then rest."""
    phrase = [(0, 784, 1), (0.22, 988, 0.9), (0.44, 1175, 0.9), (0.66, 1568, 1), (1.1, 1319, 0.9), (1.32, 1175, 0.8),
              (1.54, 988, 0.9)]
    return melody(3.4, phrase, BELL, 0.42)


def disco():
    """Jump between two chords on short reeds above a bouncing bass."""
    notes = []
    for bar, chord in enumerate(((440, 523, 659), (392, 494, 587))):
        for step in range(8):
            at = bar + step * 0.125
            notes.append((at, chord[(step * 2) % 3] * (2 if step % 4 == 3 else 1), 0.8))
            if step % 2 == 0:
                notes.append((at, chord[0] / (4 if step % 4 == 0 else 2), 1.0))
    return melody(3.0, notes, REED, 0.09)


def gull():
    """Let a gull laugh in falling, slightly hoarse calls."""
    moments = np.arange(round(3.0 * RATE)) / RATE
    clip = np.zeros(len(moments))
    for start, length, pitch, strength in ((0, 0.42, 1240, 1), (0.5, 0.3, 1330, 0.9), (0.86, 0.22, 1290, 0.8),
                                           (1.12, 0.2, 1230, 0.7), (1.36, 0.2, 1160, 0.55)):
        inside = np.clip((moments - start) / length, 0, 1)
        glide = pitch * (1 + 0.16 * np.sin(np.pi * np.minimum(inside * 1.6, 1)) - 0.24 * inside)
        phase = 2 * np.pi * np.cumsum(glide * ((inside > 0) & (inside < 1))) / RATE
        call = sum(np.sin(n * phase) / n for n in (1, 2, 3, 4)) * (1 + 0.35 * np.sin(2 * np.pi * 46 * moments))
        clip += strength * call * np.sin(np.pi * inside) ** 0.6
    return clip


def telephone():
    """Ring two brass bells with a clapper, twice, as an old desk telephone does."""
    notes = [(start + i * 0.05, 1050 if i % 2 else 1270, 0.8) for start in (0, 0.62) for i in range(8)]
    return melody(3.0, notes, BELL, 0.16, 0.001)


def ping():
    """Announce a message with two bars a fourth apart."""
    return melody(0.7, [(0, 1175, 0.8), (0.09, 1568, 1)], BAR, 0.14, 0.002)


def buzzer():
    """Wake somebody up: four quick beeps, three times."""
    notes = [(group * 0.9 + i * 0.13, 1865, 1) for group in range(3) for i in range(4)]
    return melody(2.8, notes, REED, 0.05)


def hum(seconds, bands, seed):
    """Fill narrow bands with noise. The spectrum is periodic, so the clip loops without a seam.

    Each band names its middle and width in hertz and its strength.
    """
    count = round(seconds * RATE)
    bins = np.fft.rfftfreq(count, 1 / RATE)
    random = np.random.default_rng(seed)
    clip = np.zeros(count)
    for middle, width, strength in bands:
        noise = np.fft.rfft(random.standard_normal(count)) * np.exp(-((bins - middle) / width) ** 2)
        part = np.fft.irfft(noise, count)
        clip += strength * part / np.sqrt((part * part).mean())
    return clip


def burst(seconds, attack, decay, bands, seed):
    """Let a band of noise start at once and die away."""
    clip = hum(seconds, bands, seed)
    moments = np.arange(len(clip)) / RATE
    return clip * np.minimum(moments / attack, 1) * np.exp(-moments / decay) * np.minimum((seconds - moments) / 0.03, 1)


def vent():
    """Release the pressure of a turbo. The air flutters while it escapes."""
    clip = burst(0.62, 0.012, 0.15, [(2600, 1100, 1.0), (5200, 1800, 0.6)], 3)
    moments = np.arange(len(clip)) / RATE
    return clip * (0.62 + 0.38 * np.cos(2 * np.pi * (31 * moments - 14 * moments ** 2)))


def crash():
    """Fold sheet metal. A dull blow comes first, then panels ring and glass falls."""
    clip = burst(1.3, 0.002, 0.07, [(110, 90, 1.5), (650, 500, 0.9), (2400, 1500, 0.5)], 5)
    moments = np.arange(len(clip)) / RATE
    random = np.random.default_rng(6)
    for pitch in (312, 471, 703, 1130, 1690):
        clip += 0.24 * np.sin(2 * np.pi * pitch * moments + random.uniform(0, 6)) * np.exp(-moments / random.uniform(0.09, 0.3))
    for start in 0.12 + 0.75 * random.random(34) ** 1.4:
        after = np.maximum(moments - start, 0)
        ring = np.sin(2 * np.pi * random.uniform(3400, 8200) * after) * np.exp(-after / 0.018)
        clip += random.uniform(0.05, 0.22) * ring * (moments >= start)
    return clip * np.minimum((1.3 - moments) / 0.2, 1)


def swing():
    """Let a band of air noise rise and fall in pitch and loudness as a stick passes."""
    count = round(0.34 * RATE)
    moments = np.linspace(0, 1, count)
    air = np.random.default_rng(23).standard_normal(count)
    pass_ = np.exp(-((moments - 0.52) / 0.17) ** 2)
    low = high = 0.0
    clip = np.empty(count)
    for i, tone in enumerate(2 * np.sin(np.pi * (380 + 1250 * pass_) / RATE)):
        low += tone * high
        high += tone * (air[i] - low - 0.55 * high)
        clip[i] = high
    return clip * pass_ * np.minimum((1 - moments) / 0.1, 1)


def blow():
    """Strike cloth and body: a falling low tone, a dull slap and nothing that rings on."""
    count = round(0.30 * RATE)
    moments = np.arange(count) / RATE
    drop = np.sin(2 * np.pi * (62 * moments + 1.9 * (1 - np.exp(-moments * 38))))
    slap = np.random.default_rng(31).standard_normal(count)
    slap = np.convolve(slap, np.hanning(17) / np.hanning(17).sum(), mode="same")
    return (drop * np.exp(-moments * 24) + 0.9 * slap * np.exp(-moments * 62)) * np.minimum(moments / 0.0015, 1)


def shot():
    """Add the sharp shock of a muzzle to its rolling echo between houses."""
    count = round(1.25 * RATE)
    moments = np.arange(count) / RATE
    random = np.random.default_rng(47)
    noise = random.standard_normal(count)
    bins = np.fft.rfftfreq(count, 1 / RATE)
    dull = np.fft.irfft(np.fft.rfft(random.standard_normal(count)) / (1 + (bins / 520) ** 2), count)
    dull /= np.max(np.abs(dull))
    shock = noise * np.exp(-moments * 95) + 1.6 * np.sin(2 * np.pi * 88 * moments) * np.exp(-moments * 30)
    echo = dull * (np.exp(-moments * 7.5) + 0.5 * np.exp(-((moments - 0.21) / 0.05) ** 2))
    return (shock + 0.9 * echo) * np.minimum((1.25 - moments) / 0.3, 1)


# Effects that need no recording.
CALCULATED = {
    "alarm": alarm,
    "horn": horn,
    "electric": electric,
    "crack": lambda: thunder(4.5, 0.9, 1800, 7),
    "thunder": lambda: thunder(8.0, 3.4, 420, 11),
    "squeal": lambda: hum(2.6, [(930, 24, 1.0), (1240, 34, 0.7), (1870, 48, 0.42), (2790, 90, 0.16), (1500, 900, 0.2)], 12),
    "turbo": lambda: hum(2.2, [(3150, 16, 1.0), (6300, 40, 0.2), (3150, 900, 0.22)], 13),
    "nitro": lambda: hum(2.4, [(5200, 2600, 1.0), (1500, 700, 0.45), (190, 90, 0.5)], 14),
    "vent": vent,
    "pop": lambda: burst(0.3, 0.001, 0.035, [(150, 110, 1.5), (900, 700, 0.8), (3200, 1800, 0.35)], 15),
    "crash": crash,
    "swing": swing,
    "blow": blow,
    "shot": shot,
    "ringmoewe": gull,
    "ringkai": carillon,
    "ringdisko": disco,
    "ringklassik": telephone,
    "ping": ping,
    "wecker": buzzer,
}


def walk(takes, folder, names=steps.CUES):
    """Cut the steps, without the rumble below them and without the ticks a muffled sole would not make."""
    for name in names:
        take = read(takes / f"{name}.wav")
        bins = np.fft.rfftfreq(len(take), 1 / RATE)
        tone = bins ** 4 / (bins ** 4 + 60 ** 4)
        for sole, cutoff in steps.MUFFLED.items():
            if name.startswith(sole):
                tone = tone / (1 + (bins / cutoff) ** 2)
        take = np.fft.irfft(np.fft.rfft(take) * tone, len(take))
        for i, cue in enumerate(steps.CUES[name], 1):
            render(folder, f"{name}{i}", cut(take, *cue))


def bake(files, folder):
    for name, make in CALCULATED.items():
        render(folder, name, make())
    source = {key: read(path) for key, path in files.items()}
    for material, (key, cues) in SPLASHES.items():
        for i, t in enumerate(cues, 1):
            render(folder, f"{material}{i}", cut(source[key], t - 0.017, t + 0.35))
    for name, (key, *cues) in {**SHOTS, **LOOPS}.items():
        render(folder, name, cut(source[key], *cues))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("takes", type=Path, help="directory with the original WAVs named by take")
    parser.add_argument("--steps", action="store_true", help="cut only the step takes present in the directory")
    parser.add_argument("--out", type=Path, default=Path("assets/sounds"))
    args = parser.parse_args()
    args.out.mkdir(exist_ok=True, parents=True)
    if args.steps:
        present = [name for name in steps.CUES if (args.takes / f"{name}.wav").is_file()]
        if not present:
            parser.error("No step takes found")
        walk(args.takes, args.out, present)
        parser.exit()
    walk(args.takes, args.out)
    names = {src[0] for src in {**SPLASHES, **SHOTS, **LOOPS}.values()}
    bake({name: args.takes / f"{name}.wav" for name in names}, args.out)
