"""Build animated figures 37–60 from the three editable Blender collections.

The initial bake only writes to review/swarm. After inspecting the proof
sheets, use --adopt to copy that set and preserve the other 36 figures.
"""
import argparse
import base64
import json
from pathlib import Path
import shutil
import struct
import subprocess

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "kunlun"
CANDIDATES = ROOT / "review/swarm"
SOCKETS = ROOT / "authoring/yao_sockets.json"
COLLECTIONS = ("incursion", "captains", "patrol")
TARGET = GAME / "assets/yao"


def run(args):
    subprocess.run(args, cwd=ROOT, check=True)


def bake(args):
    for pack in COLLECTIONS:
        model = CANDIDATES / "models" / (pack + ".klm")
        run([args.blender, "-b", "--factory-startup", "--disable-autoexec", "-t", "2",
             "--python-exit-code", "1", "--python", "authoring/yao_build.py", "--", pack, "source"])
        run([args.godot, "--headless", "--audio-driver", "Dummy", "--path", GAME,
             "--quit-after", "5", "--script", "res://tests/bake_incursion.gd", "--",
             model, args.directory, SOCKETS])
        run([args.node, "authoring/ink_cels.cjs", model, args.directory])


def dimensions(image):
    with image.open("rb") as f:
        if f.read(8) != bytes.fromhex("89504e470d0a1a0a"):
            raise ValueError(f"Invalid PNG {image}")
        f.seek(16)
        return struct.unpack(">II", f.read(8))


def adopt(directory):
    manifest = TARGET / "manifest.json"
    book = json.loads(manifest.read_text("utf8"))
    ready = []
    for n in range(37, 61):
        entry = json.loads((directory / f"page_{n}.json").read_text("utf8"))
        sheet = directory / f"yao_{n}.png"
        icon = directory / f"icon_{n}.png"
        poses = sum(row[1] for row in entry["clips"].values()) * entry["dir"]
        if not (entry["sheet"] == "res://assets/yao/" + sheet.name
                and len(base64.b64decode(entry["regions"], validate=True)) == poses * 8
                and len(base64.b64decode(entry["sockets"], validate=True)) == poses * 2
                and 0 < min(dimensions(sheet)) <= max(dimensions(sheet)) <= 4096
                and dimensions(icon) == (112, 96)):
            raise ValueError(f"Invalid sprite page {n}")
        book[str(n)] = entry
        ready.extend([sheet, icon])
    for image in ready:
        shutil.copyfile(image, TARGET / image.name)
    manifest.write_bytes(json.dumps(book, sort_keys=True, ensure_ascii=False, indent="\t").encode())
    print(f"{len(ready)} assets checked and adopted. Run Godot --import, then tests/yao_atlas.gd.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--blender", default="blender")
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--node", default="node")
    parser.add_argument("--directory", type=Path, default=CANDIDATES / "poses")
    parser.add_argument("--adopt", action="store_true", help="accept the already baked candidate set")
    options = parser.parse_args()
    options.directory = options.directory.resolve()
    if options.adopt:
        adopt(options.directory)
    else:
        bake(options)
