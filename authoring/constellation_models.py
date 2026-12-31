"""Original Inkbound models, 42–53. Uses the existing 4.4.3 modelling kit,
pigments, camera fit and studio lighting. Run in a clean, background Blender:
blender -b --factory-startup --disable-autoexec -t 2 --python-exit-code 1 -P authoring/constellation_models.py -- --out review/stars
Add --blend for the editable set destined for art/icons/constellation.blend.
For previews, --only 42 43 renders two objects. Production icons are 384px
RGBA at the original scale, no posterisation, border or second resize.
"""
from pathlib import Path
import argparse, sys, importlib.util, math
import bpy
from math import cos,sin,pi,sqrt,radians as rad
if not bpy.app.background:
    raise RuntimeError("Run as a separate background job")
sys.dont_write_bytecode=True
arg=argparse.ArgumentParser()
arg.add_argument('--out',type=Path,default=Path('review/stars'))
arg.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[1])
arg.add_argument('--only',type=int,nargs='+',choices=range(42,54))
arg.add_argument('--blend',action='store_true')
arg.add_argument('--samples',type=int,default=48)
arg.add_argument('--resolution',type=int,default=384)
args=arg.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
OUT=args.out.resolve()
OUT.mkdir(exist_ok=True,parents=True)
spec=importlib.util.spec_from_file_location('relic_tools',args.root.resolve()/'art/icons/vault.py')
M=importlib.util.module_from_spec(spec)
spec.loader.exec_module(M)
from mathutils import Vector as Vec
tau=2.*pi
gem,loop,part,curve,box,loft,stack,turn=M.gem,M.loop,M.newpart,M.curve,M.box,M.loft,M.stack,M.turn
gold,bright,bronze,silk,dark,black=M.gold,M.bright,M.bronze,M.silk,M.dark,M.black
emerald,jade,cyan,ice,sky,pearl=M.leaf,M.jade,M.cyan,M.ice,M.sky,M.pearl
red,crim,ember,flame,lemon=M.red,M.crim,M.ember,M.flame,M.lemon
wood,ebony,slate,silver,snow=M.wood,M.blackwood,M.slate,M.silver,M.frost
blue=M.depth
def cup(at,size,col=jade,p=None):
    x,y,z=at
    return part('宝台',(x,y,z),sz=size,parent=p)
def disc(at,r,depth,col,p=None):
    ring=part('镜面',at,(pi/2.,0.,0.),parent=p)
    turn([(-depth*.5,r*.91),(-depth*.35,r),(depth*.31,r),(depth*.5,r*.92)],col,parent=ring)
    return ring
def cord(at,path,col=crim,p=None,w=.06):
    curve([at]+path,[w]*(len(path)+1),col,9,6,'系绳',p)
def star(at,r,p=None,c=bright):
    x,y,z=at
    for j in range(4):
        a=j*pi*.5
        v=Vec((cos(a),0,sin(a)))
        w=Vec((-sin(a),0,cos(a)))
        head=Vec(at)+v*r*(.79 if j%2==0 else 1.)
        stem=Vec(at)+v*r*.188
        rr=[[tuple(Vec(at)+w*r*u+Vec((0,d,0))*r) for u,d in ((-.244,0),(.0,-.136),(.244,0),(0,.136))],
            [tuple(stem+w*r*u+Vec((0,d,0))*r) for u,d in ((-.132,0),(0,-.074),(.132,0),(0,.074))],
            [tuple(head+w*r*u*.003+Vec((0,d*.003,0))*r) for u,d in ((-.13,0),(0,-.1),(.13,0),(0,.1))]]
        loft(rr,lambda i,k:c if i%2 else lemon,'星芒',True,False,0,p)
    gem((x,y-r*.119,z),r*.209,lemon,parent=p)
def spindle(at,r,col=red,p=None):
    M.stone(*at,r,col,p)

def knot_pendant(at,size,cord_tone=crim,dx=-.289):
    # Threaded teardrop. The bead, cap and tuft share the same centreline.
    x,y,z=at
    pin=part('缨扣',at,sz=size)
    loop((0,0,0),.081,.123,.027,gold,parent=pin)
    loop((0,0,-.154),.061,.088,.021,bright,parent=pin)
    gem((0,0,-.287),(.114,.103,.128),cord_tone,24,13,'玛瑙',pin)
    turn([(-.479,.108),(-.392,.084),(-.361,.035)],gold,'缨帽',32,parent=pin)
    M.tassel([(0,0,-.459),(.052*dx,-.01,-.542),(.169*dx,.002,-.653),
              (.565*dx,.024,-.884),(dx,-.035,-1.038)],cord_tone,1.11,21,pin)

def lamp():
    M.start(42,'七星灯')
    turn([(-1.51,.54),(-1.46,.78),(-1.32,.74),(-1.29,.58),(-1.17,.407),(-1.10,.37),(-1.031,.533),(-.951,.477),(-.906,.292),(-.718,.163),(-.541,.167),(.85,.093)],jade,'覆莲灯座')
    for z,r,w in [(-1.464,.713,.068),(-1.328,.712,.043),(-1.14,.422,.033),(-1.019,.511,.042),(-.929,.364,.05),(-.65,.174,.029),(.281,.119,.042),(.71,.147,.049)]:
        M.ring(z,r,bright,w)
    for j in range(11):
        a=tau*j/11.
        x,y=cos(a),sin(a)
        curve([(x*.635,y*.635,-1.334),(x*.58,y*.58,-1.283),(x*.413,y*.413,-1.144)],[.028,.051,.012],gold)
    gem((0,0,-.397),(.327,.334,.347),gold)
    spindle((0,-.234,-.39),.24,crim)
    for hand in [-1,1]:
        for distance,h in [(1.32,-.012),(.932,.722),(.51,.214)]:
            x=hand*distance
            y=.223 if h>.4 else -.164
            curve([(0,0,-.611),(x*.561,0,-.752+.24*h),(x*.972,y,-.49+.38*h),(x,y,h-.106)],[.089,.071,.052,.093],gold,12,7,'灯枝')
        curve([(hand*.684,-.073,-.627),(hand*.994,-.23,-.78),(hand*1.074,-.239,-.562),(hand*.914,-.259,-.484),(hand*.936,-.247,-.613)],[.067,.07,.059,.052,.016],bright)
        knot_pendant((hand*1.042,-.251,-.763),.539,crim,hand*.379)
    # A lotus crown and fluted base anchor the central socket.
    for i in range(9):
        M.lotus_petal(tau*i/9,(.0,.0,-1.174),.579,jade if i%2 else M.teal)
        a=tau*i/9
        gem((.71*cos(a),.71*sin(a),-1.403),(.062,.062,.058),cyan)
    for i,(x,y,z) in enumerate([(0.,0.,1.031),(-1.32,-.164,-.012),(1.32,-.164,-.012),(-.932,.223,.722),(.932,.223,.722),(-.51,-.164,.214),(.51,-.164,.214)]):
        p=cup((x,y,z),1.12 if i==0 else .83)
        turn([(-.15,.094),(-.089,.166),(-.018,.284),(.066,.321),(.102,.348),(.128,.296),(.023,.164)],gold,'托盏',32,parent=p)
        M.ring(.094,.318,bright,.036,p)
        M.ring(-.046,.217,jade,.049,p)
        for q in range(6):
            piece=part('灯瓣',rot=(0,0,q*pi/3),parent=p)
            gem((0,-.267,.036),(.091,.047,.087),cyan,parent=piece)
            M.lotus_petal(q*pi/3,(.0,.0,-.154),.607,M.teal if q%2 else jade,p)
        M.ring(.139,.321,bright,.03,p)
        M.flamelet(p,.136,.0,.0,.73 if not i else .609)
        M.ribbon([(-.116,-.042,.224),(-.167,-.142,.359),(-.142,-.052,.477),(.033,-.03,.62),(.062,.014,.751)],
                 [.003,.073,.052,.032,.002],ember,lemon,'焰尾',p)
    M.frame(42,(0,-6,0),(.209,-1.,.244))

def needle():
    M.start(43,'引星针')
    # Three distinct silhouettes. Keep negative space between the shafts
    # and let a single length of silk tie the otherwise separate tools.
    for i,(x,y,z,a,scale) in enumerate([(0.,-.139,.007,0.,1.),(-.51,.015,.016,.149,.883),(.514,.102,-.048,-.156,.827)]):
        p=part('穿星针',(x,y,z),(0,a,0),scale)
        M.edge([(-2.28,.0,.003,.003),(-1.197,0,.116,.073),(.548,.0,.163,.107),(.83,.0,.113,.083)],
               (silver,pearl,blue,ice),'银刺',p)
        for side in (-1,1):
            curve([(side*.006,-.029,-1.99),(side*.036,-.078,-.668),
                   (side*.068,-.081,.311),(side*.0,-.077,.543)],[.004,.016,.017,.003],
                  blue if side<0 else gold,7,5,'血槽',p)
        turn([(.484,.109),(.589,.178),(.691,.133),(.848,.144),(1.112,.139),(1.184,.1)],jade,'翠钿',36,parent=p)
        for t in [.548,.661,.763,1.034,1.134]:M.ring(t,.149,gold,.032,p)
        loop((0,.0,1.492),.189,.353,.061,gold,parent=p)
        loop((0,-.056,1.498),.181,.339,.016,bright,parent=p)
        spindle((0,-.143,.896),.169 if i==0 else .129,crim if not i else cyan,p)
    thread=[(-1.339,.183,.651),(-1.044,.241,1.304),(-.572,.069,1.729),
            (-.317,-.199,1.644),(.008,-.271,1.478),(.385,.249,1.208),(.861,.016,1.174),
            (1.261,-.122,.833),(1.219,-.342,.291),(.673,-.368,.038),
            (-.409,-.316,-.253),(-.981,-.253,-.732),(-.837,-.109,-1.081),(-.464,.15,-1.187)]
    M.ribbon(thread,[.003,.058,.1,.089,.057,.067,.141,.16,.132,.089,.052,.046,.029,.002],
             cyan,bright,'引星绦',None,98)
    for i,(x,y,z) in enumerate([(-1.16,.177,1.087),(1.263,-.351,.56),(-.856,-.311,-.553)]):
        gem((x,y,z),.076,gold,24,12,'穿珠')
        star((x,y-.056,z),.176 if i!=1 else .234)
    M.frame(43,(2,32,-5),(.211,-1.,.192))

def sphere():
    M.start(44,'浑天仪')
    turn([(-1.59,.794),(-1.486,1.04),(-1.364,1.012),(-1.326,.77),(-1.23,.644),(-1.17,.328),(-.931,.292)],black,'星盘座')
    for z,r in [(-1.511,.971),(-1.391,1.003),(-1.306,.701),(-1.197,.457)]:M.ring(z,r,bright,.051)
    for hand in [-1,1]:
        curve([(hand*.561,0.,-1.313),(hand*.98,0.,-1.031),(hand*1.252,0.,-.514),(hand*1.43,0.,.245)],[.13,.107,.084,.105],gold,12,7,'双耳')
        spindle((hand*1.419,-.058,.233),.18,crim)
    for j in range(14):
        p=part('星盘鳞',(0,0,0),(0,0,j*tau/14))
        curve([(-.166,-.764,-1.348),(-.12,-.675,-1.243),(.014,-.524,-1.158),
               (.14,-.666,-1.236),(.202,-.807,-1.341)],[.016,.043,.045,.039,.006],gold,parent=p)
        gem((0,-1.024,-1.45),(.043,.035,.042),cyan,parent=p)
    for i,(r,rot,metal) in enumerate([(1.39,(0.,0.,0.),gold),(1.231,(1.427,.437,.133),bronze),(1.157,(.262,-.458,1.032),bright),(.933,(.17,.451,-.48),jade)]):
        p=part('游规',(0.,0.,.249),rot)
        loop((0,0,0),r,r,.073 if i!=1 else .089,metal,n=72,parent=p)
        loop((0,-.056,0),r,r,.022,bright,n=72,parent=p)
        if i==0:
            for j in range(24):
                a=tau*j/24
                v=Vec((cos(a),0,sin(a)))
                curve([tuple(v*(r-.064)),tuple(v*(r-.157 if j%3 else r-.237))],.027,bronze,7,1,'刻线',p)
        a=(1.022,3.194,1.713,4.866)[i]
        gem((r*cos(a),-.047,r*sin(a)),.124 if i==0 else .202,cyan if i%2 else crim,parent=p)
    gem((0.,0.,.249),.627,blue,52,33,'星海')
    dipper=[]
    for j,(x,z) in enumerate([(-.517,.192),(-.319,.237),(-.177,.169),(-.072,.056),(.186,.046),(.261,-.168),(.0,-.227)]):
        y=-sqrt(max(.0,.635**2-x*x-z*z))
        v=(x,y,z+.249)
        dipper.append(v)
        gem(v,.052 if j not in [1,4] else .063,lemon)
    path=[]
    for a,b in zip(dipper,dipper[1:]+dipper[3:4]):
        for i in range(8):
            mid=Vec(a).lerp(Vec(b),i/7.)
            mid.y=-sqrt(max(.0,.634**2-mid.x**2-(mid.z-.249)**2))
            path.append(tuple(mid))
    curve(path,.012,gold,8,1,'北斗')
    for j in range(16):
        a=j*2.41
        x=.55*cos(a)
        z=.466*sin(a)
        gem((x,-sqrt(.631**2-x*x-z*z),z+.249),.015+.007*(j%2),bright)
    curve([(0.,0.,-1.09),(0.,0.,1.77)],.061,bright)
    star((0,-.096,1.74),.264)
    for hand in (-1,1):
        curve([(hand*1.437,0.,.204),(hand*1.5,-.041,-.124),(hand*1.317,-.106,-.74),
               (hand*.956,-.088,-.932),(hand*.867,-.06,-.764),(hand*1.031,-.068,-.689),
               (hand*1.066,-.108,-.821)],[.064,.102,.113,.073,.057,.036,.003],jade,14,5,'盘龙须')
        gem((hand*1.422,.024,-.381),.069,bright)
    M.frame(44,(-6,11,0),(.375,-1.,.317))

def feather(origin,angle,length,width,color,edge,parent=None):
    quill=part('金脊羽',origin,(0,angle,0),length,parent)
    stack([(x,0,z,w*width,d) for x,z,w,d in [(0,-.079,.07,.021),(-.016,.073,.42,.039),
           (-.057,.288,.933,.059),(-.038,.451,1.,.054),(.002,.63,.933,.045),
           (.066,.846,.489,.021),(.115,.987,.102,.007),(.136,1.04,.003,.001)]],
          color,25,'羽片',quill)
    curve([(0,-.034,.058),(-.032,-.061,.267),(-.032,-.058,.506),
           (.003,-.049,.645),(.073,-.024,.882),(.131,.0,1.03)],
          [.005,.018,.016,.014,.008,.001],edge,9,6,'筋',quill)
    for j in range(3):
        u=j*.1
        curve([(-.035+u*.14,-.053,.32+u),(-.063+u*.12,-.055,.36+u),
               (-width*(1.-u*.41)-.014+.13*u,-.012,.529+u)],
              [.009,.006,.0004],edge,7,3,'羽纹',quill)

def hawk():
    M.start(45,'唤鹰哨')
    # The bore and the neck are one instrument. Swept feathers form its
    # hand guard. The beak hooks down over the air slot.
    p=part('青玉哨管',(-.172,.01,-.478),(0,.428,0))
    turn([(-1.436,.076),(-1.424,.251),(-1.356,.283),(-1.294,.256),(-1.254,.209),
          (-.958,.192),(-.416,.212),(.224,.27),(.367,.344),(.659,.346),
          (.702,.215),(.205,.123),(-.928,.088),(-1.436,.076)],jade,'吹孔',56,parent=p,cap=False)
    for z,a in [(-1.386,.27),(-1.294,.256),(-.981,.199),(-.912,.201),(.226,.269),(.319,.328),(.393,.338)]:
        M.ring(z,a,bright,.034,p)
    for i in range(3):
        z=-.672+i*.328
        y=-.192-i*.017
        gem((.0,y,z),(.096,.027,.084),black,24,9,'指孔',p)
        loop((0,y-.018,z),.099,.086,.018,gold,parent=p)
    for s in [-1,1]:
        curve([(s*.071,-.153,-.862),(.149*s,-.148,-.393),(.173*s,-.151,-.089),(.184*s,-.17,.104)],
              [.005,.021,.024,.002],bright,9,3,'云边',p)
    loop((.216,0,-1.154),.126,.107,.039,gold,parent=p)
    gem((.371,-.017,-1.177),.084,crim,parent=p)
    M.tassel([(.396,-.011,-1.182),(.538,-.01,-1.164),(.744,-.022,-1.113),
              (.958,.09,-.91),(1.012,.041,-.653),(1.167,-.106,-.422)],crim,1.127,22,p)
    # A jade inset and the upturned tips of a cast metal wing.
    for j in range(7):
        origin=(-.086-.056*j,.089-.027*j,.119-j*.018)
        feather(origin,-.736-.219*j,2.06-.169*j,.114 if j<4 else .155,
                [jade,cyan,jade,blue,jade,blue,jade][j],bright)
    for j in range(5):
        feather((-.088,-.114-.012*j,.116-j*.032),-.969-.189*j,1.254-.108*j,
                .153,pearl if j%2==0 else M.bone,gold)
    # The skull tapers into the neck instead of a spherical bird head.
    fluted([(-.324,.0,.18,.04,.079),(-.19,0,.213,.233,.266),(.045,.0,.316,.382,.368),
            (.272,.0,.479,.362,.394),(.429,.0,.624,.36,.356),(.653,0,.664,.296,.283),
            (.812,0,.606,.243,.209),(.936,.0,.551,.133,.104)],
           pearl,44,'和田玉鹰首',form=.856)
    for s in [-1,1]:
        curve([(.217,.337*s,.694),(.418,.349*s,.703),(.533,.36*s,.639),(.756,.274*s,.61),(.913,.139*s,.558)],
              [.006,.036,.108,.054,.003],dark,14,6,'目眶')
        gem((.571,.427*s,.65),(.067,.031,.063),bright,22,13,'瞳环')
        gem((.596,.455*s,.646),(.031,.019,.047),black,20,11,'目')
        curve([(.052,.219*s,.592),(.37,.337*s,.789),(.532,.391*s,.771),(.726,.337*s,.683),(.862,.213*s,.631)],
              [.018,.064,.078,.05,.007],pearl,14,7,'玉雕眉骨')
        for j in range(3):
            dx=.11*j
            curve([( .516+dx,.271*s,.612),(.446+dx,.362*s,.473),
                   (.182+dx,.367*s,.26),(-.212+dx,.239*s,.112-j*.11)],
                  [.019,.074,.101 if j<2 else .068,.003],pearl,13,6,'颈羽')
    fluted([(.694,0,.558,.147,.093),(.849,0,.549,.232,.164),(.968,0,.533,.203,.187),
            (1.139,0,.487,.147,.166),(1.203,.0,.418,.131,.111)],gold,34,'金喙')
    curve([(1.009,0,.547),(1.201,0,.478),(1.296,0,.293),(1.276,0,.102),(1.145,.0,-.011)],
          [.169,.132,.092,.057,.004],gold,19,7,'啄钩')
    gem((1.007,-.209,.565),(.064,.028,.024),dark)
    curve([(.704,-.18,.433),(.889,-.2,.414),(1.037,-.162,.375),(1.244,-.086,.292)],[.011,.037,.049,.001],black)
    curve([(.713,-.073,.321),(.92,-.087,.297),(1.164,-.016,.266)],[.116,.092,.014],bright)
    curve([(-.202,-.176,.012),(-.431,-.243,.194),(-.63,-.253,.379),
           (-.501,-.25,.452),(-.43,-.246,.343),(-.588,-.235,.219),(-.946,-.13,.508)],
          [.042,.041,.048,.041,.036,.025,.002],bright)
    spindle((-.133,-.337,.026),.204,crim)
    M.frame(45,(-3,6,0),(.151,-1.,.216))

def fluted(rows,col,n=36,name='卧兽',p=None,form=1.):
    # Each station is a cross section at x, with its centre, lateral and
    # dorsal radii. A slight superellipse gives carved metal a broad flank.
    def f(u):
        return math.copysign(abs(u)**form,u)
    rings=[[(x,y+d*f(cos(i*tau/n)),z+h*f(sin(i*tau/n))) for i in range(n)]
           for x,y,z,d,h in rows]
    return loft(rings,col,name,True,True,.0,p)

def tiger():
    M.start(46,'山君符')
    # A tiger tally. The two halves part at the spine. Folded haunches,
    # openwork tail and long guard paws make a crouch in solid bronze.
    body=[(-1.38,.0,.072,.031,.067),(-1.342,.0,.064,.213,.236),
          (-1.207,.0,.051,.331,.367),(-1.022,.0,.041,.402,.439),
          (-.832,.0,.053,.427,.462),(-.577,.0,.093,.403,.441),
          (-.318,.0,.117,.373,.387),(-.051,.0,.133,.364,.343),
          (.217,.0,.166,.371,.369),(.463,.0,.204,.436,.456),
          (.665,.0,.208,.454,.487),(.848,.0,.226,.431,.464),
          (.981,.0,.269,.372,.418),(1.078,.0,.324,.292,.294),(1.139,.0,.373,.067,.113)]
    fluted(body,jade,48,'合符脊',form=.83)
    curve([(x,0,z+h+.008) for x,y,z,d,h in body],.032,bright,10,4,'合缝')
    curve([(-1.204,.01,.191),(-1.497,.0,.296),(-1.67,.0,.597),(-1.608,.0,.867),
           (-1.36,.0,1.024),(-1.127,.0,.922),(-1.1,.0,.751),(-1.217,.0,.682),
           (-1.312,.0,.766),(-1.258,.0,.858)],[.151,.129,.104,.092,.084,.076,.065,.052,.035,.003],gold,16,7,'卷尾')
    for s in (-1,1):
        y=.335*s
        shift=.0 if s<0 else .256
        # Broad crouching haunches with a chased gold scroll turning into toes.
        thigh=part('抱膝',(-.887,y,.019),(0,-.574,0))
        gem((0,0,0),(.362,.182,.518),jade,36,21,'屈股',thigh)
        curve([(-1.179,y,-.086),(-1.21,y,-.328),(-1.312,y,-.465),(-1.237,y,-.547),(-.887,y,-.533),(-.601,y,-.493)],
              [.151,.14,.113,.124,.099,.084],gold,17,5,'曲踵')
        curve([(-1.16,y*1.305,-.286),(-1.196,y*1.431,-.058),(-1.076,y*1.527,.187),
               (-.823,y*1.536,.198),(-.633,y*1.476,-.051),(-.742,y*1.523,-.202),
               (-.947,y*1.548,-.14),(-.947,y*1.547,.018),(-.823,y*1.547,.026)],
              [.012,.043,.048,.051,.048,.045,.044,.032,.006],bright,11,5,'错金卷云')
        for j in range(3):
            x=-.54+.343*j
            curve([(x-.122,.083*s,.522+.031*j),(x-.063,.312*s,.398+.021*j),
                   (x+.017,(.397-.014*j)*s,.224+.03*j),(x-.047,.396*s,.009+.032*j)],
                  [.013,.062,.053,.004],bright,11,6,'肋纹')
        curve([(-.583,.304*s,-.247),(-.155,.348*s,-.143),(.193,.354*s,-.182),(.477,.384*s,-.191)],
              [.03,.041,.041,.016],gold,12,5,'错银腹线')
        gem((.544,y,.123),(.298,.204,.381),jade,32,20,'肩胛')
        curve([(.697,y,.292),(.54,y,.043),(.432+shift*.75,y,-.266),
               (.484+shift*.89,y,-.439),(.861+shift,y,-.529),(1.245+shift,y,-.541)],
              [.22,.219,.174,.157,.129,.089],jade,21,8,'伏爪')
        curve([(.589,y*1.606,.281),(.406,y*1.61,.241),(.368,y*1.539,.067),(.501,y*1.64,-.0),
               (.674,y*1.522,.034),(.649,y*1.524,-.121),(.53,y*1.44,-.232),
               (.582+shift*.3,y*1.374,-.36),(.942+shift,y*1.315,-.453)],
              [.004,.035,.049,.048,.042,.057,.036,.031,.009],bright,11,5,'错金云雷')
        for x,z in [(-.61,-.516),(1.244+shift,-.531)]:
            gem((x,y,z),(.221,.16,.127),gold,28,14,'掌')
            for j in [-1,0,1]:
                gem((x+.143-.033*abs(j),y+.107*j,z-.048),(.143,.067,.084),bright,20,10,'趾')
    # Neck and the tab that locks the two halves are seated inside the chest.
    neck=part('项',(.839,-.005,.425),(0,.531,0))
    turn([(-.29,.368),(-.023,.458),(.193,.457),(.373,.333)],jade,'虎颈',48,parent=neck)
    for z in (-.062,.037):M.ring(z,.456,gold,.044,neck)
    spindle((.0,-.442,-.013),.174,crim,neck)
    head=part('回首',(1.128,-.045,.671),(.042,.225,-.335))
    fluted([(-.473,0,.026,.093,.06),(-.314,0,.057,.368,.311),(-.146,0,.057,.458,.374),
            (.121,0,.057,.429,.363),(.283,.0,.028,.392,.322),(.398,.0,-.033,.3,.214),
            (.536,0,-.04,.233,.163),(.653,0,-.041,.183,.122),(.691,0,-.041,.023,.02)],jade,48,'额骨',head,.789)
    for s in [-1,1]:
        ear=part('虎耳',(-.213,s*.29,.324),(-s*.374,-.332,.06),1.,head)
        gem((0,0,0),(.137,.109,.208),gold,24,15,'耳轮',ear)
        gem((.083,.019*s,.019),(.07,.088,.142),dark,18,12,'听孔',ear)
        curve([(-.316,.264*s,.278),(-.042,.388*s,.263),(.181,.427*s,.176),(.346,.337*s,.083)],
              [.011,.056,.075,.022],bright,13,7,'蹙眉',head)
        curve([(.081,.428*s,.16),(.202,.419*s,.074),(.323,.36*s,.043)],[.009,.064,.01],black,12,5,'目',head)
        gem((.229,.456*s,.094),(.051,.04,.032),ember,18,10,'瞳',head)
        for j in range(2):
            curve([(-.34,.334*s,.161-j*.186),(-.174,.451*s,.091-j*.156),(.016,.457*s,-.111-j*.127)],
                  [.006,.059,.005],bright,11,6,'颊纹',head)
        curve([(.164,.371*s,-.144),(.31,.367*s,-.127),(.509,.251*s,-.097),(.617,.167*s,-.059)],
              [.007,.099,.128,.071],gold,19,7,'虎吻',head)
        curve([(.389,.257*s,-.132),(.488,.284*s,-.237),(.472,.279*s,-.4)],
              [.073,.052,.002],M.bone,14,6,'牙',head)
    for x,w,z in [(-.07,.291,.436),(.102,.236,.422),(.254,.147,.356)]:
        curve([(x-.073,-w,z-.052),(x,0,z),(x-.073,w,z-.052)],[.006,.041,.006],gold,10,7,'王纹',head)
    curve([(-.133,.0,.428),(.129,.0,.403),(.363,0,.259),(.601,.0,.082)],[.023,.049,.039,.003],bright,12,6,'鼻梁',head)
    gem((.626,.0,.027),(.086,.174,.083),dark,24,12,'虎鼻',head)
    gem((.394,0,-.221),(.255,.263,.077),black,22,12,'口',head)
    curve([(.122,0,-.149),(.245,0,-.312),(.452,0,-.346),(.59,.0,-.299)],[.197,.127,.097,.036],gold,18,5,'颔',head)
    # Thread through the lower bow, with a coral bead and free silk ends.
    loop((-.381,0,-.331),.117,.212,.044,gold)
    loop((-.381,0,-.593),.107,.148,.031,bright)
    gem((-.388,0,-.728),.13,crim,24,16,'玛瑙')
    M.ring(.0,.05,gold,.031,part('缨帽',(-.389,0,-.841)))
    M.tassel([(-.389,.0,-.852),(-.437,-.01,-.938),(-.554,.0,-1.116),
              (-.846,.031,-1.266),(-1.213,.011,-1.245),(-1.442,.054,-1.103)],crim,1.337,27)
    M.frame(46,(1,-10,-2),(.336,-1,.319))

def hive():
    M.start(47,'金蜂巢')
    # A pendant hive inside a gilt openwork frame. The central bee is a
    # cloisonné clasp, its wings and legs are anchored to the honey cells.
    pivot=part('巢扣',(.0,.0,.106))
    loop((0,.17,0),1.26,1.26,.132,jade,parent=pivot)
    loop((0,.048,0),1.3,1.3,.044,gold,n=84,parent=pivot)
    loop((0,.021,0),1.206,1.206,.038,bright,n=84,parent=pivot)
    for i in range(7):
        a=(i-1)*tau/6+pi*.5
        x=.697*cos(a) if i else 0.
        z=.697*sin(a) if i else 0.
        p=part('巢房',(x,.041 if i else -.058,z),(pi/2.,.0,.0),parent=pivot)
        turn([(-.339,.302),(-.271,.386),(.153,.416),(.197,.406),(.2,.337),(.1,.326),(-.04,.316)],
             bronze,'六棱蜜室',6,parent=p)
        turn([(.173,.398),(.218,.415),(.249,.388),(.249,.322),(.211,.318)],
             bright,'金沿',6,parent=p,cap=False)
        turn([(.026,.301),(.141,.334),(.168,.296),(.194,.214),(.206,.11),(.211,.015)],
             flame if i%3 else ember,'琥珀釉',6,parent=p)
        if i:
            pin=part('云托',rot=(0,pi/2.-a,0),parent=pivot)
            gem((0,.056,1.216),(.116,.143,.107),gold,24,14,'钉',pin)
            spindle((0,-.057,1.223),.089,cyan,pin)
        for s in [-1,1]:
            curve([(x+s*.228,-.023,z+.202),(x+s*.276,-.107,z+.083),
                   (x+s*.32,-.141,z+.023),(x+s*.257,-.112,z-.118)],
                  [.006,.017,.027,.006],lemon,9,4,'凝露',pivot)
    for j in range(6):
        pin=part('如意',rot=(0,j*tau/6.+pi/6,0),parent=pivot)
        for side in (-1,1):
            curve([(side*.333,.017,1.155),(side*.171,-.046,1.106),
                   (side*.0,-.094,.929),(side*.102,-.099,.835),(side*.114,-.105,.924)],
                  [.01,.049,.064,.036,.006],gold,10,5,'绞金丝',pin)
    # The leaf tips clasp the bail. The bottom beads are tears of amber.
    loop((0,.061,1.552),.205,.211,.053,bright)
    for j in [-1,1]:
        M.ribbon([(j*.081,.038,1.392),(j*.439,-.025,1.466),(j*.905,.023,1.328),(j*1.162,.098,1.206)],
                 [.014,.143,.097,.003],emerald,bright,'槐叶')
        curve([(j*.091,.0,1.399),(j*.427,-.064,1.459),(j*.929,-.032,1.313)],
              [.014,.024,.003],gold)
    spindle((0,-.063,1.414),.157,crim)
    for j in range(-1,2):
        pin=part('垂蜜',(j*.598,.054,-1.067+abs(j)*.137),sz=.68 if j else 1.)
        loop((.0,.0,-.203),.075,.137,.031,gold,parent=pin)
        turn([(-.847,.01),(-.809,.093),(-.729,.137),(-.627,.14),(-.469,.071),(-.329,.034)],
             flame,'琥珀滴',32,parent=pin)
        turn([(-.521,.101),(-.447,.091),(-.378,.084),(-.299,.054)],gold,'托',28,parent=pin)
        M.ring(-.467,.094,bright,.024,pin)
    insect=part('蜂王',(.007,-.362,.152),(.061,.0,.0),1.)
    turn([(-.894,.018),(-.652,.153),(-.514,.229),(-.322,.255),(-.181,.189),(-.071,.081)],
         dark,'玄针',32,parent=insect)
    for z,r,h in [(-.645,.148,.051),(-.453,.234,.078),(-.25,.229,.048)]:
        M.ring(z,r,bright,h,insect)
    gem((0,0,.037),(.243,.201,.257),gold,28,16,'翅座',insect)
    spindle((0,-.152,.026),.226,jade,insect)
    gem((0,.0,.357),(.166,.149,.143),dark,24,13,'首',insect)
    for side in (-1,1):
        for j in [0,1]:
            wing=part('翅脉',(side*.122,-.026,.119),(0.,side*(1.064+.779*j),.0),1. if j==0 else .72,insect)
            stack([(0,0,z,w,d) for z,w,d in [(0,.02,.016),(.139,.076,.063),(.464,.196,.094),
                   (.701,.198,.093),(.921,.12,.071),(1.011,.016,.008)]],pearl if not j else snow,24,'玉翅',wing)
            for s in [-1,1]:
                curve([(s*w,-.021,z) for z,w in [(.02,.0),(.139,.076),(.464,.196),(.701,.198),(.921,.12),(1.016,.0)]],
                      [.019,.031,.027,.024,.019,.008],gold,9,5,'金翅沿',wing)
            curve([(0,-.039,.041),(.053,-.103,.512),(.0,-.091,.775),(-.101,-.063,.907)],
                  [.019,.023,.013,.003],gold,parent=wing)
            curve([(.18,-.044,.753),(.048,-.112,.568),(-.119,-.074,.39)],
                  [.005,.016,.004],bright,parent=wing)
        gem((side*.123,-.063,.386),(.053,.084,.079),crim,parent=insect)
        curve([(side*.059,0,.439),(side*.115,-.007,.637),(side*.279,.018,.749),(side*.337,.0,.692)],
              [.027,.018,.019,.042],gold,10,5,'须',insect)
        for j in range(2):
            curve([(side*.101,.0,.081-j*.224),(side*.343,.0,-.204-j*.196),(side*(.621-j*.114),.163,-.281-j*.213)],
                  [.029,.042,.016],dark,9,5,'抱足',insect)
    M.frame(47,(4,17,0),(.277,-1.,.204))

def breaker(path,widths,thick=1.,body=blue,froth=pearl,parent=None):
    # Carve parallel fillets on a curling, tapering wave. The jade core is
    # considerably flatter than a cord. Inlaid lines follow the same bend.
    knots=list(map(Vec,path))
    n=8*(len(path)-1)
    pts=[M.sample(knots,i/n) for i in range(n+1)]
    rows=[]
    for j,p in enumerate(pts):
        d=pts[min(n,j+1)]-pts[max(0,j-1)]
        normal=Vec((-d.z,0,d.x)).normalized()
        front=Vec((0,-1,0))
        w=max(.001,M.sample(widths,j/n))
        rows.append([tuple(p+w*(normal*cos(i*tau/24)+front*sin(i*tau/24)*thick*.51)) for i in range(24)])
    loft(rows,body,'玉浪',True,True,.0,parent)
    for column,c,share,tail in [(2,froth,.137,1),(5,cyan,.072,.928),(8,sky,.089,.86),(11,gold,.056,.954)]:
        length=round(n*tail)
        curve([r[column] for r in rows[:length]],[max(.001,M.sample(widths,j/n)*share*min(1.,(length-j)*.16)) for j in range(length)],
              c,9,1,'浪纹',parent)

def gate():
    M.start(48,'玄潮闸')
    for s in (-1,1):
        p=part('螭口柱',(s*.91,0,0))
        for h,x,d,w,c in [(-.99,.58,.66,.221,slate),(-.817,.532,.514,.129,gold),
                           (-.011,.349,.391,1.587,blue),(.657,.512,.558,.144,bright),
                           (.901,.434,.468,.386,jade),(1.076,.491,.472,.112,gold)]:
            box((0,0,h),(x,d,w),c,.034,'青石立闸',p)
        for a in (-1,1):
            box((a*.129,-.19,-.049),(.035,.041,1.37),bright,.012,'金绳',p)
        turn([(1.126,.155),(1.33,.169),(1.617,.016)],bright,'穿云钉',6,parent=p)
        spindle((0,-.201,.274),.132,cyan,p)
        for h in (.067,-.211):
            spindle((0,-.21,h),.052,bright,p)
        for index in range(4):
            z=.418-index*.281
            for side in (-1,1):
                curve([(side*.112,-.21,z+.034),(side*.062,-.216,z+.085),(.0,-.214,z+.047),(.0,-.212,z-.018)],
                      [.004,.022,.023,.009],gold,9,4,'金钩',p)
    # Twin shutters are held by a transverse bolt, ring and chased plaque.
    for side in (-1,1):
        x=side*.389
        box((x,.012,.153),(.762,.319,1.204),jade,.035,'玄水门')
        box((x,.0,.146),(.614,.364,1.044),M.teal,.032,'水纹浮雕')
        for j in range(3):
            u=x+side*(j-1)*.211
            curve([(u,-.191,-.402),(u,-.198,.689)],.018,gold,9,1,'扉缝')
        for z in (-.15,.361):
            box((side*.591,-.213,z),(.476,.09,.081),bronze,.017,'门铰')
            for t in (.427,.619,.762):gem((side*t,-.266,z),.038,bright)
        for j in range(2):
            M.cloud(x,-.196,.051+.489*j,.327,None,bright)
    for z in (-.393,.65):
        box((0,-.043,z),(1.682,.388,.132),gold,.028,'闸牙')
        for j in (-.633,-.36,.36,.633):gem((j,-.246,z),.043,bright)
    box((0,.042,.887),(1.7,.364,.293),blue,.03,'枨')
    for i in range(4):
        w=1.246-i*.038
        curve([(-w,-.076,1.09),(-.721,-.118,.981),(0,-.128,.927),(.727,-.118,.981),(w,-.076,1.09)],
              .057,[dark,jade,bronze,bright][i],name='燕尾檐').location.z=i*.071
    for s in (-1,1):
        curve([(s*.243,-.102,.945),(s*.507,-.103,1.208),(s*.748,-.116,1.24),
               (s*.711,-.109,1.411),(s*.532,-.133,1.357),(s*.597,-.129,1.273)],
              [.041,.069,.038,.043,.036,.002],gold,9,6,'鸱吻')
    disc((0,-.227,.663),.394,.21,gold)
    disc((0,-.316,.663),.342,.163,blue)
    loop((0,-.37,.663),.37,.37,.025,bright,n=72)
    curve([(-.259,-.428,.581),(-.156,-.449,.632),(.011,-.447,.835),(.189,-.447,.762),
           (.183,-.446,.662),(.086,-.457,.685)],[.009,.059,.068,.056,.051,.012],sky,13,6,'海纹')
    curve([(-.232,-.447,.496),(-.081,-.46,.531),(.112,-.445,.584),(.246,-.446,.538)],
          [.002,.041,.046,.008],cyan,12)
    gem((.077,-.459,.695),.035,lemon)
    loop((0,-.484,.224),.217,.249,.039,gold,n=72)
    spindle((0,-.446,.404),.108,crim)
    # Three asymmetrical jets. Tips break into filaments and separate spray.
    for j,(scale,parity,offset) in enumerate([(1.,1.,.0),(.762,-1.,.277),(.563,1.,-.377)]):
        crest=part('浪头',(.023,.09-j*.114,offset-.417),(.03,.052*j,0.),scale)
        path=[(-.467,.082,.043),(-.329,-.348,-.226),(-.136,-.694,-.511),
              (.217,-.74,-.588),(.643,-.731,-.485),(.982,-.746,-.166),
              (1.14,-.713,.221),(1.003,-.732,.398),(.793,-.783,.39),(.763,-.768,.292)]
        breaker([(x*parity,y,z) for x,y,z in path],[.139,.251,.307,.369,.353,.262,.137,.086,.033,.003],
                1.04,jade if j==1 else blue,pearl,crest)
        for k in range(3):
            px=(1.065+.107*k)*parity
            curve([(.913*parity,-.693,-.124),(px,-.722,.101+.049*k),
                   (px-.03*parity,-.719,.366+.12*k),((.907+.076*k)*parity,-.744,.412+.073*k)],
                  [.11-.018*k,.092-.021*k,.048-.011*k,.004],cyan if k<2 else pearl,10,5,'潮尖',crest)
            gem(((1.294+.081*k)*parity,-.701,.255-.233*k),.043+.017*(k%2),sky,parent=crest)
    M.frame(48,(-3.,-9.,0.),(.277,-1.,.248))

def rock(at,r,h,k,p=None):
    # A scholar's jade mountain. Veins follow the flutes of the same
    # section, including the recessed parts that hold the water.
    rows=[]
    for u,w in [(0.,.71),(.052,.912),(.213,1.),(.493,.867),(.619,.895),
                (.719,.714),(.864,.598),(.941,.379),(.982,.214),(1.,.012)]:
        ring=[]
        for i in range(32):
            a=tau*i/32+.193*u
            t=w*r*(1.+.128*sin(5*a+k+u*4.03)+.047*cos(9*a-k+u*5.33))
            ring.append((at[0]+t*cos(a)+.29*r*u+.079*r*sin(u*7.31+k),
                         at[1]+t*sin(a),at[2]+h*u+.119*sin(a*4.+k+2.91*u)*r*w))
        rows.append(ring)
    loft(rows,[jade,M.teal,emerald,blue][k%4],'玉峰',True,True,.0,p)
    for col in [19,23,27]:
        line=[row[col] for row in rows]
        curve(line,[.002,.011,.017,.022,.013,.024,.022,.017,.01,.001],
              bright if col==23 and k!=4 else M.leaf,8,4,'石脉',p)
    return rows

def water_lily(pt,sz):
    node=part('莲',pt,(-.18,.094,.0),sz)
    for j in range(9):
        M.lotus_petal(tau*j/9,(.0,.0,.0),1.,M.rose if j%3 else crim,node)
    for j in range(6):
        M.lotus_petal(tau*j/6,(.0,.0,.284),.571,pearl,node)
    gem((.0,.0,.565),.162,lemon,parent=node)
    for side in (-1,1):
        leaf=part('莲叶',(.394*side,.0,-.01),(.143,-side*.242,.0),1.,node)
        gem((.0,.0,.0),(.538,.358,.094),emerald,parent=leaf)

def spring():
    M.start(49,'涌泉石')
    # The spring and waterfall are a single piece sitting in a reed basin.
    basin=part('浅池',(.0,.0,-1.07))
    basin.scale=(1.,.843,1.)
    turn([(-.233,.782),(-.189,.896),(-.145,.886),(-.132,1.084),(.012,1.289),
          (.127,1.321),(.201,1.273),(.163,1.122),(.039,1.03)],jade,'洗',64,parent=basin)
    for z,w,d in [(-.19,.867,.052),(-.107,1.099,.024),(.118,1.303,.049),(.194,1.257,.024)]:
        M.ring(z,w,gold,d,basin)
    for i in range(24):
        a=i*tau/24.
        gem((1.224*cos(a),1.224*sin(a),.016),.048,bright,parent=basin)
    gem((.0,.0,.142),(1.219,1.216,.067),ice,56,12,'水面',basin)
    for j in range(3):
        M.ring(.179,.793+.098*j,sky,.017,basin)
    for i,(x,y,z,r,h) in enumerate([(.26,.103,-.971,.618,2.146),(-.487,.053,-.947,.512,1.688),
                  (-.875,-.035,-.919,.307,.854),(.823,.083,-.998,.347,1.067),
                  (-.314,-.276,-.944,.399,.617),(.351,-.276,-.951,.479,.436)]):
        rock((x,y,z),r,h,i)
    # Pierced hole below the top crag. Curl the headwater over it, then
    # over the ledges. The white lip touches the shallow pool.
    well=(.393,-.217,.847)
    disc(well,.237,.166,bronze)
    loop((.394,-.302,.847),.211,.196,.027,bright)
    disc((.397,-.306,.847),.161,.063,blue)
    breaker([(.39,-.329,.874),(.403,-.536,.871),(.339,-.601,.624),(.234,-.643,.177),
             (.132,-.747,-.122),(-.132,-.771,-.247),(-.253,-.797,-.564),(-.29,-.798,-.838)],
            [.128,.118,.146,.152,.148,.129,.166,.257],1.41,sky,pearl)
    for q in range(3):
        y=-.597-q*.061
        curve([(.391-.038*q,-.309,.866),(.292-.051*q,-.536,.983),
               (.113-.07*q,y,.894),(.061-.092*q,y,.682)],
              [.066,.044,.033,.002],snow if q==0 else cyan,11,5,'飞珠')
    for j in [0,1]:
        s=1 if j==0 else -1.
        pin=part('涌出',(-.247,-.698,-.837),(0,-.38*s,0),.691 if j==0 else .416)
        breaker([(.0,.0,.0),(.451*s,.023,-.038),(.799*s,.121,.137),(.831*s,.161,.381),
                 (.639*s,.138,.5),(.502*s,.087,.391),(.626*s,.0,.26)],
                [.109,.204,.196,.131,.077,.051,.004],.77,cyan,pearl,pin)
        for k in range(3):
            gem(((.096+.25*k)*s,-.122,.313+.184*k),.041+.019*(k==1),snow,parent=pin)
    for (x,y,z,r) in [(.063,-.769,.558,.059),(-.149,-.644,.477,.079),(.51,-.787,.287,.041),
                      (-.404,-.885,-.1,.065),(.439,-.641,-.403,.047)]:
        gem((x,y,z),(r,r,r*1.37),ice)
    water_lily((-.706,-.487,-.661),.571)
    water_lily((.731,-.398,-.706),.43)
    # A single gnarled bough on the far rim.
    curve([(-.364,-.184,.162),(-.576,-.138,.466),(-.657,-.134,.816),
           (-.869,-.16,.982),(-1.107,-.277,1.03)],[.064,.069,.037,.026,.001],wood,11,5,'梅枝')
    for i,(x,z) in enumerate([(-.643,.864),(-.863,1.01),(-.992,.937)]):
        for j in range(5):
            a=tau*j/5
            gem((x+.071*cos(a),-.201-.019*i,z+.074*sin(a)),(.062,.043,.068),M.rose)
        gem((x,-.251-.017*i,z),.039,bright)
    M.ribbon([(-.701,-.15,.746),(-.847,-.164,.819),(-1.152,-.134,.819),(-1.267,-.172,.753)],
             [.023,.072,.059,.002],emerald,gold,'新芽')
    M.ribbon([(-.901,-.152,1.017),(-.941,-.14,1.139),(-1.061,-.099,1.196),(-1.091,-.041,1.236)],
             [.013,.061,.041,.002],emerald,gold,'梅叶')
    M.frame(49,(-1.,-6.,0.),(.222,-1.,.369))

def shell():
    M.start(50,'镇海螺')
    # Whorls grow along a conical helicoid. Each ridge follows one seam
    # of the same shell instead of a stack of unrelated hoops.
    def point(a,u,lift=0):
        v=a+u*tau*3.186
        r=.104+.727*u+.177*u*cos(v)+.077*u*cos(v*2.12+.37)+lift
        return (r*cos(a),r*sin(a),-1.53+2.25*u)
    rows=[[point(tau*i/80,j/97) for i in range(80)] for j in range(98)]
    loft(rows,lambda i,j:snow if i%6 else silk,'云螺',True,True)
    for k in (.0,1.117,4.431):
        path=[point(-u*tau*3.186+k,u,.009) for u in [j/100 for j in range(101)]]
        curve(path,[.018+.037*i/100 for i in range(101)],bright if k==0 else silk,9,2,'金筋')
    for j in range(7):
        u=.15+j*.128
        x,y,z=point(-u*tau*3.186,u,.0)
        a=-u*tau*3.186
        stack([(x,y,z,.094*u,.094*u),
               (x+.204*cos(a)*u,y+.204*sin(a)*u,z+.113*u,.062*u,.062*u),
               (x+.39*u*cos(a),y+.39*u*sin(a),z+.227*u,.003,.003)],gold,9,'金棘')
    turn([(-1.816,.181),(-1.767,.197),(-1.66,.106),(-1.451,.136),(-1.403,.188)],gold)
    M.ring(-1.49,.163,jade,.057)
    # Trumpet lips widening into an asymmetric, clearly hollow aperture.
    lip=[]
    for z,w in [(.511,.727),(.762,.871),(.931,1.057),(1.076,1.078),(1.152,1.012),(1.126,.956),
                (1.038,.901),(.866,.743),(.717,.487),(.682,.003)]:
        lip.append([(.159*w+w*cos(a),w*sin(a)*.86,z+w*(.122*cos(a)+.039*sin(7*a))) for a in (tau*i/72 for i in range(72))])
    loft(lip,lambda i,j:(pearl,snow,silk,bright,gold,silk,M.rose,red,bronze)[j],'螺唇',False,True)
    spiral=[]
    for j in range(97):
        u=j/96.
        a=2.483+u*tau*1.092
        r=.073+u*.75
        spiral.append((.074+r*cos(a),.831*r*sin(a),.757+.198*u**2+.079*u*cos(a)))
    curve(spiral,[.006+.024*j/96. for j in range(97)],silk,10,2,'列珠螺纹')
    for j in range(16):
        a=tau*j/16
        pts=[]
        for ring in range(8):
            u=.212+.646*ring/7.
            pts.append(point(a-.54*u,u,.009))
        curve(pts,[.002,.006,.009,.012,.016,.019,.012,.001],silk,8,3,'贝纹')
    for i in range(2):
        p=part('宝环',(.0,.0,.376+i*.071),(.0,.118,.0))
        M.ring(.0,.724,bright if i else jade,.069,p)
    spindle((.0,-.783,.391),.216,cyan)
    M.ribbon([(-.438,-.643,.328),(-.78,-.831,.112),(-1.073,-.82,-.458),
              (-1.037,-.42,-1.119),(-1.336,.103,-1.523)],[.097,.169,.128,.094,.043],jade)
    for i in range(13):
        a=tau*i/13.
        gem((.762*cos(a),.762*sin(a),.399-.064*cos(a)),.059,bright)
    knot_pendant((.529,-.564,.372),.888,crim,.56)
    M.ribbon([(-.29,-.687,.353),(-.613,-.819,.064),(-.85,-.831,-.384),(-.789,-.709,-.868),
              (-1.047,-.494,-1.146)],[.022,.096,.079,.041,.003],cyan,bright,'副绦')
    loop((.0,.0,-1.726),.151,.151,.021,dark,flat=True)
    M.frame(50,(6.,41.,-4.),(.139,-1.,.218))

def cleaver():
    M.start(51,'断岳铡')
    # A pivot at the left of a slotted ironwood bed, broad curved blade,
    # hooked spine and a separate handgrip. Keep the open jaws empty.
    for y in (-.162,.162):
        box((-.042,y,-.768),(3.19,.25,.328),ebony,.047,'乌木座')
        box((-.042,y,-.607),(3.24,.275,.079),slate,.024,'刃槽')
        for x in (-1.288,.0,1.21):
            box((x,y,-.755),(.168,.298,.386),gold,.02,'铜箍')
            spindle((x,y-.157,-.761),.064,bright)
    for x in (-1.183,1.201):
        box((x,0,-1.046),(.537,.724,.208),dark,.028,'足')
        box((x,0,-1.138),(.589,.791,.105),bronze,.032,'足金')
    p=part('合页',(-1.264,0,-.329),(0,-.649,0))
    def face(section,mat,offset,depth=.057,bevel=.014):
        M.angular([(x,offset,z) for x,z in section],mat,depth,'斫面',p,bevel)
    outline=[(-.203,.123),(.012,-.317),(.711,-.376),(1.398,-.391),(2.133,-.345),
             (2.604,-.217),(2.912,.117),(2.782,.147),(2.446,.079),
             (2.307,.533),(2.165,.695),(1.957,.431),(1.229,.356),(.402,.422),(.268,.535)]
    face(outline,slate,.078,.136,.024)
    face(outline[:7]+[(2.64,.077),(2.234,-.146),(1.354,-.167),(.254,-.14)],snow,-.055)
    face(outline[8:]+[(.071,.173),(.508,.211),(1.644,.152),(2.128,.168)],blue,-.058)
    curve([(x,-.128,z) for x,z in outline[9:]],.037,gold,name='背金',parent=p)
    for x in (.471,.729,1.004):
        disc((x,-.122,.127),.082,.065,bronze,p)
        gem((x,-.166,.129),.051,bright,parent=p)
    for s in (-1,1):
        curve([(1.65+s*x,-.149,z) for x,z in [(.517,.114),(.342,.016),(.195,.031),(.067,.143),(.119,.277),(.237,.239),(.199,.154)]],
              [.003,.032,.029,.043,.047,.036,.007],gold,9,4,'断山纹',p)
    spindle((1.621,-.156,.162),.144,red,p)
    h=part('柄芯',(2.22,.014,.347),(.0,pi*.53,.0),parent=p)
    turn([(.0,.167),(.243,.139),(.313,.081),(.972,.087),(1.112,.184),(1.153,.089)],ebony,parent=h)
    M.knot(.268,.993,.102,crim,h,9)
    for t in (.157,.263,1.06):
        M.ring(t,.133,gold,.033,h)
    for k in (-1,1):
        box((-1.273,k*.226,-.523),(.524,.18,.6),bronze,.077,'铰柱')
    disc((-1.268,-.21,-.331),.274,.324,gold)
    spindle((-1.268,-.392,-.331),.188,red)
    # The edge has a continuous grind and a dark fuller. The cutting bed
    # has a split mortise and a gold-backed scale, visible between feet.
    curve([(.117,-.137,-.267),(.757,-.137,-.314),(1.473,-.137,-.331),
           (2.163,-.137,-.282),(2.595,-.137,-.171),(2.859,-.137,.078)],
          [.001,.016,.021,.018,.013,.001],pearl,9,8,'淬口',p)
    curve([(.187,-.118,-.109),(.889,-.132,-.137),(1.472,-.134,-.114),
           (2.014,-.123,-.131),(2.492,-.117,.008)],
          [.006,.02,.018,.014,.002],dark,9,6,'血槽',p)
    for x in [-.632,.607]:
        for s in [-1,1]:
            curve([(x+s*.487,-.31,-.722),(x+s*.319,-.319,-.749),
                   (x+s*.201,-.322,-.816),(x+s*.129,-.329,-.76),
                   (x+s*.172,-.328,-.701),(x+s*.244,-.311,-.723)],
                  [.004,.024,.022,.02,.018,.003],gold,9,6,'床云')
        spindle((x,-.309,-.753),.076,cyan)
    for i in range(12):
        a=tau*i/12.
        gem((-1.264+.219*cos(a),-.39,-.329+.219*sin(a)),.021,bright)
    # Silk loop turned back off the grip.
    curve([(2.753,-.048,.284),(2.661,-.047,.514),(2.579,-.028,.654)],
          [.024,.031,.011],gold,parent=p)
    M.ribbon([(2.692,-.011,.344),(2.519,.099,.791),(2.194,.068,.948),
              (1.937,.085,.818),(1.565,.241,.949)],[.013,.061,.092,.118,.002],crim,bright,'护手红绸',p)
    M.frame(51,(-2.,-9.,0.),(.353,-1.,.272))

def cannon():
    M.start(52,'霹雳筒')
    # Flared barrel, bands and a hollow bore turned together. A curling
    # fuse separates this from an incense burner even at inventory size.
    turn([(-1.478,.406),(-1.407,.533),(-1.216,.526),(-1.062,.482),(-.47,.504),
          (.496,.528),(.724,.589),(.987,.682),(1.108,.678),(1.126,.468),(.979,.447),(.125,.362),(.12,.004)],
          lambda i,j:(black,bronze,wood,red,dark,red,bronze,gold,bright,bronze,ebony,black)[j],'药膛')
    for z,w,r,c in [(-1.347,.535,.052,gold),(-1.101,.486,.043,bright),(-.589,.503,.076,gold),
                    (-.411,.5,.044,bright),(.473,.519,.049,bright),(.606,.572,.074,gold),(.912,.654,.032,bright)]:
        M.ring(z,w,c,r)
    for k in range(7):
        a=k*tau/7
        p=part('花瓣筒',(.0,.0,.0),(.0,.0,a))
        x,y,z=(.0,-.507,-.883)
        curve([(x,y,z-.195),(x-.102,y,z),(x,y,z+.173),(x+.102,y,z),(x,y,z-.195)],.018,bright,parent=p)
        gem((0,-.564,.625),.056,bright,parent=p)
        gem((0,-.657,.956),(.069,.059,.107),red if k%2 else flame,parent=p)
    # Embossed thunder clouds wrap the barrel. A garnet striker seats
    # between a pair of receding bronze curls.
    for j in range(5):
        pin=part('雷云',rot=(0,0,.031+tau*j/5))
        for sign in [-1,1]:
            curve([(-.312,-.423,.341*sign),(-.092,-.509,.31*sign),(.093,-.522,.354*sign),
                   (.198,-.497,.214*sign),(.124,-.54,.139*sign),(.015,-.541,.205*sign),(.082,-.536,.264*sign)],
                  [.003,.034,.051,.047,.041,.027,.007],bronze if sign<0 else gold,12,6,'雷纹',pin)
        curve([(-.34,-.409,.049),(-.119,-.495,.055),(.079,-.54,-.037),(.294,-.423,-.004)],
              [.006,.028,.038,.006],bright,parent=pin)
    # Flutings carry from breech to crown. The interior is a series of
    # receding metal sleeves instead of a black end cap.
    for j in range(12):
        p=part('膛线',rot=(.0,.0,j*tau/12.))
        curve([(0.,-.551,.61),(0.,-.61,.77),(0.,-.675,.965)],
              [.041,.049,.026],bronze,9,5,'訇纹',p)
        gem((.0,-.603,1.101),(.051,.043,.037),bright,parent=p)
    for z,r in [(.92,.446),(.838,.439),(.567,.41)]:M.ring(z,r,bronze,.023)
    M.ring(1.091,.459,bronze,.038)
    M.ring(1.096,.678,bright,.027)
    disc((.0,-.586,.012),.316,.139,gold)
    disc((.0,-.654,.012),.274,.082,jade)
    for i in range(4):
        p=part('勾雷',(0,-.711,.012),(.0,i*pi/2.,.0))
        curve([(-.038,0,.216),(.178,.0,.14),(.136,-.007,.048),(.076,.0,.148)],
              [.013,.037,.027,.002],bright,10,5,'云雷',p)
    spindle((.0,-.718,.017),.126,crim)
    M.ring(-1.497,.298,bright,.048)
    turn([(-1.659,.125),(-1.55,.159),(-1.38,.164)],gold)
    path=[(.0,.0,-1.639),(-.438,-.122,-1.818),(-.943,-.097,-1.446),(-.863,.048,-.847),(-1.007,.031,-.449)]
    curve(path,.058,wood,name='药捻')
    spiral=[]
    for i in range(97):
        point=M.sample(list(map(Vec,path)),i/96.)
        axis=(M.sample(list(map(Vec,path)),min(1.,(i+1)/96.))-M.sample(list(map(Vec,path)),max(0.,(i-1)/96.))).normalized()
        perp=axis.cross(Vec((.0,-1.,.0))).normalized()
        spiral.append(tuple(point+.053*(perp*sin(.866*i)+Vec((0,1.,0))*cos(.866*i))))
    curve(spiral,.021,silk,7,2,'捻金')
    fuse=part('燃捻',path[-1],(.0,-.581,.0))
    M.flamelet(fuse,w=.92)
    for j,(x,y,z) in enumerate([(-.172,-.018,.194),(.013,-.087,.132),(.154,.038,.376)]):
        a=(x,y,z)
        curve([a,(x-.078,y-.07,z+.164),(x-.011,y-.066,z+.347),(x+.107,y-.101,z+.564)],
              [.056,.122,.067,.002],ember if not j else flame,10,6,'火舌',fuse)
        gem((x+.063,y,z+.657),(.021,.024,.049),lemon,parent=fuse)
    for k in range(4):
        path=[(.713-.072*k,.133,-1.223),(.633-.076*k,.083,-1.034),(.526-.009*k,-.097,-.623)]
        curve(path,[.101,.087,.023],gold,9,4,'药托')
    knot_pendant((.671,.086,-1.217),.864,crim,.861)
    M.frame(52,(16.,37.,-6.),(.261,-1.,.264))

def anvil():
    M.start(53,'锻剑砧')
    rows=[]
    for z,cx,w,d,bev in [(-1.082,-.103,.99,.586,.133),(-.904,-.109,.938,.575,.15),
                         (-.729,-.101,.623,.403,.093),(-.541,-.144,.591,.382,.083),
                         (-.238,-.128,.951,.529,.137),(-.082,-.105,1.013,.547,.089),
                         (.0,-.105,1.033,.564,.078)]:
        rows.append([(cx+x,y,z) for x,y in [(-w+bev,-d),(w-bev,-d),(w,-d+bev),(w,d-bev),
            (w-bev,d),(-w+bev,d),(-w,d-bev),(-w,-d+bev)]])
    loft(rows,lambda i,j:(blue,slate,dark,blue,slate,silver)[j],'砧腰',True,False,.018)
    box((-.158,.0,-1.109),(2.226,1.247,.136),gold,.043,'镇足')
    p=part('砧角',(.756,.0,-.06),(.0,pi*.5,.0))
    stack([(.305,.0,.0,.344,.463),(.212,.0,.239,.247,.362),(.094,.0,.632,.147,.237),
           (-.077,.0,1.142,.014,.014)],slate,parent=p,name='锻角')
    spindle((-.138,-.428,-.512),.194,ember)
    for s in (-1,1):
        M.cloud(-.145+s*.412,-.47,-.492,s*.396,c=bright)
    # Tempered sword blank turning from cherry red to straw gold.
    p=part('剑坯',(-.175,-.147,.065),(-.075,pi*.5,.344))
    M.edge([(-1.679,.0,.04,.021),(-1.626,.0,.067,.047),(-.823,.0,.095,.044),
            (-.651,.0,.206,.083),(.926,.0,.134,.046),(1.337,.0,.003,.002)],(flame,ember,ember,red),'热锋',p)
    M.knot(-1.651,-.883,.067,ebony,p,9)
    M.ring(-.864,.13,gold,.041,p)
    # A cocked sledge hangs just before contact. Handle offset in depth
    # keeps the orange blade and both side plates visible.
    h=part('锤柄',(.211,-.132,1.048),(.0,.392,.0))
    handle=part('柄心',(.0,.0,.024),(.0,-pi*.5,.0),parent=h)
    turn([(-.51,.117),(-.253,.154),(.357,.119),(1.925,.076),(2.011,.186),(2.103,.133)],wood,parent=handle)
    M.knot(.986,1.95,.094,crim,handle,10)
    for z,r,w in [(-.436,.147,.043),(.412,.135,.043),(.555,.121,.037),(1.978,.164,.047)]:
        M.ring(z,r,bright,w,handle)
    faces=[]
    for z,width,cut in [(-.416,.416,.062),(-.326,.403,.07),(-.117,.367,.093),(.112,.369,.094),(.33,.408,.064),(.412,.424,.067)]:
        faces.append([(x,y,z) for x,y in [(-width+cut,-width),(width-cut,-width),(width,-width+cut),
                      (width,width-cut),(width-cut,width),(-width+cut,width),(-width,width-cut),(-width,-width+cut)]])
    loft(faces,lambda i,j:blue if i%2==0 else bronze,'锤腹',True,False,.022,h)
    for s in (-1,1):
        for z,r,w,col in [(.36,.826,.087,gold),(.511,.797,.153,slate),(.611,.841,.094,silver)]:
            box((.0,.0,z*s),(r,r,w),col,.027,'包铁',h)
    spindle((0,-.391,.0),.216,flame,h)
    # Strap work on both cheeks of the sledge. Heavier copper faces
    # and a dark tang make it read as a smith's tool even at badge size.
    for s in (-1,1):
        curve([(s*.276,-.39,.318),(s*.307,-.397,.221),(s*.238,-.406,.106),
               (s*.233,-.403,-.032),(s*.311,-.401,-.247),(s*.26,-.393,-.323)],
              [.014,.029,.041,.033,.047,.006],bright,10,6,'山火',h)
        for j in [-1,1]:
            gem((s*.211,-.39,j*.241),.037,gold,parent=h)
            gem((.398,j*.221,s*.237),.036,gold,parent=h)
        curve([(.407,s*.211,.341),(.41,s*.209,.071),(.419,s*.063,-.07),(.411,s*.14,-.196)],
              [.012,.026,.029,.004],bright,10,5,'山火',h)
    for a in [.461,.494,.967,1.882]:
        M.ring(a,.136,bronze,.021,handle)
    curve([(-1.103,-.528,-.875),(-.656,-.539,-.883),(-.278,-.575,-.893),
           (.24,-.568,-.893),(.768,-.524,-.877)],[.006,.029,.027,.028,.004],bright)
    for j in range(12):
        x=-.891+j*.142
        curve([(x,-.575,-.136),(x+.031,-.574,-.164),(x+.079,-.538,-.223)],
              [.002,.016,.004],bronze)
    # Fragments are tapered hot metal, aligned away from the strike.
    for x,y,z,s in [(.899,-.204,.406,.292),(1.174,-.061,.516,.209),(-.231,-.417,.421,.192),
                    (-.422,-.384,.258,.162),(1.317,-.172,.303,.108),(.941,-.383,.626,.091)]:
        direction=Vec((x-.311,-.014,z-.05)).normalized()
        curve([(x,y,z),tuple(Vec((x,y,z))+direction*s*.37),tuple(Vec((x,y,z))+direction*s)],
              [.022,.047,.002],flame,11,5,'铁花')
    M.frame(53,(0.,-4.,0.),(.368,-1.,.404))

def render():
    built={i:globals()[n] for i,n in enumerate(['lamp','needle','sphere','hawk','tiger','hive','gate','spring','shell','cleaver','cannon','anvil'],42) if n in globals()}
    ids=args.only if args.only else list(built)
    startup=bpy.context.scene
    for index in ids:
        built[index]()
        scene=M.SC[-1]
        assert scene['relic_index']==index
        scene.render.filepath='//../../kunlun/assets/gear/'+str(index)+'.png'
        scene.render.resolution_x=scene.render.resolution_y=args.resolution
        scene.render.threads_mode='FIXED'
        scene.render.threads=2
        scene.cycles.samples=args.samples
        scene.cycles.device='CPU'
        scene.cycles.denoiser='OPENIMAGEDENOISE'
        if hasattr(scene.cycles,'denoising_use_gpu'):scene.cycles.denoising_use_gpu=False
        scene.cycles.seed=2358+index
        scene.render.use_persistent_data=False
        scene.cycles.max_bounces=4
        print('NEW RELIC',index,scene.name,len(scene.objects),scene.cycles.device,flush=True)
    bpy.context.window.scene=M.SC[0]
    if startup not in M.SC:bpy.data.scenes.remove(startup)
    if args.blend:
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'constellation.blend'),compress=True,relative_remap=False)
    for scene in M.SC:
        bpy.context.window.scene=scene
        scene.render.filepath=str(OUT/(str(scene['relic_index'])+'.png'))
        bpy.ops.render.render(write_still=True,scene=scene.name)

if __name__=='__main__':render()
