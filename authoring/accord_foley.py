"""Dry, original contact sounds for elemental pairs and the three sword tides.

The eight pair IDs follow scripts/lineage.gd. A single impulse marks each
reaction, even if its gameplay splits into many pieces. No recordings needed.
"""
import argparse
from pathlib import Path

from vault_foley import OUT, Take


def accent(index):
    f = Take(60 + index, False)
    if index == 0:  # Whirling hot air, with two ember snaps
        f.air(0, .355, 921, 2550, .99, .062)
        f.air(.041, .333, 731, 119, 1.34, .043)
        f.splinters(.068, 6, .137, .53, False)
        for at in (.105, .188):
            f.tap(at, 654, .53, .066)
    elif index == 1:  # Lightning crack, followed by fine ice
        f.air(0, .107, 5650, 470, 1.32, .0015)
        f.layer(.002, .26, .004, .42, 219, 69)
        f.metallic(.027, 1525, .55, .236)
        f.splinters(.03, 13, .194, .579)
    elif index == 2:  # A live wire zipping along the blade
        f.metallic(0, 898, .72, .281)
        f.air(.004, .236, 1285, 5170, .95, .045)
        for i, at in enumerate((.016, .036, .061, .105)):
            f.air(at, .057, 4640, 216 + i * 110, 1.11 - .157 * i, .002)
    elif index == 3:  # Two bursts of wet combustion
        for at, hz in ((0, 342), (.154, 238)):
            f.tap(at, hz, .92, .172)
            f.air(at, .248, 1683, 103, 1.27, .011)
            f.drip(at, 5, .093, .39)
    elif index == 4:  # Ice spreading across water
        f.drip(.002, 7, .094, .42)
        f.air(0, .458, 319, 2851, 1.14, .114)
        for at, pitch in ((.033, 1629), (.113, 2274), (.156, 1993)):
            f.layer(at, .262, .003, .19, pitch, pitch * .94)
            f.splinters(at, 3, .045, .36)
    elif index == 5:  # Arrow through a brittle plate, with a falling rivet
        f.metallic(0, 627, .8, .186)
        f.tap(.001, 228, .77, .183)
        f.splinters(.01, 12, .091, .79)
        f.metallic(.084, 1354, .34, .172)
    elif index == 6:  # Close petal flutters leaving in three directions
        for i, at in enumerate((0, .052, .122)):
            f.air(at, .15, 3600 - i * 527, 514 + i * 130, .814, .014)
            f.layer(at + .008, .141, .026, .096, 1272 + i * 192, 2642 + i * 138)
        f.splinters(.01, 4, .095, .25, False)
    else:  # An intercepted projectile and the hollow body of the instrument
        f.tap(0, 482, .684, .137)
        f.air(0, .381, 256, 1003, .95, .06)
        for hz, gain in ((321, .456), (613, .18), (1049, .229), (1981, .094)):
            f.layer(.006, .467, .004, gain, hz, hz * .978, 0., .027)
    return f


def seal(index):
    # Marking and drawing a sword are foreground sounds. The repeated cuts
    # sit below these two and must end before the next stroke.
    f = Take(73 + index, index < 2)
    if index == 0:
        f.metallic(0, 1285, .72, .55)
        f.air(0, .523, 671, 3360, .63, .086)
        f.tap(.02, 232, .43, .186)
        f.splinters(.06, 4, .162, .33)
    elif index == 1:
        f.stone(0, .63)
        f.air(0, .247, 539, 4582, 1.112, .048)
        f.metallic(.023, 823, .881, .612)
        f.air(.056, .34, 2472, 161, 1.38, .046)
        f.splinters(.066, 7, .075, .7)
    elif index == 2:  # Horizontal fan
        f.air(0, .303, 2750, 217, 1.32, .034)
        f.layer(.001, .249, .039, .136, 2461, 1521)
        f.tap(.054, 286, .57, .156)
    elif index == 3:  # Vertical strike
        f.air(0, .156, 4613, 606, .961, .019)
        f.metallic(.027, 714, .78, .251)
        f.stone(.025, .529)
    else:  # Converging swords
        f.air(0, .197, 849, 3874, .86, .04)
        f.air(.02, .233, 4417, 385, 1.049, .031)
        f.metallic(.067, 1092, .71, .209)
    return f


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", default=OUT, type=Path)
    folder = parser.parse_args().out
    folder.mkdir(parents=True, exist_ok=True)
    for index in range(8):
        accent(index).finish(folder, f"bind{index}")
    for index, name in enumerate(("tidecall", "tidedraw", "tidecut0", "tidecut1", "tidecut2")):
        seal(index).finish(folder, name)


if __name__ == "__main__":
    main()
