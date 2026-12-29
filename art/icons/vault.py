"""Inkbound. Twenty-four relics sculpted in Blender 4.4.3.
Run blender -b --factory-startup --python-exit-code 1 -P art/icons/vault.py
or pass a subset of indices after --. Files are edited in their own scenes.
"""
from pathlib import Path
D=Path(__file__).resolve().parent
exec(compile((D/'items.py').read_text('utf8'),'items.py','exec'))
wood=enamel('枣木','925235',.14,.45,'4F211C')
rose=enamel('海棠','DF5C5A',.19,.411,'942434')
silk=enamel('绢金','F8D29A',.07,.46,'AB693A')
bone=enamel('玉骨','E8E3BD',.17,.377,'BC956A')
teal=enamel('青铜','408782',.5,.396,'264138')
blackwood=enamel('乌木','312329',.17,.49,'140D23')
slate=enamel('青石','697589',.19,.438,'2A3145')
leaf=enamel('梅青','5EAB82',.21,.396,'175E55')
acid=enamel('翡色','AFE365',.21,.268,'357252',.05,.118)

def stone(x,y,z,w,c,p=None):
    gem((x,y,z),(w,w*.48,w),gold,18,9,'鎏金托',p)
    loop((x,y-w*.41,z),w*.786,w*.786,.129*w,bright,parent=p)
    gem((x,y-w*.51,z),(w*.721,w*.3,w*.721),c,16,8,'宝石',p)
def ring(z,w,material=bright,r=.031,p=None):
    loop((0,0,z),w,w,r,material,flat=True,parent=p,n=36)
def knot(start,stop,r,c=red,p=None,n=8):
    for j in range(n):
        z=start+j*(stop-start)/n
        ring(z,r,gold if j in [0,n-1] else c,abs(stop-start)/n*.509,p)
def edge(profile,colors=(dark,pearl,silver,dark),name='刃面',p=None):
    rr=[]
    for z,x,w,d in profile:
        rr.append([(x-w,0,z),(x,-d,z),(x+w,0,z),(x,d,z)])
    loft(rr,lambda i,j:colors[i],name,True,False,0,p)
def angular(points,color,depth=.046,name='镂纹',p=None,bevel=.009):
    obj=mesh(name,points,[list(range(len(points)))],color,False,0,p)
    obj.modifiers.new('厚度','SOLIDIFY').thickness=depth
    rim=obj.modifiers.new('圆角','BEVEL')
    rim.width=bevel
    rim.segments=2
    return obj
def blade_tag(at,z,w,p=None):
    gem(at,(w,w*.781,w*.772),bright,parent=p)
    x,y,t=at
    for j in range(3):
        s=-1 if j%2 else 1
        ribbon([(x,y,t),(x+.29*s,y-.077*j,t-.19),(x+.429*s,y-.123*j,t-.371),(x+(.592+.33*j)*s,y-.131*j,t-z*1.15)],[.035,.092,.076,.014],red if j else crim,bright,parent=p)
def cloud(x,y,z,w,p=None,c=bright):
    curve([(x+w*u,y,z+abs(w)*v) for u,v in [(-.65,-.113),(-.15,-.05),(-.123,.167),(.093,.256),(.212,.07),(.512,.056),(.6,-.18),(.291,-.139),(.342,-.021)]],[abs(w)*c0 for c0 in (.014,.056,.047,.044,.047,.04,.048,.028,.001)],c,7,5,'卷云',p)
def flamelet(p=None,z=.0,x=.0,y=.0,w=1):
    for i,c in enumerate((ember,flame,lemon)):
        f=1-i*.181
        stack([(x+w*u*f,y-w*.093*i,z+w*v*f,r*w*f,r*w*f) for u,v,r in [(0,.0,.121),(.02,.078,.218),(.05,.24,.263),(.04,.379,.208),(-.042,.584,.11),(-.014,.779,.055),(.12,.94,.003)]],c,20,'火芯',p)
def lotus_petal(angle,at=(0,0,0),scale=1,c=red,parent=None):
    p=newpart('莲羽',at,rot=(0,0,angle),sz=scale,parent=parent)
    stack([(0,-r,z,w,d) for r,z,w,d in [(.071,.0,.131,.057),(.21,.073,.176,.091),(.347,.204,.19,.083),(.477,.411,.135,.054),(.537,.644,.015,.003)]],c,16,'绢瓣',p)
    curve([(0,-.231,.02),(0,-.451,.214),(0,-.538,.433),(0,-.534,.634)],[.008,.026,.019,.002],bright,parent=p)
def trailing(at,dx=-.89,h=.661,c=crim,s=1,p=None):
    x,y,z=at
    tassel([(x,y,z),(x+.098*dx,y-.012,z-.238*h),(x+.361*dx,y+.031,z-h*.628),(x+.789*dx,y+.017,z-h),(x+dx,y-.021,z-.926*h)],c,s,17,p)

def halberd():
    start(18,'破军戟')
    turn([(-2.17,.044),(-1.934,.123),(-1.798,.074),(.116,.091),(.479,.184),(.532,.129),(.664,.101)],blackwood,'乌木戟柄')
    knot(-1.902,-.867,.094,red,n=11)
    for z in (-.82,-.697,.192,.271,.481):ring(z,.119,bright,.036)
    edge([(.373,0,.124,.07),(.66,0,.189,.089),(1.246,0,.312,.132),(1.56,0,.241,.088),(2.372,0,.01,.007)],(silver,pearl,depth,ice),'戟尖')
    for s in [-1,1]:
        outline=[(.397,.163,.037,.019),(.507,.367,.098,.073),(.66,.658,.136,.085),(.99,.803,.162,.071),(1.377,.78,.138,.047),(1.68,.681,.011,.011)]
        edge([(z,x*s,w,d) for z,x,w,d in outline],(gold,pearl,jade,bronze) if s>0 else (pearl,gold,bronze,jade),'月牙')
        curve([(.007,-.039,.389),(.24*s,-.061,.63),(.441*s,-.107,.638),(.798*s,-.094,1.069),(.692*s,-.02,1.617)],[.107,.139,.126,.049,.002],gold)
        curve([(.204*s,.0,1.016),(.417*s,.0,.922),(.701*s,0,.981)],[.031,.091,.058],bronze)
        stone(.376*s,-.14,.622,.105,red)
    stone(0,-.093,.761,.207,crim)
    blade_tag((0,.041,.258),.893,.163)
    frame(18,(0,36,1),(.214,-1,.166))
def spike():
    start(19,'霜棘锥')
    for k in range(8):
        p=newpart('冰棱',rot=(0,.18+.411*(k%3)/2.,k*pi/4))
        edge([(-.179,0,.177,.164),(.291,.313,.236,.141),(1.139,.676,.126,.1),(1.67+.529*(k%2),.802,.005,.005)],(ice,pearl,frost,depth),'飞霜',p)
    stack([(0,0,z,w,w) for z,w in [(-1.876,.04),(-.313,.545),(.13,.409),(.384,.254),(.966,.302),(2.302,.002)]],lambda i,j:[depth,ice,frost,sky,ice,depth][i],6,'冰锥',None,False)
    for z,w in [(-.97,.347),(-.329,.579),(-.19,.554),(.059,.521)]:ring(z,w,gold,.076)
    for j in range(7):
        p=newpart('棘冠',rot=(0,0,j*TAU/7))
        curve([(0,-.346,-1.06),(0,-.569,-.573),(0,-.551,.0),(0,-.803,.373)],[.016,.093,.084,.006],gold,parent=p)
        stone(.0,-.616,-.295,.156,sky,p)
    loop((0,0,-2.041),.161,.193,.051,gold)
    trailing((.0,.0,-2.224),-1.131,.488,ice,1.173)
    frame(19,(-12,-29,0),(-.246,-1,.214))
def kiln():
    start(20,'炼魂炉')
    turn([(-1.28,.276),(-1.203,.896),(-1.02,.991),(-.976,.829),(-.654,1.093),(-.273,1.24),(-.05,1.193),(.215,1.011),(.343,.759),(.492,.751),(.514,.972),(.656,1.059),(.699,.994),(.544,.592),(.102,.572)],dark,'焚魂炉')
    for j in range(8):
        p=newpart('熔火窗',rot=(0,0,j*pi/4))
        angular([(-.323,-1.086,-.763),(-.329,-1.218,-.198),(-.214,-1.178,.03),(.0,-1.005,.24),(.226,-1.178,.026),(.327,-1.209,-.203),(.323,-1.07,-.761)],gold,.092,'炉门',p)
        flamelet(p,-.748,.0,-1.128,.912)
        curve([(-.316,-1.103,-.794),(-.314,-1.24,-.13),(0,-1.024,.253),(.314,-1.24,-.13),(.316,-1.103,-.794)],.054,bronze,parent=p)
    for z,w,r in [(-1.003,.963,.04),(-.865,.987,.069),(.254,.991,.084),(.461,.773,.057),(.585,1.058,.092)]:ring(z,w,bright,r)
    for s in [-1,1]:
        curve([(s*.734,.0,.306),(s*1.302,.0,.419),(s*1.519,.0,.149),(s*1.45,0,-.11),(s*1.287,0,-.032)],[.153,.16,.121,.112,.03],gold)
        stone(1.22*s,-.091,.417,.178,crim)
    for i in range(3):
        p=newpart('三足',rot=(0,0,TAU*i/3+.38))
        curve([(0,-.751,-.892),(0,-.898,-1.168),(0,-1.092,-1.477),(0,-1.231,-1.421)],[.226,.139,.116,.028],gold,parent=p)
    for j in [-1,0,1]:
        flamelet(None,.486,.474*j,.167*abs(j),1.746 if j==0 else 1.319)
    frame(20,(0,6,0),(.451,-1,.397))
def drum():
    start(21,'撼天鼓')
    turn([(-.926,.78),(-.791,1.032),(-.437,1.172),(.0,1.197),(.612,1.142),(.87,.968),(.982,.899)],red,'红漆鼓身')
    for s in [-1,1]:
        turn([(s*.851,.98),(s*.944,1.029),(s*1.021,1.03),(s*1.043,.911)],bone,'牛皮')
        for z,w in [(.65,1.126),(.831,1.069),(1.031,.991)]:ring(s*z,w,bronze,.054)
        for j in range(22):
            a=j*TAU/22
            gem((1.121*cos(a),1.121*sin(a),s*.716),.069,bright)
    for j in range(18):
        a=j*TAU/18
        curve([(.0+1.134*cos(a),1.134*sin(a),-.62),(1.226*cos(a+.21),1.226*sin(a+.21),.0),(1.12*cos(a+.346),1.12*sin(a+.346),.62)],.03,gold)
    ring(1.051,.721,red,.063)
    for j in range(8):
        a=j*pi/4
        gem((.837*cos(a),.837*sin(a),1.06),(.047,.047,.021),red)
    for j in [-1,1]:
        a=(.536*j,-1.166,.127)
        b=(-1.063*j,-1.18,1.566)
        curve([a,b],.068,wood,12,1,'槌柄')
        gem(b,(.177,.192,.189),crim)
        trailing(a,.941*j,.873,jade,1.24)
    for j in range(6):
        a=j*TAU/6.
        curve([(.063*cos(a),.063*sin(a),1.056),(.321*cos(a+.31),.321*sin(a+.31),1.062),(.621*cos(a+.573),.621*sin(a+.573),1.051)],[.094,.097,.003],red)
    frame(21,(0,25,-4),(.46,-1,.764))

def ballista():
    start(22,'天工弩台')
    turn([(-1.486,.921),(-1.357,1.034),(-1.173,1.006),(-1.11,.823),(-.844,.623),(-.795,.682),(-.64,.396),(-.16,.218)],teal,'机关座',8)
    for z,w in [(-1.378,.991),(-1.134,.912),(-.844,.639)]:ring(z,w,gold,.063)
    for j in range(8):
        p=newpart('梯台',rot=(0,0,j*pi/4))
        curve([(0,-.401,-.684),(0,-.814,-1.191),(0,-1.361,-1.413)],[.169,.138,.011],bronze,parent=p)
        gem((0,-.945,-1.231),.086,bright,parent=p)
    mount=newpart('牙轮弩架',(.0,.0,-.159),rot=(-.31,.0,.389))
    box((0,0,.078),(.969,1.893,.588),wood,.11,'机身',mount)
    for s in [-1,1]:
        axle=newpart('转轮',(.527*s,.0,.081),rot=(0,.5*pi,0),parent=mount)
        turn([(-.074,.427),(.074,.427)],bronze,'轮芯',12,parent=axle)
        for k in range(12):
            p=newpart('轮齿',rot=(0,0,k*pi/6),parent=axle)
            box((0,-.433,0),(.129,.116,.231),gold,.028,parent=p)
        gem((0,0,0),(.213,.213,.177),bright,parent=axle)
        curve([(.18*s,-.666,.252),(.854*s,-.973,.168),(1.373*s,-.54,.261),(1.663*s,-.277,.315)],[.233,.176,.113,.048],jade,parent=mount)
        curve([(.186*s,-.851,.284),(.871*s,-1.123,.176),(1.378*s,-.639,.309),(1.678*s,-.244,.387)],[.073,.066,.041,.027],bright,parent=mount)
        curve([(1.662*s,-.265,.324),(.0,.94,.473)],.026,silver,parent=mount)
        stone(.837*s,-1.148,.203,.168,cyan,mount)
    for j in range(3):
        bolt_p=newpart('矢',((j-1)*.267,.0,.412),rot=(pi*.5,.0,.0),parent=mount)
        turn([(-.923,.063),(1.172,.066)],red,'箭身',9,parent=bolt_p)
        turn([(1.073,.078),(1.198,.167),(1.734,.002)],pearl,'箭尖',5,parent=bolt_p)
        ring(1.089,.088,gold,.033,bolt_p)
    frame(22,(0,-7,-9),(.159,-1,.821))
def brush():
    start(23,'画地笔')
    turn([(-.743,.187),(1.487,.125),(1.552,.116),(1.598,.059)],blackwood,'乌木')
    for z,w,c in [(-.879,.211,gold),(-.813,.209,bright),(-.552,.211,jade),(-.478,.186,gold),(.739,.141,gold),(1.313,.146,bright),(1.473,.143,gold)]:
        ring(z,w,c,.041)
    for j in range(4):
        p=newpart('笔管金丝',rot=(.0,.0,j*pi/2))
        curve([(0,-.188,-.507),(.049,-.182,-.317),(.101,-.16,-.139),(.007,-.172,.06),(-.077,-.148,.319),(.0,-.144,.513)],[.011,.018,.025,.021,.019,.003],gold,parent=p)
    stack([(.104,0,-2.067,.014,.014),(.0,.0,-1.799,.137,.137),(-.046,.0,-1.429,.294,.294),(-.037,.0,-1.197,.311,.311),(.0,.0,-.849,.211,.211)],lambda i,j:[black,black,slate,pearl][j],36,'浓墨狼毫')
    for i in range(8):
        a=i*pi/4
        curve([(x+w*cos(a),w*sin(a),z) for x,z,w in [(.108,-2.051,.0),(-.078,-1.533,.25),(-.058,-1.208,.299),(.0,-.854,.211)]],[.003,.016,.019,.005],silver if i%2 else black)
    loop((0,0,1.734),.144,.171,.048,bronze)
    ribbon([(-.123,0,1.803),(-.517,-.05,1.636),(-.617,-.05,1.332),(-.399,-.083,1.092),(-.561,-.1,.77),(-.921,-.122,.511)],[.044,.081,.082,.105,.137,.008],crim)
    stone(0,-.203,-.694,.171,cyan)
    curve([(.088,.0,-2.071),(.193,.0,-2.176),(.651,.02,-1.839),(.993,.03,-1.379),(1.117,.02,-1.056),(1.037,0,-.943)],[.027,.094,.113,.086,.037,.004],black)
    for i in range(4):gem((1.09+.187*sin(i),0,-.836+i*.18),.097-.022*i,black)
    frame(23,(0,37,-12),(.087,-1,.169))
def hook():
    start(24,'伏潮钩')
    p=newpart('潮钩',rot=(0,.172,0))
    curve([(-.14,0,1.399),(-.372,0,.723),(-.773,0,.0),(-.876,0,-.683),(-.53,0,-1.197),(.176,.0,-1.366),(.876,0,-.959),(1.028,0,-.266),(.821,0,.372)],[.104,.193,.13,.167,.217,.238,.193,.118,.004],depth,15,7,'钩身',p)
    curve([(-.174,-.072,1.399),(-.314,-.187,.729),(-.731,-.121,.031),(-.786,-.166,-.637),(-.508,-.194,-1.127),(.176,-.201,-1.214),(.757,-.185,-.937),(.961,-.1,-.284),(.823,0,.359)],[.014,.069,.056,.081,.087,.116,.082,.071,.004],bright,10,6,'钩刃',p)
    edge([(-.516,.907,.072,.061),(-.126,.796,.219,.117),(.066,.87,.126,.095),(.526,.771,.003,.003)],(pearl,ice,depth,silver),'倒刺',p)
    loop((-.142,0,1.498),.218,.228,.096,gold,parent=p)
    for j in range(4):
        link=newpart('链环',(-.297-j*.266,.0,1.737+j*.155-.079*j*j),rot=(.147 if j%2 else .912,.476*j-.694,0),parent=p)
        loop((0,0,0),.25,.155,.062,gold if j%2 else bronze,parent=link)
    stone(.089,-.226,-1.247,.23,cyan,p)
    cloud(.0,-.292,-1.231,.659,p)
    ribbon([(-.252,.044,1.189),(-.629,.011,.834),(-1.046,.0,.71),(-1.323,.0,.327),(-1.301,.0,.091)],[.043,.117,.128,.091,.003],cyan)
    trailing((-.251,-.103,1.166),-1.23,1.121,crim,1.416)
    frame(24,(0,14,-9),(.367,-1,.181))
def lot():
    start(25,'无常签')
    for j in range(11):
        a=TAU*j/11
        h=.393*sin(j*2.51)+1.489
        p=newpart('命签',(.392*cos(a),.391*sin(a),-.113),rot=(-.231*sin(a),.231*cos(a),a+.38))
        box((0,0,.803),(.227,.088,2*h*.681),silk,.026,'竹签',p)
        box((0,-.01,.803+h*.647),(.257,.102,.243),red,.017,'封漆',p)
        for k in range(3):box((0,-.052,.803+h*.522-.123*k),(.122,.016,.048),black,.004,'墨记',p)
    turn([(-1.427,.692),(-1.266,.697),(.648,.842),(.777,.867),(.788,.742),(.0,.691)],red,'签筒')
    for z,w,c in [(-1.382,.703,bright),(-1.264,.706,dark),(-1.173,.728,bronze),(.287,.819,gold),(.491,.851,bright),(.683,.869,dark),(.778,.864,gold)]:ring(z,w,c,.054)
    for i in range(14):
        p=newpart('筒身',rot=(0,0,TAU*i/14))
        curve([(0,-.719,-1.154),(0,-.818,.299)],.024,gold,parent=p)
        gem((0,-.826,.413),.049,bright,parent=p)
    stone(.0,-.793,-.391,.567,black)
    angular([(0,-1.248,.034),(-.292,-1.273,-.371),(.0,-1.248,-.799),(.292,-1.273,-.371)],bright)
    for x in [-.087,.087]:curve([(x,-1.302,-.238),(x,-1.3,-.503)],.026,red)
    trailing((-.774,-.298,.539),-.581,1.081,jade,1.8)
    frame(25,(0,-28,0),(.312,-1,.368))
def cauldron():
    start(26,'蚀骨鼎')
    turn([(-.984,.364),(-.841,.89),(-.529,1.241),(.017,1.391),(.293,1.32),(.387,1.383),(.521,1.411),(.531,1.213),(.109,1.142)],lambda i,j:teal if i%2 else jade,'方棱鼎腹',12)
    ring(.483,1.337,bronze,.097)
    ring(.28,1.296,bright,.057)
    ring(-.712,1.065,bronze,.081)
    turn([(.214,1.176),(.3,1.159)],acid,'毒液')
    for i in range(9):
        a=i*TAU/9
        p=newpart('饕餮纹',rot=(0,0,a))
        curve([(-.367,-1.159,-.211),(-.283,-1.316,-.077),(0,-1.382,-.377),(.283,-1.316,-.077),(.367,-1.159,-.211)],[.028,.064,.072,.062,.016],gold,parent=p)
        stone(0,-1.372,-.21,.114,acid,p)
    for i in range(3):
        p=newpart('三足',rot=(0,0,TAU*i/3+.12))
        curve([(0,-.78,-.632),(0,-.868,-.991),(0,-.886,-1.413),(0,-1.056,-1.612)],[.237,.211,.129,.184],bronze,parent=p)
    for s in [-1,1]:
        curve([(.72*s,-.789,.503),(1.07*s,-.557,1.091),(1.221*s,.252,1.071),(1.09*s,.536,.472)],.092,gold)
    for j in range(8):
        a=j*TAU/8
        gem((.681*cos(a),.677*sin(a),.346+.84*(j%3==1)+.27*(j%3==2)),.083+.104*(j%2),acid,18,9)
    for i in range(2):
        curve([(.346*sin(.78*j+i*2.),-.416*cos(.44*j+i),.33+.142*j) for j in range(9)],[.114,.093,.079,.111,.081,.063,.051,.038,.004],acid if not i else leaf,9,3,'毒烟')
    frame(26,(0,3,0),(.34,-1,.381))
def solar():
    start(27,'曜日轮')
    gem((0,0,0),(.681,.381,.681),ember,38,18)
    gem((0,-.23,0),(.548,.253,.548),flame,32,16)
    for w,c,rd in [(.821,gold,.086),(.988,bronze,.083),(1.091,bright,.041),(.547,lemon,.028)]:
        loop((0,-.119 if w>.8 else -.323,0),w,w,rd,c)
    for j in range(12):
        p=newpart('金乌翎',rot=(0,j*pi/6,0))
        angular([(-.288,-.02,.876),(-.119,-.05,1.373),(.093,-.041,1.643),(.328,-.03,1.736),(.187,-.039,1.441),(.221,-.057,1.136),(.08,-.071,.876)],crim if j%2 else gold,.116,'阳羽',p,.029)
        curve([(-.191,-.21,1.),(-.07,-.188,1.347),(.256,-.18,1.681)],[.057,.051,.003],bright,parent=p)
        if j%2==0:stone(.0,-.229,.913,.156,red,p)
    for j in range(3):
        p=newpart('三足乌',rot=(0,TAU*j/3,0))
        curve([(.0,-.464,.0),(.181,-.443,.068),(.23,-.404,.266),(.121,-.354,.459)],[.029,.057,.064,.01],dark,parent=p)
    gem((0,-.481,.0),(.162,.048,.162),lemon)
    frame(27,(11,7,0),(.466,-1,.311))


def lunes():
    start(28,'弦月镰')
    for side in (-1,1):
        arm=newpart('朔' if side==1 else '望',(side*.171,-side*.157,0),rot=(0,side*.524,0))
        turn([(-1.691,.094),(-1.542,.117),(-.473,.083),(.394,.104),(.679,.193),(.814,.119)],blackwood,'乌木短柄',16,parent=arm)
        knot(-1.546,-.694,.099,depth if side==1 else purple,arm)
        for z in [-.602,.537,.749]:ring(z,.157,gold,.04,arm)
        arcs=[]
        for k in range(31):
            t=k/30
            a=-.118+t*3.369
            mid=.078+1.223*sin(a)
            w=sin(t*pi)**.681*.341+.004
            arcs.append([(side*(mid+s*w),y*w,.16+cos(a)*1.286) for s,y in [(-1,0),(-.53,-.36),(.46,-.4),(1,0),(.46,.4),(-.53,.36)]])
        loft(arcs,lambda k,j:[bright,purple if side<0 else depth,pearl,silver,depth,gold][k],'月牙刃',True,False,0,arm)
        curve([row[1] for row in arcs],.024,bright,7,1,'镶金',arm)
        curve([(0,0,.403),(-.114*side,0,.949),(-.061*side,.0,1.333),(.031*side,0,1.444)],[.106,.146,.101,.003],bronze,parent=arm)
        curve([(-.118*side,-.02,1.03),(.286*side,-.07,.891),(.826*side,-.051,.941),(1.034*side,-.03,1.043)],[.096,.064,.042,.007],gold,parent=arm)
        stone(.02,-.13,.692,.226,violet if side<0 else sky,arm)
        trailing((0,0,-1.699),.853*side,.428,crim,1.178,arm)
    frame(28,(0,-12,-11),(.18,-1,.203))

def banner():
    start(29,'招魂幡')
    turn([(-2.026,.014),(-1.777,.111),(-.147,.07),(1.566,.068),(1.681,.129),(2.196,.003)],blackwood,'幡杆')
    knot(-1.679,-.863,.084,red)
    for z in [-1.846,-.767,.441,1.424,1.647]:ring(z,.116,gold,.053)
    curve([(-.381,0,1.576),(1.626,0,1.576)],.078,bronze,12,1)
    for x in (-.433,1.716):gem((x,0,1.576),(.159,.106,.117),bright)
    for x in [.23,.736,1.196]:
        p=newpart('挂耳',(x,0,1.498),(0,0,.5*pi))
        loop((0,0,0),.156,.18,.039,gold,parent=p)
    def point(t,u):
        return (.209+1.13*u+.407*t*t+.21*sin(t*5),.226*sin(t*8+u),1.39-2.241*t+.291*t**6*cos(u*TAU))
    points=[point(k/24,u/8) for k in range(25) for u in range(9)]
    flags=[(m,m+9,m+10,m+1) for m in range(216) if m%9!=8]
    cloth=mesh('玄绢',points,flags,[purple if m%8 in (0,7) else black for m in range(len(flags))])
    cloth.modifiers.new('织物','SOLIDIFY').thickness=.026
    for u in (0,.132,.865,1):
        curve([point(j/24,u) for j in range(25)],.019 if u not in (0,1) else .043,bright if u not in (0,1) else gold,8,1)
    for t in (.013,.844,.988):curve([point(t,j/16) for j in range(17)],.042,gold)
    def front(t,u):
        x,y,z=point(t,u)
        return (x,y-.047,z)
    for s in (-1,1):
        cloud(.876,-.296,1.23,s*.44)
        curve([front(t,.5+s*u) for t,u in [(.132,0),(.241,.187),(.365,.21),(.483,0),(.585,.158),(.657,.098),(.732,0)]],[.01,.047,.067,.033,.039,.052,.004],frost if s<0 else violet)
    x,y,z=front(.343,.5)
    stone(x,y-.079,z,.163,ice)
    for u in [.0,.5,1.]:trailing(point(.98,u),.749,.598 if u!=.5 else .928,cyan if u!=.5 else crim,1.117)
    stone(0,-.068,1.691,.217,violet)
    ribbon([(.0,0,1.599),(-.303,.092,1.216),(-.594,.036,1.02),(-.478,.024,.612),(-.716,0,.301)],[.11,.157,.121,.168,.014],crim)
    frame(29,(0,-17,3),(.249,-1,.271))

def deer():
    start(30,'白鹿佩')
    loop((0,.164,0),1.087,1.083,.152,jade)
    for rad in [.936,1.234]:loop((0,.139,0),rad,rad,.027,bright)
    # A carved deer in profile, both antlers emerging from the same brow.
    curve([(-.872,0,-.261),(-.618,-.041,-.13),(-.061,-.073,-.114),(.367,-.083,.038),(.539,-.102,.536),(.503,-.116,.721)],[.113,.348,.289,.321,.227,.166],bone,18,6,'鹿身')
    curve([(.436,-.114,.682),(.623,-.105,.737),(.774,-.129,.628),(1.04,-.166,.567)],[.17,.223,.14,.094],pearl,15,6,'鹿首')
    gem((1.062,-.162,.574),(.067,.087,.058),dark)
    gem((.711,-.306,.766),(.051,.041,.048),black)
    for i in [-1,1]:
        y=-.123+.137*i
        curve([(.523,y,.863),(.257,y,1.093),(.088,y,1.369),(-.219+.106*i,y,1.42+.173*i),(-.321+.147*i,y,1.627+.194*i)],[.091,.07,.058,.039,.002],gold,9,5,'角')
        curve([(.203,y,1.14),(-.042,y,1.114),(-.321,y,1.248+.077*i)],[.048,.046,.003],bright)
        curve([(.067,y,1.323),(.128,y,1.482),(.11,y,1.612+.153*i)],[.066,.04,.002],bright)
        curve([(.446,y,.784),(.282,y,.867),(.134,y,.901)],[.054,.091,.003],bone)
        leg=[(-.546,y,-.233),(-.499+.126*i,y,-.552),(-.844-.098*i,y,-.691),(-1.081-.128*i,y,-.892+.171*i)]
        curve(leg,[.166,.119,.067,.039],pearl if i<0 else bone,12,6,'后腿')
        knee=.777+.181*i
        fore=[(.236,y,.015),(.571,y,-.177),(.739,y,-.33),(.584+.162*i,y,-.641),(.574+.233*i,y,-knee)]
        curve(fore,[.137,.118,.082,.059,.034],bone if i>0 else pearl,12,5,'前腿')
        for legtip in [fore[-1],leg[-1]]:gem(legtip,(.072,.076,.089),gold)
    curve([(-.754,-.021,-.094),(-.927,-.046,.189),(-1.131,0,.259)],[.14,.091,.001],pearl)
    for j in range(5):gem((-.596+.146*j,-.387+.024*j,.037*(j%2)-.141),.04,bright)
    cloud(-.398,-.138,.561,.722,c=cyan)
    stone(0,-.013,-1.096,.175,crim)
    trailing((0,0,-1.204),-.679,.732,cyan,1.733)
    frame(30,(0,-13,0),(.188,-1,.19))

def shield():
    start(31,'玄武盾')
    # Domed shell, stepped copper rim, separate raised scutes.
    gem((0,0,0),(1.314,.472,1.589),teal,48,24,'龟背')
    for w,y,c,r in [(1.318,-.072,bronze,.128),(1.357,-.103,bright,.048),(1.224,-.212,gold,.04)]:
        loop((0,y,0),w,w*1.22,r,c)
    def surf(x,z):
        return -.114-.459*sqrt(max(.0,1.-(x/1.412)**2-(z/1.668)**2))
    for col in (-1,0,1):
        for row in ((-1,1) if col else (-2,0,2)):
            x=col*.728
            z=row*.492
            pts=[]
            for i in range(6):
                a=TAU*i/6.
                xx=x+.485*cos(a)
                zz=z+.568*sin(a)
                pts.append((xx,surf(xx,zz),zz))
            center=(x,surf(x,z)-.054,z)
            obj=mesh('甲片',pts+[center],[(6,i,(i+1)%6) for i in range(6)],jade if row!=1 else depth,False)
            obj.modifiers.new('厚甲','SOLIDIFY').thickness=.067
            curve(pts+[pts[0]],.039,gold,8,1,'嵌丝')
    for k in range(16):
        a=TAU*k/16
        gem((1.322*sin(a),-.174,1.612*cos(a)),(.088,.077,.098),bright)
    stone(0,-.593,-.13,.427,cyan)
    for side in [-1,1]:
        curve([(0,-.546,.747),(.337*side,-.522,.686),(.631*side,-.513,.729),(1.016*side,-.344,1.119)],[.117,.126,.078,.005],gold)
        curve([(.147*side,-.499,.796),(.331*side,-.503,.722),(.424*side,-.514,.774)],[.019,.073,.002],ember)
        curve([(0,-.537,-.733),(.284*side,-.508,-.993),(.762*side,-.329,-.757)],[.078,.081,.002],bright)
    curve([(-.114,.343,-.74),(.0,.763,-.549),(.0,.763,.52),(-.114,.343,.791)],.123,wood)
    frame(31,(0,-18,0),(.52,-1,.268))


def basket():
    start(32,'散花篮')
    # Weft crosses the vertical staves on alternate sides.
    turn([(-1.038,.614),(-.937,.794),(-.416,1.087),(-.082,1.134),(-.076,1.039),(-.513,.88)],wood,'竹篮',28)
    for k in range(28):
        a=TAU*k/28
        curve([(rad*sin(a),-rad*cos(a),z) for z,rad in [(-1.016,.713),(-.94,.821),(-.44,1.117),(-.024,1.178)]],.037,silk,7,3,'篾条')
    for j in range(8):
        z=-.939+.115*j
        w=.804+.432*sin(j*.173)
        knots=[(sin(a)*(w+.042*cos(a*14+pi*j)),-cos(a)*(w+.042*cos(a*14+pi*j)),z) for a in [TAU*k/112 for k in range(113)]]
        curve(knots,.049,gold if j%3==2 else silk,7,1,'编篾')
    for z,w,c in [(-.995,.771,gold),(-.106,1.211,jade),(.013,1.241,bright)]:
        ring(z,w,c,.081)
    for s in [-1,1]:
        loop((0,s*.065,-.097),1.198,1.616,.089,bronze if s>0 else silk,0,pi)
        stone(s*1.216,-.115,-.049,.207,crim)
    for n in range(9):
        a=n*TAU/9
        p=newpart('兰叶',rot=(0,0,a))
        ribbon([(0,-.374,-.166),(.136,-.851,.018),(.26,-1.351,.198),(.344,-1.583,.463)],[.041,.224,.114,.002],leaf if n%2 else jade,cyan,parent=p,tilt=.861)
    for j in range(7):
        a=j*TAU/6
        p=newpart('芙蓉',(.738*cos(a),.663*sin(a),-.054) if j<6 else (.04,0,.286),(.297+.246*cos(a),cos(a)*.462,a+.07),1 if j==6 else .782)
        for k in range(7):
            lotus_petal(TAU*k/7,(0,0,0),.948,[rose,crim,pearl,rose,red,flame,crim][j],p)
            lotus_petal(TAU*(k+.518)/7,(0,0,.147),.616,rose if j%2 else silk,p)
        gem((0,0,.496),.148,lemon,parent=p)
    stone(0,-1.164,-.374,.231,cyan)
    trailing((.789,-.978,-.118),.533,.952,crim,1.451)
    frame(32,(0,-13,0),(.201,-1,.486))

def hourglass():
    start(33,'逆时漏')
    # The visible sand constricts at the neck. Open metal rails describe the glass.
    for s in [-1,1]:
        turn([(s*1.32,.72),(s*1.36,.979),(s*1.467,.986),(s*1.572,.711),(s*1.643,.517)],depth,'玉盖',12)
        for w,z in [(.824,1.302),(.971,1.403),(.783,1.556),(.482,1.647)]:ring(z*s,w,bright,.063)
        gem((0,0,1.682*s),(.359,.359,.126),violet)
        for k in range(9):
            a=k*TAU/9
            gem((.831*cos(a),.831*sin(a),s*1.51),.061,lemon)
        for k in range(8):
            p=newpart('水晶棱',rot=(0,0,TAU*k/8))
            curve([(0,-w,s*z) for w,z in [(.079,0),(.197,.224),(.52,.594),(.658,.841),(.673,1.134),(.598,1.28)]],[.009,.014,.019,.024,.021,.014],frost,parent=p)
        # A half-shell leaves the sand visible from the showcase angle.
        rings=[(.044,.081),(.191,.148),(.531,.48),(.862,.636),(1.193,.624),(1.264,.543)]
        pts=[(w*cos(i*pi/16),w*sin(i*pi/16),s*z) for z,w in rings for i in range(-1,18)]
        faces=[(i,i+1,i+20,i+19) for i in range(95) if i%19!=18]
        mesh('琉璃',pts,faces,[purple if i%3 else depth for i in range(len(faces))])
    for k in range(3):
        a=TAU*k/3+.88
        p=newpart('立柱',rot=(0,0,a))
        curve([(0,-w,z) for z,w in [(-1.378,.864),(-.967,.869),(0,.772),(.97,.861),(1.381,.844)]],[.091,.064,.041,.062,.089],bronze,10,5,'铜柱',p)
        for z in [-1.19,.0,1.19]:
            stone(0,-.859 if z else -.763,z,.128,violet,p)
    turn([(.047,.031),(.137,.076),(.588,.472),(.927,.614),(.948,.038)],silk,'流沙')
    curve([(0,0,.093),(0,0,-.978)],.021,lemon)
    turn([(-1.262,.512),(-1.209,.598),(-1.083,.562),(-.791,.008)],bright,'沙锥')
    for k in range(9):gem((.095*sin(k*7.7),-.09*cos(k*2.79),-.066-.111*k),.026+.019*(k%2),lemon)
    ring(.0,.164,bright,.047)
    for a in [.124,3.265]:
        loop((0,0,0),1.386,1.386,.036,gold,a,a+1.254)
        arrow=newpart('回时',rot=(0,-a,0))
        angular([(1.386,0,-.219),(1.277,0,.101),(1.476,0,.076)],bright,p=arrow)

    frame(33,(0,24,-8),(.164,-1,.282))

def fish():
    start(34,'双鱼玦')
    # Two carved fish clasp, with a notch beside the tail of each.
    for s in [-1,1]:
        p=newpart('玄鱼' if s<0 else '阳鱼',rot=(0,0 if s<0 else pi,0))
        c=ice if s<0 else crim
        base=depth if s<0 else red
        eye=cyan if s<0 else flame
        spine=[(-.997,.296),(-.787,.628),(-.438,.809),(.021,.761),(.407,.626),(.731,.363),(.866,.068),(.889,-.184),(.854,-.394)]
        widths=[.029,.311,.45,.471,.394,.286,.223,.166,.097]
        body=[(x,.016,z) for x,z in spine]
        curve(body,widths,c,24,7,'鱼身',p)
        curve([(x,-.131*w,z+.791*w) for (x,z),w in zip(spine,widths)],[.031,.136,.197,.202,.218,.149,.108,.08,.028],base,parent=p)
        for j in range(4):
            ox=.043+.202*j
            z=.796-.067*j-.029*j*j
            w=.478-.044*j
            curve([(ox-.089,-.796*w,z+.148),(ox+.116,-.96*w,z),(ox+.034,-.891*w,z-.116)],[.006,.033,.007],bright,parent=p)
        curve([(-.79,-.216,.414),(-.481,-.436,.636),(-.523,-.418,.859),(-.422,-.348,1.06)],[.011,.028,.036,.006],gold,parent=p)
        stone(-.698,-.344,.621,.128,black,p)
        for side in [-1,1]:
            tail=[(.854,-.028,-.331),(.889+side*.146,-.267,-.547),(.939+side*.211,-.346,-.811),(.968+side*.381,-.401,-1.073+.186*side)]
            ribbon(tail,[.036,.158,.099,.003],eye,bright,parent=p)
        ribbon([(.12,-.379,.692),(.32,-.487,.443),(.36,-.312,.16),(.293,-.101,.027)],[.04,.135,.104,.003],eye,bright,parent=p)
        loop((0,.11,0),1.362,1.365,.056,gold,-.231,2.573,parent=p)
    gem((0,-.114,0),.177,lemon)
    loop((0,.122,1.429),.139,.169,.054,bright)
    trailing((-.394,.118,-1.263),-.737,.539,crim,1.251)
    frame(34,(6,-12,0),(.188,-1,.233))


def wine():
    start(35,'醉仙壶')
    # A flattened travelling flask, cork, side spout and real carrying strap.
    rr=[(-1.336,.524),(-1.291,.704),(-1.178,.692),(-1.057,.819),(-.744,1.064),(-.342,1.111),(.119,1.038),(.461,.837),(.678,.554),(.782,.374),(.981,.303),(1.298,.29),(1.369,.373),(1.448,.358)]
    stack([(0,0,z,w,w*.76) for z,w in rr],jade,48,'酒瓷')
    for z,w,r,m in [(-1.268,.694,.057,bright),(-1.187,.734,.04,gold),(.522,.776,.034,bright),(.733,.474,.073,gold),(1.313,.372,.064,bright)]:
        loop((0,0,z),w,w*.76,r,m,flat=True)
    turn([(1.443,.297),(1.651,.33),(1.693,.281)],wood,'木塞')
    for z,w in [(1.54,.319),(1.62,.334)]:ring(z,w,gold,.039)
    loop((0,.0,1.723),.141,.189,.038,gold)
    curve([(.861,.0,-.381),(1.257,.0,-.192),(1.344,.0,.437),(1.549,.0,.917),(1.714,.0,1.029)],[.312,.241,.164,.143,.184],jade,16,6,'壶嘴')
    end=newpart('壶口',(1.707,0,1.023),(0,.861,0))
    ring(0,.17,bright,.043,end)
    gem((0,0,.019),(.14,.14,.02),black,parent=end)
    curve([(-.414,.0,.712),(-1.142,.0,.874),(-1.504,.0,.573),(-1.418,.0,.0),(-.876,.0,-.379)],[.127,.097,.123,.116,.143],gold,16,6,'提梁')
    stone(-.102,-.81,-.339,.702,silk)
    # A black brush character for the wine label.
    for path,thick in [
            ([(-.531,.0),(-.373,-.081)],[.049,.033]),([(-.581,-.251),(-.446,-.321)],[.049,.028]),
            ([(-.517,-.617),(-.312,-.413)],[.062,.007]),([(-.267,-.069),(.266,-.027)],[.027,.052]),
            ([(-.223,-.221),(-.223,-.674),(.178,-.645),(.207,-.224),(-.223,-.221)],[.028,.029,.035,.04,.024]),
            ([(-.078,-.036),(-.094,-.349),(-.188,-.423)],[.026,.044,.01]),
            ([(.047,-.036),(.039,-.344),(.181,-.373)],[.027,.036,.012]),
            ([(-.204,-.517),(.163,-.494)],[.033,.021])]:
        curve([(.861*x+.116,-1.384,.876*z-.056) for x,z in path],thick,black,8,2,'酒')
    ribbon([(-.314,0,.869),(-.811,-.462,1.102),(-1.126,-.42,.851),(-1.369,-.357,.728),(-1.744,-.264,.98)],[.062,.139,.186,.143,.01],crim)
    knot(.831,1.071,.347,red,None,4)
    trailing((-.336,-.076,.904),-1.194,1.266,crim,1.916)
    frame(35,(6,-12,0),(.284,-1,.238))

def flute():
    start(36,'青竹笛')
    # Hollow tube, separate inset fingerholes, bamboo nodes and lacquer bindings.
    turn([(-2.238,.162),(-2.16,.192),(-1.579,.169),(-1.218,.173),(-.257,.183),(.646,.174),(1.298,.184),(2.074,.178),(2.232,.157),(2.24,.12),(-2.23,.119),(-2.238,.162)],leaf,'青竹',32,cap=False)
    for z in (-2.118,-1.543,.098,1.041,2.085):
        knot(z-.106,z+.087,.178,red if z in (-1.543,1.041) else jade,n=4)
        for dist in [-.136,.117]:ring(z+dist,.185,bright,.021)
    for z in [-1.291,-1.078,-.896,-.685,-.47,-.277,.572,1.611]:
        gem((0,-.172,z),(.074,.019,.077),black,12,6,'笛孔')
        loop((0,-.167,z),.081,.086,.012,gold)
    for z in (-2.22,2.214):ring(z,.173,bright,.033)
    for j in [-1,1]:
        curve([(.111*j,-.159,-.034),(.162*j,-.122,.444),(.13*j,-.099,.919)],.018,gold)
    loop((.097,.02,1.103),.149,.191,.034,gold)
    strand=[(.112,0,1.081),(.508,-.096,.744),(.569,-.178,.328),(.804,-.166,.189)]
    curve(strand,.037,crim)
    stone(.788,-.156,.178,.154,cyan)
    gem((.879,-.184,.043),.092,gold)
    ribbon([(.225,.012,1.047),(.789,.04,.912),(1.004,.059,.584),(1.337,.138,.481),(1.326,.226,.713)],[.049,.109,.073,.051,.003],crim)
    trailing((.879,-.192,-.039),.954,1.211,red,1.96)
    for x,z,t in [(-.141,1.714,-1.),(.148,1.783,1.)]:
        ribbon([(x,.034,z),(x+.143*t,.021,z+.174),(x+.519*t,.047,z+.346)],[.054,.137,.004],jade)
    frame(36,(0,52,0),(.168,-1,.339))

def boots():
    start(37,'追风靴')
    for s in (-1,1):
        p=newpart('云履',(.413*s,.493*s,.376*s),(.094,.127*s,-.111+.178*s),1. if s<0 else .897)
        def lasts(rr,c,name):
            return stack([(x,0,z,w,d) for z,x,w,d in rr],c,24,name,p)
        lasts([(-1.087,.296,1.031,.392),(-1.013,.296,1.113,.448),(-.902,.278,1.178,.467)],dark,'云底')
        lasts([(-.966,.278,1.181,.474),(-.867,.263,1.194,.476)],gold,'夹金')
        lasts([(-.866,.26,1.19,.472),(-.682,.21,1.107,.466),(-.481,.013,.861,.428),(-.292,-.24,.583,.41),(.012,-.328,.483,.374),(.644,-.387,.552,.434),(.959,-.423,.629,.471),(1.101,-.433,.658,.497),(1.059,-.433,.52,.4),(.68,-.41,.476,.368)],jade,'靴面')
        for w,d,z,x,c in [(.645,.484,1.106,-.427,bright),(.615,.478,.924,-.421,gold),(.494,.402,.129,-.311,bronze)]:
            loop((x,0,z),w,d,.057,c,flat=True,parent=p)
        curve([(.857,.0,-.744),(1.244,.0,-.728),(1.507,.0,-.547),(1.484,.0,-.276),(1.338,.0,-.21)],[.349,.266,.175,.108,.018],jade,14,5,'翘头',p)
        curve([(.394,-.399,-.882),(1.05,-.346,-.873),(1.502,-.186,-.668),(1.566,-.106,-.348),(1.374,-.041,-.219)],[.071,.073,.067,.044,.002],gold,parent=p)
        for j in range(3):
            x=-.043-.102*j
            y=-.432-.024*j
            z=-.147+.237*j
            curve([(x,y,z),(x-.411,y-.016,z+.092),(x-.746,y+.036,z+.227),(x-.969-.133*j,y+.158,z+.467)],[.043,.083,.071,.002],pearl if j%2 else cyan,parent=p)
        cloud(.398,-.447,-.641,.677,p)
        stone(-.227,-.441,-.148,.213,ice,p)
        ribbon([(-.831,.0,.938),(-1.294,.017,.693),(-1.631,.015,.684),(-1.891,0,1.017)],[.039,.119,.146,.002],crim,parent=p)
    frame(37,(0,-21,3),(.432,-1,.345))

def whisk():
    start(38,'洗尘拂')
    turn([(-2.121,.074),(-2.031,.103),(.266,.123),(.381,.177),(.544,.144)],wood,'拂柄')
    knot(-1.881,-.911,.114,jade,n=12)
    for z,w in [(-2.061,.101),(-.84,.122),(-.761,.118),(.211,.146),(.389,.192),(.527,.146)]:ring(z,w,bright,.042)
    stone(.0,-.192,.382,.129,cyan)
    loop((0,0,-2.231),.089,.131,.038,gold)
    for k in range(53):
        a=TAU*k/53.
        f=.376+.612*(k%5)/4.
        x=cos(a)*f
        y=sin(a)*f
        path=[(.0,.0,.486),(.061,.0,.927),(.392,.0,1.283),(.977,.0,1.304),(1.357,.0,.926),(1.432,.0,.457),(1.361,.0,-.221),(1.069,.0,-.619)]
        coords=[]
        for j,(u,v,z) in enumerate(path):
            r=[.072,.237,.276,.284,.371,.443,.47,.643][j]
            coords.append((u+cos(j*.467)*x*r,v+r*y,z+sin(j*.467)*x*r+.089*sin(k)*j/7))
        curve(coords,[.034,.071,.092,.091,.073,.056,.041,.003],pearl if k%5 else frost if k%3 else silk,7,4,'白麈丝')
    ribbon([(.0,.0,.252),(-.264,.0,.049),(-.443,.05,-.267),(-.763,.071,-.418),(-1.138,.114,-.282)],[.043,.134,.143,.126,.014],red)
    trailing((.0,.0,.286),-.808,1.255,crim,1.034)
    frame(38,(0,21,-5),(.191,-1,.151))


def ruler():
    start(39,'连山尺')
    box((0,0,0),(.882,.311,3.983),slate,.077,'青石尺身')
    box((0,-.129,.039),(.683,.084,3.678),black,.033,'乌金尺面')
    for s in (-1,1):
        box((.397*s,-.146,0),(.056,.112,3.854),bright,.016,'嵌金')
        box((0,0,1.886*s),(.973,.384,.229),bronze,.048,'铜箍')
        box((0,0,1.773*s),(.961,.417,.052),bright,.018,'压边')
    for i in range(24):
        z=-1.416+.124*i
        length=.342 if i%5==0 else .157 if i%2==0 else .094
        box((.318-.5*length,-.187,z),(length,.047,.046 if i%5==0 else .032),bright if i%5==0 else gold,.009,'尺刻')
    for j in range(3):
        h=.821*j-1.138
        curve([(-.29,-.206,h-.221),(-.164,-.217,h-.041),(-.132,-.238,h+.246),(-.038,-.232,h+.412),(.024,-.215,h+.269),(.117,-.201,h+.239)],[.016,.067,.053,.051,.045,.005],teal,parent=None)
    # A raised ridge comes off the top like a seal.
    for x,z,w in [(-.277,2.269,.237),(.267,2.32,.204),(0,2.62,.327)]:
        edge([(1.922,x,w,.132),(2.146,x-.043,w*.877,.194),(z,x+.027,.017,.021)],(jade,bright,teal,gold),'山峰')
    stone(0,-.192,1.731,.216,cyan)
    loop((0,0,-2.061),.107,.133,.057,bronze)
    ribbon([(0,.0,-2.151),(-.286,.0,-2.073),(-.643,.103,-1.877),(-.791,.076,-1.499),(-1.167,-.021,-1.167)],[.047,.117,.176,.128,.008],crim)
    frame(39,(0,34,0),(.286,-1,.161))

def fox():
    start(40,'千幻狐面')
    # Curved lacquer mould. Each opening is an actual boundary in the surface.
    def shell(x,z):
        return (x,-.211-.513*max(.0,1.-.548*x*x-.247*z*z)-.249*max(.0,1.-2.258*abs(x))*max(.0,1.-abs(z+.52)),z)
    for s in (-1,1):
        pts=[]
        for x,z in [(.0,-1.423),(.426,-1.166),(1.086,-.602),(1.324,-.027),(1.238,.523),(.84,.976),(0,1.154),(.0,.619),(.0,-.024),(.0,-.827)]:
            pts.append(shell(x*s,z))
        for x,z in [(.33,-.461),(.504,-.462),(.846,-.26),(1.024,.059),(.85,.002),(.541,-.097),(.335,-.244),(.248,-.317),(.231,-.391),(.264,-.432)]:
            pts.append(shell(x*s,z))
        cells=[(i,(i+1)%10,(i+1)%10+10,i+10) for i in range(10)]
        panel=mesh('面胎',pts,cells if s>0 else [v[::-1] for v in cells],bone,True)
        panel.modifiers.new('漆胎','SOLIDIFY').thickness=.094
        trim=panel.modifiers.new('打磨','BEVEL')
        trim.width=.029
        trim.segments=3
        ear=[(.397,.819),(.98,1.497),(1.329,1.798),(1.357,1.353),(1.246,.509),(.962,.319)]
        earpts=[shell(x*s,z) for x,z in ear]
        angular(earpts,bone,.139,'狐耳',bevel=.044)
        curve(earpts[:5],[.056,.089,.062,.074,.057],gold)
        angular([(s*x,-.469,z) for x,z in [(.646,.832),(1.242,1.586),(1.177,.623),(.963,.419)]],crim,.067,'耳朱')
        curve(pts[10:]+[pts[10]],.049,black,9,2,'眼眶')
        def paint(x,z,bias=.059):
            a,b,c=shell(s*x,z)
            return (a,b-bias,c)
        curve([paint(x,z) for x,z in [(.223,-.272),(.441,-.014),(.834,.143),(1.113,.347),(1.198,.574)]],[.011,.063,.097,.068,.003],crim,10,6,'朱漆眉')
        curve([paint(x,z) for x,z in [(.412,-.669),(.733,-.579),(1.131,-.242)]],[.007,.063,.014],red)
        curve([paint(x,z) for x,z in [(.297,-.762),(.566,-.728),(.78,-.581)]],[.004,.037,.001],gold)
        curve([paint(x,z) for x,z in [(.024,.109),(.187,.341),(.282,.678),(.494,.841)]],[.013,.074,.081,.004],crim)
        curve([paint(x,z) for x,z in [(.0,-1.073),(.153,-1.113),(.274,-1.122)]],[.031,.029,.003],black)
        stone(1.172*s,-.371,-.391,.156,violet)
        trailing((1.173*s,-.351,-.497),.414*s,.968,red,1.404)
    gem((.0,-.865,-.926),(.161,.106,.09),black)
    stone(0,-.697,.584,.165,red)
    frame(40,(4,-11,0),(.179,-1,.14))

def compass():
    start(41,'混元盘')
    # Five jade insets, outer eight trigrams, and a bronze south-pointing spoon.
    turn([(-.372,1.086),(-.279,1.378),(-.026,1.581),(.086,1.639),(.224,1.587),(.271,1.452)],blackwood,'罗盘底',8)
    turn([(.273,1.405),(.351,1.435)],jade,'玉环',48)
    turn([(.339,.92),(.399,.94)],dark,'天池',36)
    for z,w,c,r in [(-.199,1.388,bronze,.072),(.163,1.493,gold,.057),(.359,1.431,bright,.048),(.389,.963,gold,.051),(.452,.66,bright,.021)]:
        ring(z,w,c,r)
    for j in range(8):
        p=newpart('卦位',rot=(0,0,j*TAU/8))
        for i in range(3):
            z=.374
            y=-1.079-.109*i
            for x in ([0] if (j>>i)&1 else [-.137,.137]):
                box((x,y,z),(.501 if x==0 else .194,.062,.043),bright,.012,'卦爻',p)
        for x in [-.346,.346]:gem((x,-1.188,.354),.047,bright,parent=p)
        box((0,-1.502,.154),(.214,.129,.221),bronze,.026,'铜榫',p)
    for j,c in enumerate((pearl,cyan,ice,crim,gold)):
        p=newpart('五行',rot=(0,0,TAU*j/5.))
        gem((0,-.793,.407),(.143,.14,.059),gold,parent=p)
        gem((0,-.793,.481),(.094,.087,.081),c,parent=p)
    dish=newpart('司南',(.0,.0,.553),(0,0,-.581))
    gem((.0,.241,.0),(.312,.37,.227),bright,24,12,'磁勺',dish)
    curve([(0,.0,.0),(0,-.39,.079),(.0,-.716,.176),(.0,-1.189,.248)],[.136,.094,.067,.012],gold,14,6,'司南柄',dish)
    gem((0,.284,.182),(.182,.249,.07),red,parent=dish)
    frame(41,(28,-4,9),(.319,-1,.431))

MAKERS=(halberd,spike,kiln,drum,ballista,brush,hook,lot,cauldron,solar,
        lunes,banner,deer,shield,basket,hourglass,fish,wine,flute,boots,
        whisk,ruler,fox,compass)

def render():
    selected=set(map(int,sys.argv[sys.argv.index('--')+1:])) if '--' in sys.argv else set(range(18,42))
    background=bpy.context.scene
    for i,make in enumerate(MAKERS,18):
        make()
        scene=SC[-1]
        assert scene['relic_index']==i
        scene.cycles.samples=18
        scene.render.filepath='//../../kunlun/assets/gear/'+str(i)+'.png'
    bpy.context.window.scene=SC[0]
    bpy.data.scenes.remove(background)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(D/'vault.blend'),compress=True,relative_remap=False)
    for scene in SC:
        idx=scene['relic_index']
        if idx not in selected:continue
        bpy.context.window.scene=scene
        bpy.ops.render.render(write_still=True,scene=scene.name)

if __name__=='__main__':render()
