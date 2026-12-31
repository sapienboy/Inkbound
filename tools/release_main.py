"""Check the release set without publishing or modifying any Git refs."""
import argparse
import base64
import gzip
import hashlib
import json
import re
import struct
import subprocess
from pathlib import Path, PurePosixPath
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
LATEST = "https://github.com/sapienboy/Inkbound/releases/latest"
VERSION = re.search(r'^config/version="([0-9.]+)"', (ROOT/'kunlun/project.godot').read_text('utf8'), re.M)[1]
PREFIX = "Inkbound-v" + VERSION
DIST = ROOT / "release" / ("v" + VERSION) / "dist"

def require(ok, msg):
    if not ok:
        raise SystemExit(msg)

def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, encoding='utf8').strip()

def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as source:
        for block in iter(lambda: source.read(1<<20), b''):
            h.update(block)
    return h.hexdigest()

def check_game(data):
    raw = VERSION.encode('ascii')
    size = 8 + ((len(raw) + 3) // 4) * 4
    key = b'application/config/version' + struct.pack('<III', size, 4, len(raw))
    require(key + raw in data, "包内 Godot 版本与工程不同")

def check_zip(archive):
    require(not archive.testzip(), "ZIP 损坏")
    for entry in archive.namelist():
        path = PurePosixPath(entry)
        require(not path.is_absolute() and '..' not in path.parts and chr(92) not in entry, "ZIP 路径无效")

def edition(path):
    if path.suffix=='.html':
        return path.read_text('utf8')
    raise ValueError(path.name)

def check_shortcut(archive):
    icon = archive.read('Inkbound.ico')
    sizes = [16, 24, 32, 48, 64, 128, 256]
    require(struct.unpack_from('<HHH', icon) == (0, 1, len(sizes)), 'Windows 图标目录有误')
    for i, side in enumerate(sizes):
        w, h, planes, bits, size, off = struct.unpack_from('<BBxxHHII', icon, 6 + i * 16)
        require((w or 256, h or 256, planes, bits)==(side, side, 1, 32), 'Windows 图标层级有误')
        payload = icon[off:off+size]
        require(len(payload)==size and payload.startswith(bytes.fromhex('89504e470d0a1a0a')) and
                struct.unpack_from('>II', payload, 16)==(side, side), 'Windows 图标内容有误')
    script = archive.read('创建桌面快捷方式.vbs').decode('utf-16').replace('\r\n','\n')
    require(script==(ROOT/'tools/shortcut.vbs').read_text('utf8'), '快捷方式脚本及源文件不一致')
    for text in ['SpecialFolders("Desktop")','"Inkbound.exe"','"Inkbound.ico"','shortcut.Save']:
        require(text in script, '缺少快捷方式设置 ' + text)

def check_playable():
    with ZipFile(DIST / (PREFIX + '-Windows-x64.zip')) as archive:
        check_zip(archive)
        check_game(archive.read('Inkbound.exe'))
        check_shortcut(archive)
        note = (ROOT/'docs/windows.txt').read_text('utf8').replace('{{VERSION}}', VERSION).replace('\n', '\r\n')
        require(note.splitlines()[0].endswith(' '+VERSION) and archive.read('入山须知.txt')==note.encode('utf-8-sig'),
                'Windows 说明与工程不匹配')
        require(len([n for n in archive.namelist() if n.startswith('licenses/')])==5, '缺少许可')
    with ZipFile(DIST / (PREFIX + '-Web.zip')) as archive:
        check_zip(archive)
        entry = archive.read('index.html')
        require(len(entry)<1_000_000 and sum(it.file_size for it in archive.infolist())<=50_000_000, "网页包体超出目标")
        require(("Inkbound "+VERSION).encode() in entry, "网页入口版本不匹配")
        offline = edition(DIST / (PREFIX + '-Offline.html'))
        embedded = json.loads(re.search(r'const kunlunBundle=(\{[^;]+\});',offline)[1])
        for ext in ['pck','wasm']:
            pattern = r'index\.wasm\.[0-9a-f]{14}\.gz' if ext=='wasm' else r'index\.[0-9a-f]{14}\.pck'
            names = [n for n in archive.namelist() if re.fullmatch(pattern, n)]
            require(len(names)==1, "网页缺少资源")
            data = archive.read(names[0])
            require(hashlib.sha256(data).hexdigest()[:14] == names[0].split(".")[-2], "资源摘要不匹配")
            if names[0].endswith(".gz"):data = gzip.decompress(data)
            require(data == gzip.decompress(base64.b64decode(embedded['index.'+ext])), '离线资源与 Web 不符')
            if ext=='pck':check_game(data)
    readme = (ROOT/'README.md').read_text('utf8')
    links = re.findall(r'\]\(([^)\s]+)',readme)
    require([s for s in links if '/releases' in s]==[LATEST], '首页下载入口有误')
    require('下载《一念斩万妖》'+VERSION in readme, '首页版本错误')
    for link in links:
        require(link==LATEST or (ROOT/link).is_file(), '首页链接无效 '+link)
    print(f'Windows, Web, offline, README {VERSION} OK')

def check_reference(path):
    html = path.read_text('utf8')
    source = (ROOT/'authoring/wanbaolu.html').read_text('utf8')
    rows = re.search(r"^const catalog=(.+)$", html, re.M)
    art = re.search(r"^const images=(\[.+\])\.map\(code=>", html, re.M)
    require(rows and art, '万宝录缺少技能或图标')
    book = json.loads(rows[1])
    icons = json.loads(art[1])
    require(len(icons)==54 and len(set(icons))==54, '万宝录图标重复或缺失')
    for i, token in enumerate(icons):
        require(base64.b64decode(token, validate=True)==(ROOT/f'kunlun/assets/gear/{i}.png').read_bytes(),
                f'万宝录图标与游戏不符 {i}')
    for group, size in [('relics',54), ('trios',18), ('links',16)]:
        require([entry['id'] for entry in book[group]]==list(range(size)), '万宝录缺少条目 '+group)
    require(sorted(i for trio in book['trios'] for i in trio['members'])==list(range(54)),
            '万宝录合招成员有误')
    for entry in book['relics']:
        require(entry['id'] in book['trios'][entry['group']]['members'], '万宝录分组不一致')
    for link in book['links']:
        require(link['a'] and all(0<=i<54 for i in link['a']+link['b']), '相生缺件有误')
    require(html==source.replace('{{VERSION}}',VERSION).replace('/*DATA*/{}',rows[1]).replace('/*ART*/[]', art[1]),
            '离线万宝录与正式模板不同')
    print('Offline guide',VERSION,'54 relics, 18 groups, 16 reactions, 54 identical icons')

def source_pack():
    require(git('branch','--show-current')=='main','请从 main 构建源码包')
    require(not git('status','--porcelain'), '工作树尚有变更')
    source = DIST / (PREFIX+'-Source.zip')
    git('archive','--format=zip','--prefix='+PREFIX+'/', '-o', str(source), 'HEAD')
    with ZipFile(source) as archive:
        check_zip(archive)
        require(archive.comment.decode()==git('rev-parse','HEAD'), '源代码提交不一致')
        for item in ['kunlun/project.godot','kunlun/assets/sprites/atlas.json','kunlun/scripts/game.gd','art/swordplay.blend','art/icons/vault.blend','art/ancients.blend','art/wardens.blend','art/incursion.blend','art/captains.blend','art/patrol.blend',
                     'authoring/cleave_foley.py','authoring/ascension.svg','authoring/paint_blood.gd','authoring/bake_ascension.gd',
                     'kunlun/assets/swordplay/ascension.png','kunlun/assets/swordplay/cinnabar.png',
                     'kunlun/scripts/impact_read.gd','kunlun/scripts/ascension.gd','kunlun/scripts/splatter.gd',
                     'kunlun/shaders/cinnabar.gdshader','kunlun/tests/ink_response.gd','kunlun/tests/cut_mix.gd','kunlun/tests/reader.gd',
                     *(f'kunlun/assets/sound/cleave_{n}.wav' for n in ('edge','edge2','edge3','fan','many','return','sheathe','rise','hundred','thousand')),
                     'docs/press/v021-sweep.jpg','docs/press/v021-cinnabar.jpg','docs/press/v021-crane.jpg',
                     'authoring/ink_dragon.svg','authoring/bake_ink_dragon.gd','kunlun/assets/swordplay/ink_dragon.png',
                     'kunlun/scripts/ink_dragon.gd','kunlun/scripts/relic_flight.gd',
                     'art/icons/constellation.blend','authoring/constellation_models.py','authoring/constellation_foley.py',
                     'authoring/constellation_actors.svg','authoring/bake_constellation_actors.gd',
                     'kunlun/assets/gear/constellation_actors.png','kunlun/scripts/constellation_ink.gd',
                     'kunlun/scripts/constellation.gd','kunlun/scripts/star_weave.gd','kunlun/scripts/resonance_guide.gd',
                     'kunlun/tests/constellation.gd','kunlun/tests/constellation_ink.gd','kunlun/tests/seeking.gd',
                     'kunlun/tests/star_reactions.gd','kunlun/tests/star_reactions_ink.gd',
                     *(f'kunlun/assets/gear/{i}.png' for i in range(54)),
                     *(f'kunlun/assets/sound/{prefix}{i}.wav' for prefix in ('charm','ult') for i in range(42,54)),
                     *(f'kunlun/assets/sound/bind{i}.wav' for i in range(16)),
                     'authoring/bake_marks.gd','authoring/bake_sumi.gd','authoring/mountain_hand.svg',
                     'authoring/soul_talisman.svg','authoring/soul_stamp.svg','kunlun/scripts/sword_ink.gd',
                     'kunlun/assets/swordplay/sumi_trails.png','kunlun/assets/swordplay/mountain_hand.png',
                     'kunlun/assets/swordplay/soul_stamp.png','kunlun/assets/swordplay/soul_talisman.png',
                     'kunlun/scripts/enemy_wash.gd','kunlun/scripts/relic_ink_silk.gd','kunlun/scripts/vault_ink_trails.gd',
                     'kunlun/tests/sword_ink_review.gd','kunlun/tests/relic_ink_gestures.gd','kunlun/tests/vault_ink_rhythm.gd',
                     'authoring/yao_sockets.json','authoring/ink_cels.cjs','authoring/bake_incursion.py',
                     'authoring/wanbaolu.gd','authoring/wanbaolu.html','authoring/check_wanbaolu.cjs',
                     'authoring/relic_offers.gd','authoring/relic_journey.gd','authoring/relic_stress.gd',
                     'authoring/check_package.py','authoring/check_package.gd','authoring/check_gates.gd','authoring/check_gate_input.gd','authoring/terms.cjs','authoring/patrol_foley.py',
                     'docs/windows.txt','docs/relics.md','docs/audio.md','docs/play.md','docs/build.md','docs/qa.md','docs/art.md','docs/actors.md',
                     'docs/press/v021-swords.jpg','docs/press/v021-flame.jpg','docs/press/v021-dragon.png',
                     'docs/press/v021-wanbaolu.png','docs/press/v021-plan.png',
                     'docs/press/v021-seek.png','docs/press/v021-reactions.png','docs/press/v021-stars.jpg',
                     'docs/press/v021-tiger.png','docs/press/v021-tide.png','docs/press/v021-relics.png',
                     'docs/press/v021-stag.jpg','docs/press/v021-feathers.jpg','docs/press/v021-joint.jpg',
                     'kunlun/scripts/patrol_ink.gd','kunlun/scripts/patrol_brush.gd','kunlun/scripts/patrol_footprint.gd',
                     'kunlun/scripts/incursion.gd','kunlun/scripts/patrol.gd','kunlun/scripts/tempest.gd',
                     'kunlun/scripts/manual.gd','kunlun/scripts/margin_notes.gd','kunlun/assets/yao/yao_60.png',
                     'kunlun/assets/sound/patrol5.wav','kunlun/assets/sound/patrol_hit5.wav','kunlun/assets/swordplay/duelist.res','kunlun/assets/yao/yao_36.png','kunlun/scripts/ridge.gd','kunlun/scripts/gpu_brush.gd','kunlun/shaders/strike_spray.gdshader','kunlun/shaders/weather_ink.gdshader','kunlun/assets/court/insights.png','kunlun/assets/court/boons.png','kunlun/assets/sound/score/rush.ogg','kunlun/assets/Earshot-notices.txt','tools/shortcut.vbs','kunlun/scripts/easy_play.gd','docs/press/gate.png','docs/press/streak.png','docs/press/hd-choice.png','docs/press/ridge-fight.png','docs/press/ridge-map.png','docs/press/ridge-stats.png','README.md']:
            require(archive.read(PREFIX+'/'+item)==(ROOT/item).read_bytes(), '源码包文件有异 '+item)
    require((DIST / (PREFIX + '-Gameplay.mp4')).stat().st_size > 1000000, '缺少演示视频')
    check_reference(DIST/(PREFIX+'-Wanbaolu.html'))
    files=sorted(DIST.glob(PREFIX+'-*'))
    require(len(files)==6, '需要两端、离线版、万宝录、演示和源码包')
    contents=''.join(digest(item)+'  '+item.name+chr(10) for item in files)
    (DIST / 'SHA256SUMS.txt').write_bytes(contents.encode('ascii'))
    print('Source and release digests',git('rev-parse','HEAD'))

def verify():
    head=git('rev-parse','HEAD')
    require(not git('status','--porcelain'), '核对期间发现本地变更')
    refs=git('ls-remote','--symref','origin','HEAD','refs/heads/main','refs/tags/v'+VERSION).splitlines()
    require('ref: refs/heads/main\tHEAD' in refs and head+'\trefs/heads/main' in refs and head+'\trefs/tags/v'+VERSION in refs, 'main 与标签未指向交付提交')
    with ZipFile(DIST / (PREFIX+'-Source.zip')) as archive:
        require(archive.comment.decode()==head, '源码包的提交不匹配')
    lines=(DIST/'SHA256SUMS.txt').read_text('ascii').splitlines()
    check_reference(DIST/(PREFIX+'-Wanbaolu.html'))
    wanted={PREFIX+'-'+end for end in ['Windows-x64.zip','Web.zip','Offline.html','Wanbaolu.html','Gameplay.mp4','Source.zip']}
    require(len(lines)==6 and {line.split('  ',1)[1] for line in lines}==wanted, '校验清单不完整')
    for line in lines:
        expect,name=line.split('  ',1)
        require(digest(DIST/name)==expect, '本地校验值不符 '+name)
    print('Verified origin/main, tag, archives',head)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source',action='store_true')
    parser.add_argument('--verify',action='store_true')
    args=parser.parse_args()
    check_playable()
    if args.source:source_pack()
    if args.verify:verify()
