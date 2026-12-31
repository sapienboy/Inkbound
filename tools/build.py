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
        base = [args.godot, '--headless', '--audio-driver', 'Dummy', '--path', project]
        # Sprite sheets are imported serially. Allow time on slower disks.
        invoke(base + ['--import'], 'import', timeout=1800)
        for name, mark in [('land','LAND OK'), ('edges','PASS 576 full draws'), ('combat','PASS 18 normal'), ('flow','PASS timeline'), ('cels','edge contact 0'), ('seal','Seal '),
                           ('court','PASS 43 illustrations'), ('map_labels','PASS chart positions'), ('streak','PASS calligraphy'), ('soundscape','PASS soundscape'),
                           ('swordplay_atlas','PASS 3172 silk'), ('yao_atlas','PASS 60 illustrations'),
                           ('tempest','PASS tempest pairs'), ('incursion','fixed replays, 60 portraits'), ('patrol_ink','PASS patrol cues'),
                           ('patrol_foley','PASS patrol foley'), ('cut_mix','PASS 10 cut sounds'),
                           ('ink_response','PASS presentation readback'), ('reader','PASS choice text'),
                           ('duel_relics','issues=[]'),
                           ('hover_guide','PASS ledger hover'), ('command_scope','PASS page input'), ('easy_play','PASS assisted actions'), ('keyboard','PASS desktop'),
                           ('hd_motion','PASS live rig'), ('sight','PASS sight'),
                           ('frontier','PASS frontier'), ('growth','PASS progression'), ('hunt_rhythm','PASS hunting patterns'),
                           ('resonance','PASS elemental'), ('tempo','PASS tide'),
                           ('constellation','PASS 12 constellations'), ('constellation_ink','PASS constellation ink'),
                           ('seeking','PASS seeking 648'), ('star_reactions','PASS eight new reactions'), ('star_reactions_ink','PASS eight distinct reactions'),
                           ('stored_rewards','Confirmed desktop shutdown'), ('ridge_trial','PASS ridge voluntary'),
                           ('ridge_fight','RIDGE trials 27 issues 0'), ('ridge_journey','PASS walked all three'),
                           ('sword_ink_review','PASS brush techniques 32 profiles'), ('relic_ink_gestures','PASS 18 relic gestures'),
                           ('vault_ink_rhythm','PASS inked relics 24 forms 24 full-volley poses 24 canvases 1344'),
                           ('impact_review','Pile-up'), ('vault','PASS relic vault'),('vault_audio','issues []'),
                           ('rivers','PASS 94'),('waystone','PASS checkpoint restore'),('menagerie','PASS 60'),
                           ('yao_pacts','PASS 38'), ('district_terrain','District terrain checks passed'),
                           ('footprints','Footfalls OK'),('vault_tactics','Tactical errors []')]:
            invoke(base + ['--script', f'res://tests/{name}.gd', '--quit-after','2000' if name in ('stored_rewards','hover_guide','sword_ink_review','relic_ink_gestures','vault_ink_rhythm','seeking','star_reactions','star_reactions_ink','constellation','constellation_ink') else '4'], name, mark,
                   timeout=900 if name in ("combat","vault","stored_rewards","edges") else 360)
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
    package()

def package():
    """Re-create the deliverables from matching, finished exports."""
    dist = RELEASE / 'dist'
    dist.mkdir(exist_ok=True)
    files = []
    for source, suffix in [('一念斩万妖.html', '-Offline.html'), ('一念斩万妖-Toy.zip', '-Web.zip')]:
        dest = dist / (PREFIX + suffix)
        shutil.copyfile(RELEASE / source, dest)
        files.append(dest)
    win = dist / (PREFIX + '-Windows-x64.zip')
    about = (f"一念斩万妖 · Inkbound {VERSION}\r\n"
             "万妖压境 · 默认按屏幕分辨率全屏启动。F11 或 Alt+Enter 切换窗口，设置中可以切换原生或流畅场景。\r\n"
             "支持 1920 × 1080 和 2560 × 1440。桌面特效按 2560 × 1440 渲染。游戏本身不锁帧，实际表现取决于设备和驱动。\r\n"
             "请先完整解压，再运行 Inkbound.exe。双击“创建桌面快捷方式.vbs”可在当前用户桌面放一枚朱印金剑。请保留游戏文件夹。\r\n"
             "简易操作默认开启。WASD、方向键或拖动走位，空格或鼠标右键瞬步，满气自动齐鸣。\r\n"
             "I 翻万宝录，指向合招、绝式和领招可看条件、作用和当前数值。暂停页或指南里的招式释义可逐条翻阅。J 查已遇见的妖物。\r\n"
             "每关可免费寻宝一次。在万宝录选未得法宝按 F，最迟第二个新匣会出现，换一批保留它，选了其他候选或指定升阶就放弃。\r\n"
             "每关中途有巡山王。22 秒内斩杀得 2 粒灵砂，超时退去。守关王仍在前方。山门设置可把下局妖潮切到天劫。\r\n"
             "升级不中断战斗。B 开匣，H 选心法。按左右键挑选，空格确认，Esc 收起。也可在暂停页分次选完，再继续战斗。\r\n"
             "金匣一次升两阶，若只升一阶则补一粒灵砂。按 K 或打开万宝录看相生谱，法宝和地形会按实际命中自动联动。\r\n"
             "金剑出现后靠近可引六秒剑潮。在外圈内迎招瞬步反斩，可多两秒并得一粒灵砂。\r\n"
             "红签狼群和飞鸦会合围。出现破阵提示时瞬步反斩，每成功三次可得一粒灵砂。\r\n"
             "C 或点血条查人物属性、境界、招式范围和冷却。I 翻万宝录。每件法宝最多五阶。\r\n"
             "开匣时 R 花一粒灵砂重抽，F 花两粒灵砂将本匣换成指定升阶。每升四级加四点气血上限和一粒灵砂。\r\n"
             "M 看地图，点金色菱形去驿台取灵砂。点金印找精英，到场按 F 或点挑战，走出金圈即可撤离。\r\n"
             "受伤后找妖物掉落的灵芝。挑战精英后记得靠近宝物拾取，三件可同时生效。\r\n"
             "Esc 暂停，Q 选择退出游戏，回车确认，Esc 取消。关闭“简易操作”后，Shift 瞬步，E 单放或回锋，空格齐鸣或追剑。\r\n"
             "击败守关妖王并选完神通后自动保存，退出后从下一关的起点续战。\r\n")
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
