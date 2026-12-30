"""Rebuild the playable editions from an isolated copy. No network or publishing."""
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / 'kunlun'
REVIEW = ROOT / 'review'
VERSION = re.search(r'^config/version="([0-9.]+)"', (PROJECT/'project.godot').read_text('utf8'), re.M)[1]
PREFIX = 'Inkbound-v' + VERSION
RELEASE = Path(os.environ.get('INKBOUND_BUILD_DIR', ROOT / 'release' / ('v' + VERSION))).resolve()

def invoke(command, log, marker=None, timeout=240):
    log_file = REVIEW / (log + '.log')
    with log_file.open('wb') as out:
        result = subprocess.run(list(map(str, command)), cwd=ROOT, stdout=out, stderr=subprocess.STDOUT, timeout=timeout)
    text = log_file.read_text('utf8', errors='replace')
    if result.returncode or 'ERROR:' in text or 'SCRIPT ERROR' in text or (marker and marker not in text):
        print(text[-2200:], file=sys.stderr)
        raise SystemExit(f'{log} failed (exit {result.returncode}), see {log_file}')
    print('OK', log, marker or '', flush=True)

def build():
    arg = argparse.ArgumentParser()
    arg.add_argument('--godot', default=os.environ.get('GODOT', 'godot'))
    arg.add_argument('--templates', type=Path)
    arg.add_argument('--test-only', action='store_true')
    arg.add_argument('--all-runs', action='store_true')
    args = arg.parse_args()
    info = subprocess.check_output([args.godot, '--version'], text=True).strip()
    if '4.5.1' not in info:
        raise SystemExit(f'Godot 4.5.1 is required. Found {info}')
    REVIEW.mkdir(exist_ok=True)
    if not args.test_only:
        (RELEASE / 'web').mkdir(exist_ok=True, parents=True)
    with TemporaryDirectory(dir=REVIEW) as stage:
        stage = Path(stage)
        project = stage / 'kunlun'
        scratch = stage / 'review'
        scratch.mkdir()
        shutil.copytree(PROJECT, project, ignore=shutil.ignore_patterns('.godot', '*~', '*.tmp'))
        base = [args.godot, '--headless', '--path', project]
        # Sprite sheets are imported serially. Allow time on slower disks.
        invoke(base + ['--import'], 'import', timeout=720)
        for name, mark in [('land','LAND OK'), ('edges','PASS 576 full draws'), ('combat','PASS 18 normal'), ('flow','PASS timeline'), ('cels','edge contact 0'), ('seal','Seal '),
                           ('court','PASS 43 illustrations'), ('map_labels','PASS chart positions'), ('streak','PASS calligraphy'), ('soundscape','PASS soundscape'),
                           ('swordplay_atlas','PASS 3172 silk'), ('yao_atlas','PASS 33 illustrations'),
                           ('duel_relics','issues=[]'),
                           ('command_scope','PASS page input'), ('easy_play','PASS assisted actions'), ('keyboard','PASS desktop'), ('vault','PASS relic vault'),('vault_audio','issues []'),
                           ('rivers','PASS 94'),('waystone','PASS checkpoint restore'),('menagerie','PASS 60'),
                           ('yao_pacts','PASS 38'), ('district_terrain','District terrain checks passed'),
                           ('footprints','Footfalls OK'),('vault_tactics','Tactical errors []')]:
            invoke(base + ['--script', f'res://tests/{name}.gd', '--quit-after','4'], name, mark)
        if args.all_runs:
            invoke(base + ['--script','res://tests/run.gd','--quit-after','5','--','--all'], 'runs', 'PASS full runs', timeout=4200)
        if args.test_only:
            return
        shutil.copyfile(scratch/'Inkbound.ico', RELEASE/'Inkbound.ico')
        if os.name == 'nt':
            from brand_windows import compile_template
            folder = args.templates or Path(os.environ['APPDATA']) / 'Godot/export_templates/4.5.1.stable'
            compiled = compile_template(folder, scratch/'Inkbound.ico', VERSION, scratch)
            preset = project / 'export_presets.cfg'
            a, b = preset.read_text('utf8').split('[preset.1]', 1)
            b = b.replace('custom_template/release=""', f'custom_template/release="{compiled.as_posix()}"')
            preset.write_text(a + '[preset.1]' + b, 'utf8')
        invoke(base + ['--export-release', 'Windows', RELEASE / '一念斩万妖.exe'], 'Windows')
        invoke(base + ['--export-release', 'Web', RELEASE / 'web/index.html'], 'Web')
    invoke([sys.executable, ROOT / 'authoring/assemble.py'], 'assemble')
    dist = RELEASE / 'dist'
    dist.mkdir(exist_ok=True)
    files = []
    for source, suffix in [('一念斩万妖.html', '-Offline.html'), ('一念斩万妖-Toy.zip', '-Web.zip')]:
        dest = dist / (PREFIX + suffix)
        shutil.copyfile(RELEASE / source, dest)
        files.append(dest)
    win = dist / (PREFIX + '-Windows-x64.zip')
    about = (f"一念斩万妖 · Inkbound {VERSION}\r\n"
             "请先完整解压，再运行 Inkbound.exe。双击“创建桌面快捷方式.vbs”可在当前用户桌面放一枚朱印金剑。请保留游戏文件夹。\r\n"
             "简易操作默认开启。WASD、方向键或拖动走位，空格或鼠标右键瞬步，满气自动齐鸣。\r\n"
             "宝匣、心法和神通可用左右键选择，空格确认，也能直接点选。\r\n"
             "Esc 暂停。关闭“简易操作”后，Shift 瞬步，E 单放或回锋，空格齐鸣或追剑。\r\n"
             "每次破境选择神通后自动保存关间进度。离开后从该关起点续战。\r\n")
    shortcut = (ROOT/'tools/shortcut.vbs').read_text('utf8').replace('\n','\r\n')
    with ZipFile(win, 'w', ZIP_DEFLATED, compresslevel=8) as z:
        z.write(RELEASE/'一念斩万妖.exe', 'Inkbound.exe')
        z.write(RELEASE/'Inkbound.ico','Inkbound.ico')
        z.writestr('创建桌面快捷方式.vbs', b'\xff\xfe'+shortcut.encode('utf-16-le'))
        z.writestr('入山须知.txt', about.encode('utf-8-sig'))
        z.write(PROJECT/'assets/Godot-notices.txt', 'licenses/Godot-notices.txt')
        z.write(PROJECT/'assets/Earshot-notices.txt', 'licenses/Earshot-notices.txt')
        for license_path in sorted((PROJECT/'assets/type').glob('OFL*.txt')):
            z.write(license_path, 'licenses/'+license_path.name)
    files.append(win)
    for item in files:
        print(hashlib.sha256(item.read_bytes()).hexdigest(), item.name, item.stat().st_size)
    print('Build finished',dist)

if __name__ == '__main__':
    build()
