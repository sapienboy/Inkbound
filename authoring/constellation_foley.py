"""Dry effects for the four trios, their twelve releases and eight reactions.

Use the same 24 kHz mono material mixer as the vault. Call once from the
authoring tree. The flight envelopes are gestures rather than pitched loops.
"""
from argparse import ArgumentParser
from pathlib import Path
import numpy as np
from vault_foley import Take, OUT, RATE, PI


def animal(f, at, life, low, high, roughness, envelope, formants):
    """A breath pulse, inharmonic harmonics and two moving formants."""
    n = round(life * RATE)
    p = np.arange(n) / n
    rng = f.rng
    speed = low * (high / low) ** p
    speed *= 1.0 + .21 * np.sin(PI * p) + .054 * np.sin(p * 33.0)
    speed += roughness * low * np.sin(p * 117.0)
    phase = np.cumsum(speed) * (2.0 * PI / RATE)
    pressure = np.interp(p, [0, .13, .39, .68, 1.], envelope)
    pressure *= .85 + .12 * np.sin(phase * .243)
    pressure *= np.minimum(1., 37. * (1. - p))
    signal = np.zeros(n)
    for i in range(1, min(int(5150 / low), 24) + 1):
        hz = speed * i
        gain = .06 / np.sqrt(i)
        for center, width, body in formants:
            gain = gain + body * np.exp(-((hz - center) / width) ** 2)
        signal += np.sin(phase * (i + rng.normal(.0, .0012)) + i * .57) * gain
    signal *= pressure
    signal += rng.normal(0., .09, n) * pressure
    start = round(at * RATE)
    f.samples[start:start + n] += signal
    f.last = max(f.last, start + n)


def wings(f, at, weight):
    f.air(at, .141, 976., 173., .92 * weight, .017)
    for n in range(4):
        f.air(at + .009 * n, .066, 3660. - n * 217., 779., .38 * weight, .009)


def hive(f, at, strength, voices):
    for i in range(voices):
        delay = i * .036
        pitch = 201. + f.rng.uniform(-30., 36.)
        f.layer(at + delay, .237, .053, .24 * strength, pitch * 1.3, pitch * .64, 0., .17)
        f.layer(at + delay, .188, .035, .176 * strength, pitch * 3.12, pitch * 1.92, 0., .21)
        f.air(at + delay + .042, .114, 3255., 1160., .39 * strength, .018)
    f.splinters(at + .118, voices * 2, .11, .37 * strength)


def foam(f, at, size):
    f.air(at, .282, 497., 2098., .86 * size, .081)
    f.air(at + .068, .321, 2457., 314., .83 * size, .037)
    f.drip(at + .076, 6, .193, .49 * size)


def crack(f, at, size):
    f.air(at, .063, 4840., 721., 1.28 * size, .0013)
    f.air(at + .001, .212, 845., 136., .97 * size, .004)
    f.layer(at, .185, .0028, .58 * size, 198., 49., 0., .021)
    f.splinters(at + .014, 9, .144, .63 * size)


def design(index, release):
    f = Take(154 + index, release)
    if release:
        f.air(0, .166, 227., 1730. + 282. * (index % 5), .77, .054)
        f.tap(.002, 306. + 51. * (index % 3), .41, .1)
    at = .105 if release else 0.
    if index == 42:  # lamp wick and a fuse of copper cups
        f.air(at, .208, 410., 2204., .8, .026)
        for i in range(7 if release else 2):
            t = at + i * .066
            f.metallic(t, f.rng.uniform(1043., 1467.), .54, .189)
            f.splinters(t, 3, .049, .34)
    elif index == 43:  # steel pin, silken line taut and recoiling
        f.metallic(at, 1441., .48, .127)
        for j in range(4 if release else 1):
            t = at + j * .044
            f.air(t, .153, 2160., 4486., .79, .009)
            f.layer(t, .19, .017, .21, 1296. + j * 144., 457., 0., .162)
        f.air(at + .199, .189, 4250., 327., .92, .022)
        f.tap(at + .248, 537., .77, .088)
    elif index == 44:  # brass bearing and counter-rotating hoops
        f.metallic(at, 642., .78, .315)
        for i in range(6 if release else 3):
            t = at + i * .082
            f.air(t, .197, 578. if i % 2 else 2432., 2650. if i % 2 else 792., .66, .033)
            f.tap(t + .047, f.rng.uniform(680., 860.), .31, .084)
    elif index == 45:  # sharp cry and two primaries passing overhead
        wings(f, at, .9)
        animal(f, at + .005, .332 if release else .226, 1233., 647., .018,
               (0., .5, .71, .45, .0), [(1190., 488., .62), (2649., 693., .37)])
        wings(f, at + .136, 1.)
        if release:
            wings(f, at + .27, .92)
            f.air(at + .33, .23, 2800., 211., 1.08)
    elif index == 46:  # throat rasp leading the landing
        f.air(at, .354, 322., 178., 1.12, .037)
        animal(f, at, .512 if release else .343, 103., 64., .17,
               (0., .8, .91, .39, 0.), [(282., 111., .48), (791., 253., .19)])
        f.stone(at + .142, .78)
        if release:
            f.stone(at + .279, .82)
            f.stone(at + .439, .89)
    elif index == 47:
        f.tap(at, 667., .53, .071)
        hive(f, at, .95, 6 if release else 3)
        if release:
            hive(f, at + .223, .64, 3)
    elif index == 48:  # a mortise catching in the sluice before the water turns
        f.tap(at, 292., 1.14, .151)
        f.tap(at + .032, 458., .91, .134)
        f.splinters(at, 8, .124, .4, False)
        foam(f, at + .058, .9)
        if release:
            f.metallic(at + .236, 316., .66, .179)
            foam(f, at + .269, .83)
    elif index == 49:  # pressurised rock bursts and falling spray
        f.air(at, .208, 172., 3110., 1.14, .045)
        for j in range(5 if release else 2):
            t = at + .017 + j * .082
            f.layer(t, .187, .007, .73, 153., 418., .611)
            f.drip(t, 7, .191, .51)
    elif index == 50:  # breath into a hollow shell and a broad wash
        f.layer(at, .37, .036, 1.06, 282., 126., .192)
        f.layer(at + .003, .227, .04, .61, 877., 349., .209)
        foam(f, at + .027, .93)
        if release:
            foam(f, at + .162, .74)
            foam(f, at + .293, .63)
    elif index == 51:  # iron hinge, catch and falling edge
        f.layer(at, .153, .014, .56, 1821., 461., .319)
        f.air(at, .128, 861., 4110., .92, .043)
        for i in range(3 if release else 1):
            t = at + .109 + i * .141
            f.metallic(t, 473., .82, .158)
            f.stone(t, .85)
    elif index == 52:  # powder charge with discrete shot tails
        for i in range(3 if release else 1):
            crack(f, at + i * .158, 1. - .113 * i)
    elif index == 53:  # hammer and asymmetric anvil ring
        f.air(at, .094, 1410., 192., .96, .021)
        for i in range(3 if release else 1):
            t = at + .059 + i * .182
            f.tap(t, 234., .713, .158)
            f.metallic(t, 831. - 29. * i, .99, .294)
            f.splinters(t + .002, 7, .108, .579)
    else:
        raise ValueError(index)
    return f


def reaction(index):
    f = Take(200 + index, False)
    if index == 8:
        f.metallic(0, 1234., .47, .227)
        f.air(.002, .232, 712., 4411., 1.15, .022)
        f.air(.074, .211, 3222., 267., 1.3, .018)
    elif index == 9:
        for t, pitch in [(0., 411.), (.055, 784.), (.093, 579.)]:
            f.tap(t, pitch, .8, .086)
        f.layer(.047, .316, .052, .92, 483., 2831., .484)
    elif index == 10:
        wings(f, 0., .96)
        f.air(.023, .283, 3722., 327., 1.084, .069)
        f.splinters(.131, 9, .088, .674, False)
    elif index == 11:
        f.stone(0, .93)
        f.tap(.072, 211., .83, .252)
        f.air(.031, .321, 517., 92., 1.31, .08)
    elif index == 12:
        hive(f, 0., .771, 2)
        f.drip(.073, 7, .173, .492)
        f.layer(.112, .189, .013, .83, 765., 212., .713)
    elif index == 13:
        f.drip(0, 8, .116, .57)
        for j in range(3):
            f.tap(.026 + .062 * j, 885., .723, .064)
            f.air(.03 + .062 * j, .172, 3786., 317., .95, .013)
    elif index == 14:
        f.air(0, .292, 384., 3086., .88, .043)
        f.drip(.019, 5, .096, .382)
        for i in range(4):
            f.splinters(.037 + i * .059, 7, .097, .584)
            f.metallic(.04 + i * .059, f.rng.uniform(1265., 1526.), .41, .16)
    elif index == 15:
        f.metallic(0, 459., .812, .245)
        f.air(.003, .2, 1077., 3966., .98, .032)
        crack(f, .109, .824)
    else:
        raise ValueError(index)
    return f


def main(directory):
    directory.mkdir(parents=True, exist_ok=True)
    takes = [(label + str(i), design(i, big)) for i in range(42, 54)
             for label, big in [('charm', False), ('ult', True)]]
    takes += [('bind' + str(i), reaction(i)) for i in range(8, 16)]
    for name, take in takes:
        assert np.isfinite(take.samples).all()
        take.finish(directory, name)
    print('Dry original effects', len(takes), 'seconds', round(sum(t.last for _, t in takes) / RATE, 3))


if __name__ == '__main__':
    parser = ArgumentParser()
    parser.add_argument('--out', type=Path, default=OUT)
    main(parser.parse_args().out)
