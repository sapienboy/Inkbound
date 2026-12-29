"""Twelve original charms. Coordinates z up. Rebuild using Blender 4.4.3 in background."""
from pathlib import Path
D=Path(__file__).resolve().parent
exec(compile((D/'items.py').read_text('utf8'),'items.py','exec'))
wood=enamel('乌木','733729',.22,.43,'2A1F23')
ink=enamel('松烟','142331',.35,.34,'080E1A')
coral=enamel('珊瑚','E86B57',.18,.35,'9A2440')
silk=enamel('绢面','F6E4B9',.06,.5,'CE9465')
moss=enamel('铜绿','3C8480',.57,.41,'132A32')
paper=enamel('鹤羽','EFE6D5',.08,.56,'B4CED2')
def ovalset(x,y,z,r,c,p=None):
    gem((x,y,z),(r,r*.46,r),gold,parent=p)
    loop((x,y-r*.38,z),r*.79,r*.79,.031,bright,parent=p)
    gem((x,y-r*.508,z),(r*.684,r*.326,r*.68),c,parent=p)
def circ(a,w=1): return (sin(a)*w,-cos(a)*w)
def binding(x,y,z,h,w,c,par=None):
    for j in range(9):
        a=z+h*j/9
        turn([(a,w*.913),(a+.006,w),(a+h/11,w),(a+h/10,w*.902)],c if j%3 else bronze,n=20,xy=(x,y),parent=par)
def bow():
    start(6,'穿云弩')
    stack([(0,0,z,w,w*.58) for z,w in [(-1.583,.153),(-1.519,.216),(-.932,.136),(-.671,.164),(.136,.281),(.451,.215),(.869,.165)]],wood,16,'弩身')
    binding(0,0,-1.46,.81,.177,jade)
    for z in [-1.53,-.71,-.14,.433,.729]:
        turn([(z-.05,.215),(z+.05,.215)],bronze,'弦枕',32)
        loop((0,0,z),.226,.226,.02,bright,flat=True)
    for s in (-1,1):
        arc=[(.11,.22),(.62,.501),(.962,.393),(1.373,.176),(1.632,.24),(1.778,.452)]
        for y,width,c in [(0,.134,jade),(-.116,.054,gold),(-.158,.018,bright)]:
            curve([(x*s,y,z) for x,z in arc],[width*t for t in (1.34,1.12,.96,.742,.57,.037)],c,12,6,'弓臂')
        curve([(1.661*s,-.08,.296),(0,-.147,-.789)],.019,pearl,7,1,'弦')
        curve([(.399*s,-.069,.239),(.421*s,-.056,.639),(.715*s,-.021,.731)],[.082,.068,.003],bronze,9,5)
        ovalset(.61*s,-.157,.479,.141,crim)
        curve([(.177*s,-.136,-.549),(.193*s,-.17,.652)],.032,bright)
        feather=newpart('羽箭',(.132*s,-.203,.024),rot=(0,s*.147,0))
        curve([(0,0,-.643),(0,0,1.067)],.028,crim,parent=feather)
        stack([(0,0,z,w,w*.59) for z,w in [(.911,.013),(.977,.108),(1.342,.009)]],silver,4,'箭镞',feather,False)
    ovalset(0,-.246,.279,.278,cyan)
    curve([(0,-.247,.427),(0,-.246,1.417)],.035,bright)
    stack([(0,-.242,z,w,w*.56) for z,w in [(1.117,.041),(1.209,.168),(1.65,.008)]],pearl,4,'锋',None,False)
    tassel([(0,0,-1.527),(-.14,0,-1.739),(-.57,-.08,-1.836),(-1.073,-.083,-1.611)],crim,1.29)
    frame(6,(-9,25,4),(.342,-1,.39))
def tide():
    start(7,'定海珠')
    gem((0,0,.18),1.04,depth,80,40,'夜海')
    for j in range(4):
        pts=[]
        for k in range(68):
            a=-1.36+k*.048
            z=.23*sin(a*3.37+j*.46)+j*.158-.216
            x,y=circ(a,sqrt(1.096-z*z))
            pts.append((x,y,z+.18))
        curve(pts,[.004+(.062 if j%2 else .029)*sin(pi*k/67)**.75 for k in range(68)],sky if j%2 else frost,8,1)
    for i in range(14):
        a=i*.572-.847;z=.41+.46*sin(i*.937+1)
        x,y=circ(a,sqrt(1.105-z*z))
        gem((x,y,z+.18),.077 if i%3==1 else .042,pearl)
    for a in [0,.473]:
        p=newpart('月轨',rot=(.27,-.28,a))
        loop((0,0,.17),1.194,1.194,.045 if a else .076,bright if a else gold,parent=p)
    turn([(-1.103,.324),(-.943,.476),(-.921,.583),(-.854,.51),(-.72,.64),(-.593,.723)],bronze,'潮托')
    for j in range(9):
        p=newpart('浪花',rot=(0,0,j*TAU/9))
        curve([(-.34,-.42,-.92),(0,-.731,-.617),(.124,-.99,-.21),(.385,-1.026,-.03),(.472,-1.068,-.19),(.384,-1.106,-.196)],[.07,.136,.092,.087,.051,.006],gold if j%2 else cyan,parent=p)
        curve([(0,-.627,-.865),(.247,-1.024,-.506),(.03,-1.06,-.295)],[.027,.074,.004],bright,parent=p)
    ovalset(0,-.757,-.784,.178,ice)
    gem((0,0,-1.197),(.123,.123,.232),sky)
    frame(7,(-5,11,4),(.11,-1,.154))
def shrine():
    start(8,'镇岳碑')
    box((0,0,.129),(1.33,.632,2.498),ink,.157,'碑身')
    for z,w,d,h,c in [(-1.356,1.956,1.073,.293,dark),(-1.267,1.963,1.114,.066,gold),(-1.085,1.714,.92,.297,moss),(-.911,1.652,.913,.094,bright),(.963,1.531,.761,.124,gold),(1.1,1.771,.899,.262,moss),(1.22,1.911,.939,.091,bronze),(1.319,1.587,.867,.143,ink)]:
        box((0,0,z),(w,d,h),c,min(.069,h*.23),'碑冠')
    for s in [-1,1]:
        for k in range(3):
            x=s*(.581-k*.041)
            box((x,-.307,0),(.039,.053,1.77),gold if k==0 else bronze,.012)
        curve([(0,0,1.55),(.618*s,-.091,1.453),(.981*s,-.132,1.325),(1.231*s,-.179,1.463)],[.154,.167,.117,.007],gold,12,6)
        curve([(.51*s,-.33,-.791),(.697*s,-.33,-.513),(.879*s,-.331,-.588),(.739*s,-.335,-.697)],[.082,.066,.062,.028],moss)
        ovalset(s*.652,-.372,1.117,.136,jade)
    for x,z,sx,sz in [(0,.078,.119,1.326),(-.313,-.164,.119,.72),(.313,-.164,.119,.72),(0,-.523,.756,.127)]:
        box((x,-.341,z),(sx,.034,sz),bright,.012,'篆山')
    ovalset(0,-.36,1.337,.224,crim)
    for k in range(8):gem((-.718+.205*k,-.541,-1.343),.046,bright)
    ribbon([(-.873,.07,1.352),(-1.028,.048,.682),(-.849,-.067,.136),(-1.032,-.211,-.231)],[.127,.173,.146,.024],red)
    frame(8,(0,-16,0),(.555,-1,.26))
def axe():
    start(9,'开天斧')
    turn([(-1.92,.124),(-1.864,.154),(-.33,.113),(.59,.176),(1.337,.133),(1.711,.018)],wood)
    binding(0,0,-1.726,.914,.16,ink)
    for z in [-1.849,-.861,-.35,.369,1.114,1.35]:
        loop((0,0,z),.146,.146,.06,bright,flat=True)
    for s,wide in [(1,1.),(-1,.581)]:
        rows=[(-.43,1.264,1.268),(-.143,.751,1.46),(.233,.172,1.537),(.757,.122,1.509),(1.06,.331,1.391),(1.335,.743,1.186),(1.697,.93,.932)]
        rings=[]
        for z,x1,x2 in rows:
            a=s*x1*wide;b=s*x2*wide
            rings.append([(a,0,z),(a*.71+b*.29,-.173,z),(a*.183+b*.817,-.106,z),(b,0,z),(a*.183+b*.817,.106,z),(a*.71+b*.29,.173,z)])
        loft(rings,lambda k,j: [dark,depth,pearl,pearl,depth,dark][k],'斧刃',True,False)
        for a,b,y,rd in [(.69,.31,-.171,.034),(.272,.728,-.137,.017)]:
            curve([(s*wide*(x1*a+x2*b),y,z) for z,x1,x2 in rows],rd,gold)
        ovalset(.743*wide*s,-.131,.56,.197 if s==1 else .126,ember)
    for s in [-1,1]:
        curve([(0,-.132,-.321),(.311*s,-.219,.229),(.278*s,-.216,.731),(0,-.12,1.38)],[.024,.123,.119,.062],gold)
    ovalset(0,-.236,.48,.282,crim)
    tassel([(0,.016,-.242),(-.216,0,-.317),(-.679,.114,-.436),(-1.042,.122,-.862),(-1.367,.117,-.954)],crim,1.76)
    frame(9,(0,31,-7),(.263,-1,.133))
def crane():
    start(10,'纸鹤笺')
    def paper_piece(vertices,faces,cols,name):
        o=mesh(name,vertices,faces,cols,False)
        o.modifiers.new('厚纸','SOLIDIFY').thickness=.026
        b=o.modifiers.new('折边','BEVEL');b.width=.011;b.segments=2
        for a,b in zip(vertices,vertices[1:]):
            curve([a,b],.012,bright,7,1)
    for s in [-1,1]:
        pts=[(.451,s*.096,.143),(.216,s*.862,.582),(-.443,s*1.871,1.293),(-.668,s*.514,.074),(-.414,s*.03,-.077),(-.046,s*.796,.282)]
        paper_piece(pts,[(0,1,5),(1,2,5),(2,3,5),(3,4,5),(4,0,5)],[paper,silk,pearl,paper,silk],'雪翼')
        paper_piece([pts[2],(-.147,s*1.411,.981),(-.51,s*1.392,.858)],[(0,1,2)],[crim],'翅尖')
        paper_piece([(0,0,.773),(.642,0,.111),(.046,.439*s,-.406),(-.563,0,-.103)],[(0,1,2),(0,2,3)],[silk,paper],'鹤身')
    paths=[[(0,0,-.17),(.539,0,.091),(1.127,0,1.243),(1.643,0,.911)],[(0,0,-.16),(-.669,0,.102),(-1.693,0,.79)]]
    for i,path in enumerate(paths):
        widths=[.173,.192,.097,.006] if not i else [.219,.156,.007]
        loft([[(x,y-d,z),(x-d,y,z+.038),(x,y+d,z),(x+d,y,z-.038)] for (x,y,z),d in zip(path,widths)],lambda k,j:ink if j==2 else paper if k%2 else silk,'折线',True,False)
    gem((1.135,0,1.249),(.111,.097,.074),red)
    ovalset(1.183,-.096,1.181,.053,ink)
    ovalset(0,-.358,-.226,.132,cyan)
    tassel([(0,0,-.327),(.062,0,-.471),(-.176,.021,-.837),(-.563,.03,-1.231),(-.83,.04,-1.289)],crim,1.37)
    frame(10,(-13,-16,0),(-.671,-1,.487))
def fan():
    start(11,'青风扇')
    span=2.491
    for i in range(15):
        a=-span/2+span*i/14
        p=newpart('扇骨',rot=(0,a,0))
        curve([(0,-.07,-.431),(0,-.093,1.32),(0,-.082,2.18)],[.066 if i in (0,14) else .035,.043,.029],bright if i in (0,14) else bronze,9,1,'扇骨',p)
        if i<14:
            b=a+span/14
            strips=[]
            for z in [.831,1.004,1.189,1.842,2.052,2.103]:
                strips.append([(z*sin(t),y,z*cos(t)) for t,y in [(a,.0),((a+b)*.5,-.133),(b,0)]])
            pts=[v for row in strips for v in row];faces=[];mat=[]
            for j in range(5):
                for k in [0,1]:
                    m=j*3+k; faces.append([m,m+1,m+4,m+3])
                    mat.append([bronze,jade,cyan if k else moss,jade,bright][j])
            ob=mesh('绢扇折面',pts,faces,mat,False)
            ob.modifiers.new('纸面','SOLIDIFY').thickness=.015
    for j in range(4):
        a=-.879+j*.59
        part=newpart('祥云',rot=(0,a,0))
        curve([(-.391,-.152,1.24),(-.074,-.171,1.412),(-.047,-.171,1.64),(.172,-.171,1.672),(.242,-.171,1.485),(.071,-.171,1.451),(.102,-.171,1.57)],[.008,.035,.041,.032,.03,.022,.004],pearl,parent=part)
    ovalset(0,-.148,0,.19,red)
    tassel([(0,0,-.268),(-.211,0,-.449),(-.517,0,-.558),(-1.131,0,-.712),(-1.392,0,-.912)],jade,1.74)
    frame(11,(-4,-21,0),(.159,-1,.187))


def render(makers,path):
    for build in makers:build()
    bpy.context.window.scene=SC[0]
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(D/path),compress=True)
    ids=set(map(int,sys.argv[sys.argv.index('--')+1:])) if '--' in sys.argv else set(range(6,18))
    for scn in SC:
        if scn["relic_index"] in ids:
            bpy.context.window.scene=scn
            bpy.ops.render.render(write_still=True,scene=scn.name)




def lotus():
    start(12,'血莲灯')
    turn([(-1.273,.561),(-1.196,.586),(-1.092,.491),(-1.041,.29),(-.864,.198),(-.827,.342),(-.69,.173),(-.368,.451),(-.211,.764),(-.14,.951),(.016,.996)],bronze,'莲台')
    for z,rad in [(-1.235,.581),(-.82,.323),(-.242,.736),(-.13,.946)]:
        loop((0,0,z),rad,rad,.048,bright,flat=True)
    for j in range(10):
        a=TAU*j/10
        x,y=circ(a,.86)
        gem((x,y,-.213),.127,red)
    for row in range(3):
        for j in range([10,8,7][row]):
            a=TAU*j/[10,8,7][row]+row*.392
            p=newpart('红莲瓣',rot=(0,0,a))
            rr=[(0,-r,z,w,.052) for r,z,w in [(.117,-.24,.121),(.58-.146*row,-.12+.174*row,.286),(.923-.176*row,-.082+.29*row,.335), (1.303-.281*row,.146+.305*row,.231), (1.609-.409*row,.531+.316*row,.014)]]
            stack(rr,[red,crim,coral][row],16,'莲瓣',p)
            for s in [-1,1]:
                curve([(s*.99*w,y-.024,z) for _,y,z,w,_ in rr],[.023,.038,.032,.021,.007],gold if row<2 else bright,parent=p)
            curve([(0,y-.052,z) for _,y,z,w,_ in rr],[.019,.033,.03,.022,.003],coral if row<2 else lemon,parent=p)
    for k in range(3):
        t=k/3
        stack([(x*(1-t),-.29*t,z-.342*t,r*(1-t*.62),r*(1-t*.62)) for x,z,r in [(0,.42,.12),(0,.59,.39),(-.03,.898,.424),(-.182,1.326,.214),(.056,1.747,.076),(.12,1.993,.003)]],[ember,flame,lemon][k],32,'灯焰')
    frame(12,(-3,-12,0),(.311,-1,.333))
def cord():
    start(13,'缚妖索')
    def point(t):
        angle=t*TAU*1.77
        rad=1.1+.168*sin(5.*t)
        return V((cos(angle)*rad,.321*sin(2.*angle)-.641*t,sin(angle)*rad*.943+.86*t-.343))
    for strand in range(4):
        pts=[]
        for k in range(287):
            t=k/286.
            a=t*TAU*27+strand*TAU*.25
            d=sin(a)*.061
            pts.append(point(t)+V((cos(t*TAU*1.77)*d,.061*cos(a),sin(t*TAU*1.77)*d)))
        curve(pts,.057,[gold,bright,bronze,gold][strand],7,1,'绞丝金索')
    for k in range(9):
        pp=point(.1*k+.057)
        gem(pp,.144,crim)
        gem(pp+V((0,-.113,0)),.066,bright)
    tip=point(0)
    curve([tip,tip+V((-.253,.1,-.621)),(.027,-.182,-.996),(-.289,-.28,-.377),(.067,-.33,-.077),(.274,-.34,-.263)],[.122,.093,.104,.088,.115,.004],silver)
    ovalset(0,-.58,-.274,.279,cyan)
    tail=point(1)
    tassel([tail,tail+V((-.016,-.16,-.23)),(.219,-.931,-1.041),(-.639,-.922,-1.419),(-1.123,-.93,-1.341)],crim,1.78,27)
    frame(13,(-9,-26,4),(.191,-1,.11))
def gameboard():
    start(14,'天机棋盘')
    box((0,0,0),(2.812,.37,2.812),wood,.12)
    box((0,-.199,0),(2.561,.114,2.559),moss,.03,'玉棋枰')
    for s in [-1,1]:
        for a in [-1,1]:
            x=s*1.273;z=a*1.273
            box((x,-.163,z),(.32,.206,.32),gold,.063)
            ovalset(x,-.269,z,.106,jade)
        box((0,-.223,1.287*s),(2.47,.082,.074),gold)
        box((1.287*s,-.223,0),(.074,.082,2.47),gold)
    for j in range(9):
        t=(j-4)*.278
        for a,b in [(0,t),(t,0)]:
            box((a,-.26,b),(.022 if b==0 and a!=0 else 2.262,.028,2.26 if b==0 and a!=0 else .021),bright,.005)
    box((0,-.26,0),(.022,.028,2.262),bright)
    for k,stones in enumerate([[(0,0),(-1,1),(2,0),(1,-2),(-1,-3),(-2,-2),(2,1),(3,2)],[(0,1),(1,2),(-1,0),(-2,-1),(0,-3),(-3,-2),(1,0)]]):
        for x,z in stones:
            gem((x*.278,-.302,z*.278),(.132,.082,.132),pearl if k else black,24,10,'棋子')
    for x,z,c in [(-1.367,-.682,black),(-1.099,-1.137,pearl),(-.673,-1.652,black)]:
        gem((x,-.61,z),(.259,.161,.259),c,32,16)
        loop((x,-.621,z),.25,.248,.019,gold)
    frame(14,(21,23,-12),(.453,-1,.536))
def inkwell():
    start(15,'墨龙砚')
    stack([(0,0,z,w,w*.869) for z,w in [(-.523,1.32),(-.428,1.481),(-.124,1.616),(.046,1.607),(.128,1.434),(.076,1.183),(-.098,1.086),(-.124,.017)]],ink,54,'砚台')
    for w,z,t,c in [(1.501,-.388,.051,gold),(1.602,-.061,.047,moss),(1.558,.043,.031,bright),(1.096,.041,.03,gold)]:
        loop((0,0,z),w,w*.867,t,c,flat=True)
    gem((0,0,-.093),(1.106,.936,.046),black,48)
    curve([(-1.219,-.256,.039),(-1.423,.519,.162),(-.803,1.163,.213),(.183,1.201,.302),(.697,.917,.696),(.417,.685,1.009),(-.109,.42,.72)],[.006,.116,.156,.181,.197,.215,.211],gold,16,7,'蟠龙')
    for j in range(13):
        a=TAU*(j/24.-.011)
        gem((1.312*cos(a),1.09*sin(a),.122+sin(a)*.156),(.063,.071,.144),bright)
    gem((-.176,.514,.771),(.314,.28,.255),jade,18,12)
    gem((-.416,.373,.693),(.239,.201,.124),bright)
    for s in [-1,1]:
        y=.51+s*.226
        gem((-.302,y,.848),.059,crim)
        curve([(-.129,y,.889),(.017,y+.128*s,1.271),(.293,y+.211*s,1.432)],[.073,.044,.005],gold)
        curve([(-.449,.334,.698),(-.761,.179+.132*s,.766),(-1.046,.096+s*.217,.684),(-1.162,.14+s*.218,.97)],[.012,.027,.023,.003],bright)
    handle=newpart('墨笔',(.277,-.586,.473),(0,.979,.201))
    turn([(-1.766,.0),(-1.469,.127),(-1.213,.183),(-.953,.122)],pearl,'毫',parent=handle)
    turn([(-1.789,.0),(-1.463,.132),(-1.291,.177)],black,'墨',parent=handle)
    turn([(-.963,.121),(-.714,.102),(1.615,.081),(1.662,.028)],red,'朱管',parent=handle)
    for z in [-.941,-.736,1.511,1.61]:loop((0,0,z),.104,.104,.032,bright,flat=True,parent=handle)
    frame(15,(0,8,0),(-.42,-1,.663))
def parasol():
    start(16,'天罡伞')
    turn([(-1.651,.126),(-1.521,.11),(.238,.078),(.797,.066)],wood,'伞柄')
    binding(0,0,-1.624,.531,.119,red)
    for i in range(20):
        a=i*TAU/20
        p=newpart('伞骨',rot=(0,0,a))
        arc=[(.0,.698),(.664,.619),(1.087,.427),(1.537,.072)]
        curve([(0,-r,z-.045) for r,z in arc],.026,bronze,parent=p)
        curve([(0,0,-.34),(0,-.988,.381)],.034,gold,parent=p)
        pts=[];faces=[];cols=[]
        for rad,z in arc:
            for j in range(7):
                t=j*.3141593/6.
                pts.append((rad*sin(t),-rad*cos(t),z+.032*sin(10*t)))
        for j in range(3):
            for k in range(6):
                ix=j*7+k
                faces.append((ix,ix+7,ix+8,ix+1))
                cols.append(([crim,red,coral,red][i%4] if j!=1 else crim))
        mesh('油纸',pts,faces,cols,True,0,p)
        for r1,z in [(1.526,.078),(1.4,.19),(.662,.662)]:
            curve([(r1*sin(t),-r1*cos(t),z+.031*sin(10*t)) for t in [0,.097,.157,.223,.314]],.02 if r1>1.48 else .012,bright,parent=p)
        if i%2==1:
            gem((0,-1.535,-.009),.051,bright,parent=p)
            tassel([(0,-1.535,-.041),(0,-1.547,-.13),(.11,-1.554,-.444),(.187,-1.553,-.582)],jade,.76,9,p)
        else:
            curve([(.087,-.657,.641),(.087,-.91,.561),(.229,-1.166,.419)],[.038,.087,.007],silk,parent=p)
    turn([(.698,.263),(.763,.163),(.851,.078),(1.021,.011)],gold,'伞顶')
    gem((0,0,.847),.142,cyan)
    frame(16,(7,-33,0),(.457,-1,.563))
def lute():
    start(17,'无弦琴')
    rings=[(-1.917,.322),(-1.858,.364),(-1.701,.353),(-1.568,.291),(-1.34,.347),(-.983,.344),(-.914,.292),(-.755,.339),(.187,.432),(.582,.464),(.699,.402),(.903,.397),(1.068,.475),(1.411,.491),(1.532,.42),(1.819,.511),(1.942,.517)]
    stack([(0,0,z,w,.23) for z,w in rings],wood,24,'琴身')
    for s in [-1,1]:
        curve([(s*x,0,t) for t,x in rings],.024,gold,8,3)
        for z in [-1.751,-1.633,1.531,1.815]:
            gem((s*.346,-.161,z),.059,bright)
    for z,w in [(1.612,.944),(-1.57,.638)]:
        box((0,-.182,z),(w,.159,.114),bright,.039)
        box((0,-.259,z),(w,.054,.042),jade,.023)
    for i in range(7):
        x=(i-3)*.084
        curve([(x,0,-1.898),(x*.834,-.29,-1.553),(x*1.34,-.296,1.632),(x*1.36,-.106,1.932)],.009 if i%2 else .014,pearl if i%2 else bright,6,1,'金线')
    for i in range(13):
        t=-1.277+.187*i
        gem((.238+.034*t,-.198,t),.039 if i%4==0 else .026,pearl)
    ovalset(-.006,-.224,1.189,.188,cyan)
    for s in [-1,1]:
        curve([(s*.372,0,1.713),(s*.639,-.055,1.294),(s*.787,-.119,.581)],[.056,.035,.038],jade)
        tassel([(s*.787,-.119,.581),(s*.777,-.128,.439),(s*.716,-.15,-.073),(s*.57,-.156,-.463)],cyan,1.317,17)
    frame(17,(0,48,0),(-.142,-1,.219))

render((bow,tide,shrine,axe,crane,fan,lotus,cord,gameboard,inkwell,parasol,lute),'wonders.blend')
