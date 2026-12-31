"""Original Foley for the six roaming kings in chapter order.

Run python authoring/patrol_foley.py [--out PATH] from the repository root.
Each arrival leaves the first wind-up free. An independent, much shorter
impact belongs to a damaging footprint, not to the start of the animation.
All sources are built here using the project's seeded synthesis toolkit.
"""
import argparse
from pathlib import Path
import wave

import numpy as np

from vault_foley import OUT, RATE, Take


def draw_in(f, at, duration, low, high, weight):
    """A reversed airflow burst ending on a contact, with no leading click."""
    wind = Take(int(f.rng.integers(1, 10000)), False)
    wind.air(0, duration, high, low, weight, .009)
    start = round(RATE * at)
    f.samples[start:start+wind.last] += wind.samples[:wind.last][::-1]
    f.last = max(f.last, start + wind.last)


def rasp(f, at, span, count, freq, weight):
    """Unequal gaps between the teeth of a closing or opening wheel."""
    for j in range(count):
        u = j / count
        when = at + span * (1. - (1. - u)**1.61)
        hz = freq * (.67 + u) * f.rng.uniform(.923, 1.182)
        f.layer(when, .074 - u * .041, .001, weight * (.62 + u*.55),
                hz, hz * .621, .364)
        f.layer(when, .078, .0011, weight * .154, hz * 1.94, hz * 1.61)


def crack(f, at, hz, weight):
    f.air(at, .092, hz, hz * .14, weight, .001)
    f.layer(at+.002, .14, .002, weight * .29, 290., 85., 0., .042)


def entrance(i):
    f = Take(101+i, True)
    if i == 0:
        # Two cloven hoofprints, ridges of ice snapping, frost on antlers.
        f.tap(0, 264, .84, .159)
        f.air(0, .231, 3540, 456, .71, .013)
        f.tap(.079, 182, .802, .21)
        f.splinters(.078, 13, .212, .725)
        f.metallic(.134, 1427, .637, .461)
        f.air(.116, .675, 573, 3811, 1.52, .149)
        f.layer(.159, .583, .077, .394, 847, 2268, .097)
        f.air(.251, .542, 2093, 133, 1.08, .09)
        f.splinters(.336, 10, .273, .302)
    elif i == 1:
        # A hen's double wingbeat. The tail spokes unfurl in a quick rattle.
        f.air(0, .212, 1391, 128, 1.78, .011)
        f.air(.051, .226, 2935, 337, 1.36, .024)
        f.tap(.098, 524, .594, .133)
        f.air(.121, .517, 624, 3114, 1.29, .065)
        rasp(f, .133, .258, 21, 1725, .77)
        f.layer(.159, .468, .065, .521, 1014, 487, .082)
        f.air(.378, .43, 3396, 427, 1.423, .013)
        f.layer(.381, .397, .012, .511, 316, 121, .343)
    elif i == 2:
        # A furnace door scrapes open, a short intake, then the coals roar.
        f.metallic(0, 386, .928, .286)
        f.tap(.021, 225, .922, .181)
        draw_in(f, 0, .25, 174, 1164, 1.63)
        f.air(.226, .711, 523, 67, 2.031, .027)
        f.layer(.229, .629, .014, .69, 189, 53, .213)
        f.layer(.218, .694, .061, .612, 653, 156, .134)
        f.air(.241, .462, 2517, 312, 1.021, .018)
        f.splinters(.28, 22, .412, .784, False)
        f.splinters(.429, 11, .294, .48)
    elif i == 3:
        # A hull cracks and takes a wave over the bow. The last spray falls.
        crack(f, 0, 2658, 1.172)
        f.layer(.002, .462, .008, .776, 174, 71, .381)
        f.layer(.011, .421, .023, .413, 415, 186, .166)
        f.tap(.064, 142, 1.162, .227)
        f.air(.075, .876, 279, 1937, 1.476, .143)
        f.air(.151, .627, 2393, 622, 1.02, .096)
        f.drip(.172, 17, .314, .681)
        f.drip(.395, 9, .297, .478)
        f.air(.28, .594, 746, 105, .964, .079)
    elif i == 4:
        # Broken thunder, the membrane flexes on each of two hoof falls.
        crack(f, 0, 5712, 1.289)
        f.air(.014, .552, 437, 67, 1.274, .016)
        for at, strength in ((.023, .967), (.253, 1.146)):
            f.layer(at, .681, .005, strength*.671, 143, 52, 0., .105)
            f.layer(at, .457, .009, strength*.327, 241, 123, .078)
            f.layer(at+.009, .411, .011, strength*.162, 443, 226)
            f.air(at, .362, 993, 136, strength*1.199, .005)
        for at, hz in ((.161, 4057), (.174, 3449), (.223, 4931)):
            crack(f, at, hz, .914)
        f.splinters(.247, 10, .311, .295, False)
    else:
        # Six bronze arms unfold. Inertia winds up before the rim catches.
        f.metallic(0, 763, .774, .308)
        f.air(.003, .248, 1372, 207, .956, .031)
        rasp(f, .026, .263, 12, 1492, .897)
        draw_in(f, 0, .317, 217, 4679, 1.447)
        f.metallic(.318, 449, .932, .627)
        f.tap(.319, 182, .92, .273)
        f.layer(.324, .623, .013, .721, 321, 103, .264)
        f.air(.328, .531, 4810, 378, 1.076, .035)
    return f


def impact(i):
    f = Take(111+i, True)
    if i == 0:
        f.metallic(0, 1781, .674, .223)
        f.splinters(.002, 12, .108, .73)
        f.tap(.004, 373, .979, .137)
        f.air(.021, .268, 1895, 325, 1.172, .017)
    elif i == 1:
        f.air(0, .17, 2851, 529, 1.231, .002)
        f.layer(.003, .222, .008, .447, 1524, 517, .101)
        f.air(.062, .191, 572, 148, 1.71, .013)
        rasp(f, .041, .097, 8, 2123, .392)
    elif i == 2:
        crack(f, 0, 1862, 1.14)
        f.layer(.002, .272, .004, .673, 277, 86, .192)
        f.air(.012, .352, 771, 83, 1.87, .011)
        f.splinters(.026, 10, .156, .698, False)
    elif i == 3:
        f.tap(0, 184, 1.13, .192)
        f.air(.001, .371, 389, 3227, 1.61, .016)
        f.air(.019, .242, 1838, 166, .947, .024)
        f.drip(.031, 11, .189, .719)
    elif i == 4:
        crack(f, 0, 4617, 1.456)
        f.layer(.003, .333, .003, .784, 167, 66, 0., .12)
        f.air(.003, .26, 736, 142, 1.132, .015)
        f.splinters(.017, 8, .07, .671, False)
    else:
        f.metallic(0, 919, .879, .243)
        f.air(0, .265, 3993, 415, 1.112, .012)
        f.tap(.017, 379, .667, .148)
        f.layer(.024, .241, .014, .122, 1451, 2411, 0., .146)
    return f


def render(f, folder, name):
    # Use the same short-window headroom as the original six guardian
    # entrances. Keep the wheel's high rasp clear of the Nyquist limit
    # before peak measurement and in-engine QOA compression.
    src = np.tanh(f.samples[:f.last] * .684)
    tap = np.arange(-42, 43)
    lobes = np.hanning(tap.size) * np.sinc(.706 * tap)
    src = np.convolve(src, lobes / lobes.sum(), 'same')
    src -= np.convolve(src, np.ones(249)/249., 'same')
    src[:24] *= np.linspace(0., 1., 24)**1.31
    src[-288:] *= np.linspace(1., 0., 288)**2
    short = np.max(np.convolve(src**2, np.ones(576) / 576., 'valid'))**.5
    src *= min(.62/max(abs(src)), .211/short)
    pcm = np.rint(src*32766).astype('<i2')
    assert abs(pcm).max() < 20400 and pcm[0] == pcm[-1] == 0
    assert (np.abs(pcm[:96]) > 130).any()
    with wave.open(str(folder / (name + '.wav')), 'wb') as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(pcm.tobytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", default=OUT, type=Path)
    folder = parser.parse_args().out
    folder.mkdir(parents=True, exist_ok=True)
    for i in range(6):
        render(entrance(i), folder, f"patrol{i}")
        render(impact(i), folder, f"patrol_hit{i}")


if __name__ == "__main__":
    main()
