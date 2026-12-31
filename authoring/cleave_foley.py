"""Material accents for a resolved blow, never new timing or an attack cue.

Prints dry 24 kHz mono PCM. The impact arrives immediately. Later taps follow
the time-of-flight range used by the cinnabar brush, not a musical grid.
"""
from argparse import ArgumentParser
from pathlib import Path

from vault_foley import Take, OUT


def cut(f, at, weight, speed=1.):
    f.air(at, .084, 2553.*speed, 511., .87*weight, .0017)
    f.layer(at+.0006, .102, .002, .85*weight, 298.*speed, 103., .0, .13)
    f.layer(at+.009, .073, .008, .67*weight, 650., 121., .74)
    f.air(at+.018, .128, 437., 2326., .37*weight, .057)
    # Uneven, short wet ticks. Keep the upper air of the sword audible.
    for j in range(5):
        t = at+.031+f.rng.uniform(.0, .095)
        hz = f.rng.uniform(410., 1120.)
        f.layer(t, f.rng.uniform(.018, .052), .0014, weight*.43, hz, hz*.456, .372)
    f.layer(at+.138, .044, .0012, .26*weight, 687., 1070., .278)


def render(out):
    for i, name in enumerate(['edge', 'edge2', 'edge3', 'fan', 'many', 'return', 'sheathe', 'rise', 'hundred', 'thousand']):
        f = Take(1143+i, i >= 4)
        if name.startswith('edge'):
            cut(f, 0., [.72, .68, .85][i], [.78, 1.24, .96][i])
            if i == 0:
                f.layer(.001, .211, .002, 1.06, 213., 63., .0, .134)
                f.air(.029, .159, 611., 170., .76, .012)
            elif i == 1:
                f.air(.002, .152, 3828., 745., 1.09, .008)
                f.metallic(.009, 1488., .49, .223)
                f.splinters(.061, 4, .085, .465)
            else:
                f.tap(.006, 349., .75, .127)
                f.air(.043, .208, 1367., 188., .83, .01)
                f.drip(.058, 3, .071, .268)
        elif name == 'fan':
            cut(f, 0., 1.08)
            cut(f, .042, .69, .77)
            f.air(.026, .222, 3154., 173., .987)
            f.splinters(.084, 7, .113, .58, False)
        elif name == 'many':
            cut(f, 0., .89)
            f.layer(0., .348, .009, 1.38, 171., 41., .0, .071)
            f.air(.047, .242, 2962., 318., 1.07, .017)
            cut(f, .061, .81, .76)
            f.splinters(.118, 18, .126, .72, False)
            f.air(.114, .252, 513., 105., .786)
        elif name == 'return':
            f.metallic(0., 1272., .97, .407)
            f.layer(.001, .189, .004, 1.21, 291., 83., .0, .093)
            f.air(.014, .182, 3192., 265., 1.24, .014)
            f.splinters(.055, 10, .128, .74)
            f.air(.071, .265, 439., 147., .87)
        elif name == 'sheathe':
            f.air(0., .219, 670., 3816., .946, .073)
            f.air(.026, .198, 4123., 463., .77, .08)
            f.metallic(.104, 776., .82, .262)
            f.tap(.112, 216., 1.28, .167)
            f.air(.124, .233, 741., 158., .52)
        elif name == 'rise':
            f.tap(0., 207., .78, .177)
            f.air(.004, .397, 137., 2738., 1.34, .097)
            f.splinters(.046, 7, .179, .36)
            f.metallic(.159, 1593., .53, .62)
            f.air(.214, .407, 3872., 783., .59, .077)
            f.splinters(.31, 8, .244, .21)
        else:
            # Biting into the counterfoil, then the lacquer seal striking.
            f.air(0., .204, 2756., 370., .94, .024)
            f.tap(.029, 274., .91, .143)
            f.splinters(.032, 7, .096, .63)
            f.air(.052, .219, 724., 165., .71)
            if name == 'thousand':
                f.stone(.013, 1.32)
                f.metallic(.076, 613., .87, .51)
                f.splinters(.119, 15, .241, .46)
                f.layer(.12, .358, .009, .78, 141., 64., .0, .128)
        f.finish(out, 'cleave_'+name)


if __name__ == '__main__':
    parser = ArgumentParser()
    parser.add_argument('--out', type=Path, default=OUT)
    dest = parser.parse_args().out
    dest.mkdir(parents=True, exist_ok=True)
    render(dest)
