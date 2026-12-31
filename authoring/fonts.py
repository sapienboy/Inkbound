"""Build renamed OFL subsets. Original fonts stay outside the game project."""
from fontTools.ttLib import TTFont
from fontTools import subset
from pathlib import Path
import re,sys
D=Path(__file__).resolve().parents[1]
K=D/'kunlun'
A=K/'assets/type'
use=set(''.join(chr(n) for n in range(32,127))+'　。！？·，、×')
for p in [*K.glob('scripts/*.gd'),K/'assets/valley.json',K/'project.godot']:
    use.update(p.read_text(encoding='utf8'))
if sys.argv[1:]==['--check']:
    # Check shipped files without the artist's original fonts. The UI sets
    # MountainKai as the explicit fallback for JiangBrush at startup.
    printable={c for c in use if c.isprintable() or c=='　'}
    def chars(name):
        with TTFont(A/(name+'.ttf')) as font:
            return {chr(point) for point in font.getBestCmap()}
    kai=chars('MountainKai')
    brush=chars('JiangBrush')
    missing=''.join(sorted(printable-kai))
    if missing:
        raise SystemExit('正文缺字 '+missing)
    if 'BRUSH.set_fallbacks([FONT])' not in (K/'scripts/interface.gd').read_text('utf8'):
        raise SystemExit('请先核对标题的后备字体')
    han=set(re.findall('[一-鿿]',''.join(use)))
    print('PASS',len(han),'个汉字，标题用楷体补齐',''.join(sorted(han-brush)) or '无')
    raise SystemExit(0)
for orig,family in [('wenkai.ttf','MountainKai'),('brush.ttf','JiangBrush')]:
    if len(sys.argv)>1 and sys.argv[1]!=family:continue
    font=TTFont(D/'review'/'fonts'/orig,recalcTimestamp=False)
    opt=subset.Options()
    opt.name_IDs +=[13,14]
    sub=subset.Subsetter(options=opt)
    sub.populate(text=''.join(sorted(use)))
    sub.subset(font)
    for rec in font['name'].names:
        if rec.nameID in (1,3,4,6,16,18,20,21,25):rec.string=family.encode(rec.getEncoding())
    font.save(A/(family+'.ttf'))
    print(family,len(font.getBestCmap()))
