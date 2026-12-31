"""Load the resources shipped in each ZIP with a separate headless Godot."""
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'^config/version="([0-9.]+)"', (ROOT / "kunlun/project.godot").read_text("utf8"), re.M)[1]
PREFIX = "Inkbound-v" + VERSION
PACKS = Path(os.environ.get("INKBOUND_BUILD_DIR", ROOT / "release" / ("v" + VERSION))) / "dist"


def audit(platform, pattern):
    scratch = ROOT / "review"
    scratch.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=scratch) as folder:
        base = Path(folder)
        with ZipFile(PACKS / (PREFIX + "-" + platform + ".zip")) as archive:
            names = [k for k in archive.namelist() if re.fullmatch(pattern, k)]
            if len(names) != 1:
                raise ValueError(str(names))
            pack = base / names[0]
            pack.write_bytes(archive.read(names[0]))
        env = dict(os.environ, APPDATA=folder, LOCALAPPDATA=folder, USERPROFILE=folder,
                   HOME=folder, XDG_DATA_HOME=folder, XDG_CONFIG_HOME=folder, XDG_CACHE_HOME=folder)
        args = [os.environ.get("GODOT", "godot"), "--headless", "--audio-driver", "Dummy",
                "--main-pack", str(pack), "--script", str(Path(__file__).with_suffix(".gd").resolve()),
                "--quit-after", "30", "--", VERSION]
        result = subprocess.run(args, cwd=base, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                text=True, encoding="utf8", errors="replace", timeout=240)
        output = result.stdout.strip()
        if result.returncode or "ERROR:" in output or ("PASS packaged " + VERSION) not in output:
            raise SystemExit(platform + "\n" + output[-2000:])
        print(platform, output.splitlines()[-1], flush=True)


if __name__ == "__main__":
    audit("Windows-x64", r"Inkbound\.exe")
    audit("Web", r"index\.[a-f0-9]{14}\.pck")
