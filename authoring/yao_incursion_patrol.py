"""55–60 巡山妖王，入口见 yao_build.py。用 patrol 生成 art/patrol.blend。
发力点见 yao_sockets.json，三招的起手、出招和转段动作见 kunlun/tests/incursion_rig.gd。
"""

def snow_horn(s):
    # Low locking tine projects forward. The other tines fork from the
    # root section and from the same raised outer branch.
    trunk=[(1.166,.373*s,2.397,.189),(1.034,.527*s,2.668,.174),
           (.786,.794*s,2.994,.131),(.471,1.169*s,3.129,.106),
           (.204,1.421*s,3.314,.066),(.009,1.481*s,3.653,.005)]
    stroke(trunk,lambda i,j:gold if i<=2 else bronze if i<7 else sun,n=10,res=3)
    for limb_path in [
        [(1.098,.495*s,2.602,.137),(1.353,.623*s,2.819,.105),(1.616,.707*s,2.871,.071),(1.928,.659*s,3.062,.004)],
        [(.799,.768*s,2.966,.133),(.824,.867*s,3.295,.093),(.679,1.02*s,3.609,.061),(.731,1.036*s,3.867,.004)],
        [(.543,1.094*s,3.109,.098),(.701,1.37*s,3.139,.069),(.826,1.558*s,3.441,.006)],
        [(.382,1.237*s,3.194,.09),(.253,1.651*s,3.113,.061),(.096,1.848*s,3.263,.006)]]:
        stroke(limb_path,lambda i,j:pearl if j>=5 else gold if i<4 else bronze,n=8,res=3)
    oval((1.115,.451*s,2.541),(.204,.188,.152),brass)
    fillet((1.133,.436*s,2.519),.213,.207,.041,sun)
    oval((.467,1.179*s,3.111),.137,deep_glaze,10,6)
    oval((.522,1.249*s,3.188),.082,glaze,10,5)
    # Hanging blue crystal on the low outer tine.
    stroke([(.247,1.655*s,3.136),(.263,1.669*s,2.892)],ochre,.026)
    facet([(.266,1.67*s,2.914,.043),(.271,1.682*s,2.812,.108),(.264,1.691*s,2.517,.003)],
          (1,.5*s,0),[glaze,deep_glaze,slate,moon],.731)

def model_55():
    # White lion-deer. The weight sits forward over the twin forehooves.
    body([(-1.516,1.268,.283,.288),(-1.231,1.288,.646,.61),(-.714,1.327,.711,.586),
          (-.183,1.446,.696,.629),(.227,1.481,.793,.783),(.621,1.539,.879,.841),
          (.998,1.602,.666,.688),(1.158,1.76,.502,.545)],
         lambda i,j:frost if i<7 else ice if i<10 else ivory if i<15 else mist,18)
    for s in sides:
        # Undercoat falls in short, overlapping blades behind the girdle.
        for j in range(5):
            x=.308-.357*j
            r=.686+.074*cos(j*.796)
            z=1.783-.098*j
            pennon([(x+.085,r*s*.77,z+.155,.147),(x-.261,r*s,z,.263),
                    (x-.488,(r+.044)*s,z-.231,.211),(x-.671,(r+.146)*s,z-.521,.013)],
                   ivory if j%2==0 else ice,pearl,(.233,s,.212))
        for j in range(3):
            x=-.331-.241*j
            stroke([(x,.688*s,1.593,.085),(x-.139,.735*s,1.324,.066),
                    (x-.293,.75*s,1.268,.037),(x-.463,.694*s,1.144,.008)],pine,n=7)
            fillet((x-.159,.771*s,1.357),.076,.078,.025,gold,'xz',10)
        for j in range(6):
            x=.713-.316*j
            z=2.102-.059*j
            facet([(x,.193*s,z-.168,.18),(x-.372,.208*s,z+.178,.22),
                   (x-.634,.271*s,z+.317,.081),(x-.852,.367*s,z+.344,.006)],
                  (.172,s,.637),[mist,ice,pearl,moon])
    fillet((.616,0,1.467),.913,.844,.128,pine,'yz',n=26)
    fillet((.69,0,1.462),.928,.856,.041,gold,'yz',n=26)
    fillet((.529,0,1.462),.936,.848,.042,brass,'yz',n=26)
    oval((.673,.0,2.316),(.214,.246,.114),bronze,12,7)
    oval((.718,.0,2.39),(.132,.143,.084),verm)
    piece('core',(.111,0,1.414))
    for s in sides:
        for f in sides:
            x=.694 if f==1 else -1.096
            y=(.561 if f==1 else .488)*s
            k=.526 if f==1 else -1.306
            a=.697 if f==1 else -1.026
            for level in [.316,.435]:
                fillet((a,y,level),.218,.196,.052,gold if level<.392 else pine,n=14)
            for j in range(3):
                v=.714+.187*j
                pennon([(k,y,v,.111),(k-.211,y+.128*s,v-.036,.177),
                        (k-.482,y+.207*s,v+.126,.077),(k-.684,y+.269*s,v+.227,.005)],
                       ivory if j%2 else ice,pearl,(.0,s,.327))
            animal_leg(f,s,(x,y,1.537 if f==1 else 1.394),(k,y,.843),(a,y,.293),
                       .317 if f==1 else .299,frost if f==1 else ivory,slate,True)
    # Sliding wet-ink mane, kept separate from the muzzle, beard and antlers.
    for s in sides:
        for j in range(7):
            y=.421+.039*j+.086*sin(j*.637)
            z=2.491-.161*j
            d=.121*sin(j*1.341)
            c=glaze if j==1 else moon if j==4 else frost if j%2 else ice
            pennon([(1.298,y*s,z,.112),(.912,(y+.231)*s,z+.111,.274),
                    (.517,(y+.341)*s,z+.329+d,.226),(.093,(y+.492)*s,z+.401+d,.137),
                    (-.464,(y+.554)*s,z+.643+d,.008)],
                   c,deep_glaze if j in [1,4] else ivory,(.292,s,.543),.61)
        piece('mane%d'%s,(.981,.529*s,1.998))
    # The white mask narrows under the three eyes and widens at the muzzle.
    oval((1.144,0,2.012),(.673,.749,.763),frost,20,11)
    body([(1.223,2.217,.621,.538),(1.652,2.074,.577,.493),
          (1.853,1.949,.401,.366),(2.128,1.824,.363,.216),(2.211,1.832,.284,.143)],
         lambda i,j:ivory if i<6 else ice if i<11 else bone,14)
    for s in sides:
        oval((2.046,.241*s,1.848),(.288,.249,.191),frost,12,7)
        eye_cut((1.805,.447*s,2.203),.194,s,.744,ruby)
        stroke([(1.922,.173*s,2.294,.045),(1.721,.468*s,2.369,.139),
                (1.358,.693*s,2.291,.115),(.954,.839*s,2.428,.012)],pine,n=8)
        stroke([(1.877,.263*s,2.401,.025),(1.541,.438*s,2.578,.136),
                (1.198,.581*s,2.62,.099),(.811,.643*s,2.914,.009)],frost,n=10)
        for j in range(3):
            pennon([(1.742,.433*s,2.056-.113*j,.081),(1.493,.629*s,2.117-.121*j,.142),
                    (1.143,.82*s,1.968-.147*j,.163),(.771,1.088*s,2.026-.167*j,.012)],
                   moon if j==1 else ivory,ice,(.538,s,.154))
        facet([(1.066,.501*s,2.407,.101),(.86,.786*s,2.51,.189),
               (.397,1.112*s,2.584,.018)],(.582,s,.62),[ice,pearl,slate,jade])
        spike((2.107,.318*s,1.818),(2.166,.39*s,1.449),.114,sun)
        stroke([(2.134,.38*s,1.862,.047),(2.224,.71*s,1.784,.048),
                (2.033,1.167*s,1.834,.038),(1.941,1.398*s,2.139,.012)],gold,n=7,res=3)
        snow_horn(s)
    oval((2.282,.0,1.913),(.148,.234,.13),ink)
    oval((2.281,.0,1.973),(.113,.167,.086),mist)
    # Central brow eye in a jade sheath.
    for width,col,dx in [(.21,pine,.0),(.121,gold,.045),(.084,ember,.095)]:
        oval((1.621+dx,0,2.503+dx),(.184,width,width*1.179),col,10,6)
    facet([(1.478,.0,2.586,.174),(1.327,0,2.847,.25),(.895,.0,3.196,.12),
           (.581,.0,3.28,.004)],(0,0,1),[ice,blue,pine,chalk],.544)
    piece('head',(.841,.0,1.864))
    oval((1.844,0,1.592),(.391,.396,.164),slate,12,6)
    oval((1.884,0,1.547),(.397,.381,.11),bone)
    for s in [-1,0,1]:
        pennon([(1.913,.14*s,1.574,.126),(1.921,.213*s,1.266,.168),
                (1.72,.259*s,.993,.095),(1.631,.324*s,.713+.146*abs(s),.012)],
               ivory,ice,(1,.11*s,0))
    piece('jaw',(1.517,0,1.673),'head')
    stroke([(-1.223,0,1.456,.193),(-1.681,0,1.226,.148),(-2.043,.0,1.313,.101),
            (-2.168,.0,1.769,.137),(-2.112,.0,1.972,.178)],pine,n=11,res=3)
    for z in [1.614,1.757]:fillet((-2.171,.0,z),.163,.171,.043,gold)
    piece('tail',(-1.262,0,1.476))
    for s in [-1,0,1]:
        for j in range(2):
            x=-2.173+j*.121
            pennon([(x,.066*s,1.867,.111),(x+.102,.189*s,2.116,.204),
                    (x-.078,.242*s,2.37+.136*j,.167),(x-.397,.344*s,2.674+.14*j,.093),
                    (x-.61,.435*s,2.718+.233*j,.007)],
                   ivory if s or j else glaze,pearl if j else ice,(0,1,.195*s))
    piece('tip',(-2.126,.0,1.884),'tail')

def eye_feather(root,angle,s,span,depth,i):
    # A vane and its eye share a spherical fan spoke, set back from
    # the chest. Using two faces leaves the eyes visible in the rear.
    n=V((.935,0,.354))
    lateral=V((0,s,0))
    tall=V((-.354,0,.935))
    axis=cos(angle)*tall+sin(angle)*lateral
    tangent=sin(angle)*tall-cos(angle)*lateral
    def point(t,u=0.,offset=0.):
        curve=(depth*t*t+.11*sin(pi*t))
        return V(root)+axis*t*span+n*(curve+offset)+tangent*u
    rows=[]
    for k,width in [(0,.059),(.29,.157),(.554,.229),(.744,.311),(.858,.342),(.931,.227),(.983,.116),(1.,.006)]:
        rows.append([point(k,-width),point(k,-width*.23,.063),point(k,.0,.084),
                     point(k,width*.23,.063),point(k,width)])
    sweep(rows if s<0 else [list(reversed(row)) for row in rows],
          lambda j,k:pine if k<2 else verdigris if j in [0,3] and i%2==0 else deep_glaze if j in [0,3] else jade,
          False,False)
    for side in [-1,1]:
        e=0 if side<0 else -1
        stroke([(*tuple(row[e]),.013 if j==7 else .024) for j,row in enumerate(rows)],
               deep_glaze if side<0 else ice,n=5,res=1)
    stroke([(*tuple(point(t,0,.073)),.024 if t>.5 else .041) for t in [0,.23,.46,.61,.79]],ochre,n=6,res=1)
    loc=point(.834)
    # A stacked enamel pupil with a pointed teardrop apex.
    for d in [1,-1]:
        for col,z,w,h in [(brass,.063,.266,.327),(gold,.089,.206,.275),
                           (ink,.113,.148,.219),(glaze,.133,.089,.151)]:
            p=loc+n*(d*z)+axis*(.073 if col==glaze else .0)
            points=[]
            for j in range(12):
                a=j*tau/12.
                points.append(p+tangent*w*sin(a)*(1.+.21*cos(a))+axis*h*cos(a))
            for j in range(12):
                tri=[p+n*.029*d,points[j],points[(j+1)%12]]
                face(tri if (tri[1]-tri[0]).cross(tri[2]-tri[0]).dot(n)*d>0 else tri[::-1],col)
    if i%2==0:
        for j in range(3):
            a=.331+.097*j
            stroke([(*tuple(point(a,0.,.075)),.024),(*tuple(point(a+.052,.126,.061)),.028),
                    (*tuple(point(a+.113,.182,.028)),.006)],pearl,n=5,res=1)

def model_56():
    # Peacock with six independent spars. In the resting posture a
    # narrow wedge of sky separates each pair of twin ocelli.
    body([(-1.068,1.246,.184,.211),(-.742,1.173,.357,.327),
          (-.369,1.028,.588,.473),(-.044,1.052,.661,.646),
          (.419,1.197,.531,.606),(.678,1.393,.406,.447),
          (.724,1.617,.343,.317)],
         lambda i,j:deep_glaze if i<7 else jade if i<10 else pine,16)
    for s in sides:
        for j in range(6):
            x=.384-.098*j
            z=1.529-.109*j
            y=.379+.047*j
            pennon([(x,y*.796*s,z,.119),(x-.204,y*s,z+.016,.204),
                    (x-.502,(y+.034)*s,z-.061,.173),(x-.853,(y+.164)*s,z+.076,.014)],
                   blue if j%2 else ice,slate,(.163,s,.216))
        for j in range(3):
            x=.172-.146*j
            z=1.293+.056*j
            stroke([(x,.524*s,z,.066),(x-.253,.556*s,z+.11,.077),
                    (x-.549,.511*s,z+.148,.022)],glaze,n=8)
    for j in range(8):
        a=j*tau/8.
        oval((-.743+.093*cos(a),.357*sin(a),1.203+.409*cos(a)),.092,brass,8,5)
    fillet((-.744,0,1.207),.381,.396,.054,gold,'yz')
    piece('core',(.0,0,1.101))
    for s in sides:
        # Reversed hock and three spreading front talons, with a short rear spur.
        p=(-.019,.297*s,.977)
        stroke([(*p,.172),(.116,.314*s,.696,.137),(-.219,.406*s,.457,.093),
                (-.023,.449*s,.106,.069)],lambda i,j:pine if j<4 else brass,n=9)
        for z in [.211,.296]:fillet((-.084-.361*(z-.211),.433*s,z),.088,.091,.037,bronze,n=12)
        for j in [-1,0,1]:
            stroke([(-.059,.43*s,.126,.067),(.126,(.457+.092*j)*s,.078,.076),
                    (.384-.064*abs(j),(.47+.196*j)*s,.045,.026),
                    (.439-.083*abs(j),(.473+.212*j)*s,.011,.012)],umber,n=7)
        spike((-.02,.43*s,.119),(-.247,.496*s,.052),.078,gold)
        piece('foot%d'%s,p)
        anchor=(-.809,.046*s,1.228)
        for h in range(3):
            for k in range(2):
                j=h*2+k
                angle=.125+.261*j
                eye_feather(anchor,angle,s,3.089-.134*h+.076*(k%2),.115*h-.081*k,j)
            piece('fan%d_%d'%(h,s),anchor)
        # The cutting primaries lie clear of the tail screen.
        stroke([(.337,.357*s,1.347,.218),(.441,.769*s,1.241,.189),
                (.049,1.064*s,1.166,.131)],blue,n=9)
        for j in range(7):
            x=.391-.116*j
            y=.494+.046*j
            z=1.385-.113*j
            ex=-.761-.122*j
            ey=1.914-.093*j
            pennon([(x,y*s,z,.072),(x-.119,(y+.484)*s,z-.137,.176),
                    (ex+.601,(ey-.163)*s,z-.084,.163),(ex+.258,ey*s,z-.156,.099),
                    (ex,(ey+.134)*s,z-.411,.009)],
                   ivory if j in [0,1,5] else verdigris,blue if j%2 else moon,(.277,s,.713),.484)
            if j in [0,2,4,6]:
                stroke([(x,y*s,z+.069,.041),(x-.141,(y+.502)*s,z-.079,.033),
                        (ex+.562,(ey-.15)*s,z-.037,.026),(ex+.176,ey*s,z-.209,.007)],gold,n=5)
        for j in range(4):
            x=.384-.126*j
            y=(.623+.071*j)*s
            z=1.183+.057*j
            oval((x,y,z),(.174,.147,.233),ice if j%2 else deep_glaze,10,6)
        piece('wing%d'%s,(.201,.396*s,1.318))
    # An S-shaped neck, a continuous dark beard and a thin gilt bill.
    stroke([(.443,0,1.191,.408),(.686,.0,1.496,.361),
            (.648,.0,1.883,.298),(.543,.0,2.221,.229),
            (.668,0,2.491,.231),(.913,.0,2.603,.216)],
           lambda i,j:pine if i<=4 else deep_glaze if i<=7 else mist,n=15,res=3)
    for s in sides:
        for j in range(5):
            z=2.246-.143*j
            y=(.154+.034*j)*s
            x=.526+.018*j
            pennon([(x,y,z,.054),(x-.159,y+.103*s,z-.113,.124),
                    (x-.266,y+.151*s,z-.341,.113),(x-.553,y+.211*s,z-.541,.006)],
                   jade if j%2 else blue,slate,(.162,s,.356))
    fillet((.593,0,1.967),.316,.298,.052,gold,n=17)
    fillet((.598,0,1.913),.334,.313,.046,brass,n=17)
    oval((.941,0,1.846),(.081,.118,.141),ruby,10,6)
    facet([(.957,0,1.769,.036),(.979,.0,1.644,.092),(.971,0,1.449,.004)],
          (1,0,0),[glaze,pine,ice,moon],.623)
    body([(.629,2.613,.186,.221),(.803,2.617,.306,.282),
          (1.036,2.611,.32,.269),(1.269,2.53,.199,.173)],
         lambda i,j:jade if i<6 else slate,14)
    stroke([(1.133,0,2.536,.159),(1.393,0,2.51,.11),(1.563,0,2.454,.062),
            (1.629,0,2.356,.014)],lambda i,j:brass if i<4 else sun,n=10,res=2)
    spike((1.157,0,2.446),(1.547,.0,2.392),.102,ink)
    for s in sides:
        eye_cut((1.109,.257*s,2.618),.112,s,1.082)
        stroke([(1.296,.081*s,2.616,.027),(1.089,.248*s,2.739,.072),
                (.911,.337*s,2.707,.083),(.491,.466*s,2.788,.005)],frost,n=8)
        stroke([(1.186,.198*s,2.542,.024),(.971,.324*s,2.463,.058),
                (.789,.33*s,2.477,.052),(.461,.421*s,2.329,.008)],bone,n=7)
    piece('head',(.47,0,1.309))
    for j in range(-2,3):
        x=.341+.091*abs(j)
        y=.161*j
        z=3.367-.093*abs(j)
        stroke([(.847,.029*j,2.82,.037),(.641,.081*j,3.019,.024),
                (x,y,z,.018)],brass,n=6,res=2)
        facet([(x+.053,y*.839,z-.116,.029),(x,y,z,.105),
               (x-.092,y*1.18,z+.123,.006)],
              (1,.271*j,.311),[blue,pine,brass,glaze],.812)
    piece('crest',(.846,0,2.793),'head')

def mould(layers,paint):
    """Bevelled raised rectangles, for cast bronzes and hand-planed timber."""
    rows=[]
    for x,y,z,w,d,s in layers:
        rows.append([(x+w*u,y+d*v,z) for u,v in [
            (1,-s),(1,0),(1,s),(.5+s*.5,.5+s*.5),(s,1),(0,1),(-s,1),
            (-.5-s*.5,.5+s*.5),(-1,s),(-1,0),(-1,-s),(-.5-s*.5,-.5-s*.5),
            (-s,-1),(0,-1),(s,-1),(.5+s*.5,-.5-s*.5)]])
    sweep(rows,paint)

def model_57():
    # A ding cauldron on beast feet. The squared bowl bears the grilles,
    # loops, lid and hinge, while hot coals lie between the bronze lips.
    mould([(-.221,0,.564,1.083,.816,.68),(-.261,0,.719,1.31,1.064,.781),
           (-.326,0,1.131,1.389,1.221,.661),(-.323,0,1.877,1.438,1.229,.677),
           (-.293,0,2.186,1.444,1.189,.691),(-.248,0,2.394,1.334,1.141,.683)],
          lambda i,j:jet if j==0 else pine if j<3 else blue)
    for z,w,d,c in [(.637,1.284,1.043,brass),(.791,1.371,1.119,bronze),
                    (1.239,1.47,1.287,jet),(2.009,1.553,1.298,brass),
                    (2.157,1.532,1.298,ink),(2.307,1.474,1.242,gold)]:
        mould([(-.304,0,z-.046,w-.069,d-.063,.61),(-.304,0,z,w,d,.68),
               (-.304,0,z+.087,w+.006,d+.014,.674),(-.304,0,z+.111,w-.043,d-.056,.661)],c)
    for s in sides:
        # Grated flanks and pierced key patterns break the broad, dark body.
        for j in range(5):
            x=.397-.396*j
            stroke([(x,1.215*s,1.289,.083),(x,1.221*s,1.798,.131),
                    (x,1.218*s,1.963,.047)],ink,n=7)
            stroke([(x,1.329*s,1.427,.027),(x,1.349*s,1.697,.077),
                    (x,1.314*s,1.824,.026)],ember if j%2 else ruby,n=6)
            stroke([(x+.119,1.243*s,1.274,.041),(x+.18,1.288*s,1.623,.069),
                    (x+.119,1.249*s,2.006,.052)],bronze,n=7)
            oval((x,1.26*s,1.072),.096,ochre,8,5)
        # Stepped thunder insignia arches upward from the rear baluster.
        path=[(-1.765,.151*s,1.123),(-1.767,.487*s,1.113),(-1.763,.514*s,1.679),
              (-1.767,.244*s,1.631),(-1.776,.222*s,1.373)]
        stroke(path,brass,.071,n=7,res=1)
        stroke([(-1.839,.14*s,1.267,.053),(-1.832,.636*s,1.238,.063),
                (-1.829,.63*s,1.812,.052),(-1.826,.198*s,1.817,.047),
                (-1.822,.193*s,1.512,.039),(-1.828,.414*s,1.511,.031)],brass,n=7,res=1)
        for j in range(3):
            stroke([(-1.65,(.818+.067*j)*s,1.292,.036),
                    (-1.723,(.813+.073*j)*s,1.783,.051),
                    (-1.631,(.78+.084*j)*s,1.879,.024)],ink if j==1 else ochre,n=6)
        fillet((-.667,1.286*s,2.218),.177,.183,.049,bronze,'xz',n=14)
    piece('core',(-.183,0,1.368))
    for f in sides:
        for s in sides:
            x=.621 if f==1 else -1.043
            y=.817*s
            heel=x+.113*f
            mould([(heel,y,.03,.407,.314,.491),(heel+.014,y,.171,.4,.313,.416),
                   (x,y,.419,.226,.226,.518),(x,y,.69,.341,.317,.63),(x,y,.967,.303,.281,.53)],
                  lambda i,j:slate if j<2 else jet)
            for j in [-1,0,1]:
                toe=(heel+.239,y+.173*j,.146)
                oval(toe,(.231,.127,.147),pine,9,5)
                spike((heel+.329,y+.169*j,.119),(heel+.609,y+.183*j,.063),.101,brass)
            fillet((x,y,.398),.281,.271,.063,gold,n=12)
            fillet((x,y,.513),.294,.294,.041,bronze,n=12)
            oval((x,y+.297*s,.693),.171,ochre,10,6)
            oval((x,y+.396*s,.689),.094,glaze,8,5)
            piece('foot%d_%d'%(f,s),(x,y,.811))
    # Broad face plate, molten throat and upper jaw. It remains legible
    # at a profile angle because the hinge projects beyond the bowl.
    body([(.531,1.779,.916,.498),(.984,1.801,1.218,.683),
          (1.393,1.86,1.093,.631),(1.634,1.757,.917,.476),
          (1.806,1.668,.674,.297)],
         lambda i,j:pine if i<8 else ink,18)
    oval((1.17,.0,1.198),(.51,.958,.714),ink,19,11)
    oval((1.533,0,1.219),(.227,.762,.538),wine,17,9)
    oval((1.671,0,1.224),(.162,.516,.354),ruby,13,8)
    oval((1.817,0,1.226),(.11,.301,.289),ember,11,7)
    for s in sides:
        cx=(1.672,.714*s,1.878)
        oval(cx,(.189,.396,.359),ink,13,7)
        fillet((1.799,.731*s,1.882),.304,.303,.071,brass,'yz',n=17)
        oval((1.864,.733*s,1.89),(.099,.206,.19),ember)
        oval((1.946,.749*s,1.846),(.069,.085,.086),flame,8,5)
        stroke([(1.928,.361*s,1.861,.047),(1.983,.587*s,1.92,.092),
                (1.943,.862*s,2.062,.083),(1.869,1.124*s,2.222,.043)],ink,n=9,res=2)
        # Canted brow rolls back into a squared arch, with no human face.
        path=[(1.946,.173*s,1.972,.084),(1.859,.603*s,2.122,.124),
              (1.648,1.074*s,2.389,.159),(1.242,1.413*s,2.407,.171),
              (.842,1.428*s,2.22,.102),(.819,1.493*s,2.033,.069)]
        stroke(path,ochre,n=9,res=2)
        stroke([(1.942,.241*s,2.027,.039),(1.854,.631*s,2.217,.057),
                (1.663,1.087*s,2.489,.073),(1.266,1.46*s,2.52,.047)],gold,n=7)
        stroke([(1.792,.871*s,1.576,.097),(1.56,1.189*s,1.401,.104),
                (1.171,1.378*s,1.603,.137),(.764,1.229*s,1.479,.087)],bronze,n=9)
        for j in range(3):
            x=1.289-.214*j
            y=1.048+.036*j
            facet([(x,.921*s,1.817,.161),(x-.069,y*s,2.263,.219),
                   (x-.236,(y+.173)*s,2.544,.162),(x-.361,(y+.312)*s,2.781,.012)],
                  (1,s,.231),[verdigris,jet,brass,blue],.682)
        spike((1.878,.667*s,1.536),(2.056,.698*s,.866),.176,ivory,n=9)
        for j in range(2):
            y=(.149+.237*j)*s
            spike((1.979,y,1.508),(2.067,y,1.182+.042*j),.117,bronze,n=8)
    oval((1.886,0,1.658),(.306,.428,.262),slate,16,8)
    for s in sides:oval((2.108,.179*s,1.652),(.107,.122,.082),ink,8,5)
    # Ridge of the bridge carries a glowing rectangular seal.
    facet([(1.824,0,1.619,.244),(1.824,0,2.039,.218),
           (1.357,0,2.511,.237),(.898,0,2.706,.017)],(1,0,.341),
          [bronze,jet,ink,ochre],.761)
    oval((1.769,0,2.279),(.136,.174,.152),verm,10,5)
    piece('head',(.591,0,1.681))
    body([(.748,1.159,.659,.229),(1.228,.911,.82,.216),
          (1.671,.756,.947,.229),(1.984,.738,.781,.192),
          (2.178,.887,.472,.149)],
         lambda i,j:ink if i<5 else pine if i<10 else slate,16)
    oval((1.623,0,.901),(.457,.731,.134),wine,14,7)
    oval((1.769,0,.959),(.263,.551,.117),ember,14,7)
    for s in sides:
        stroke([(.993,.624*s,1.103,.14),(1.363,.841*s,.882,.181),
                (1.858,1.032*s,.819,.118),(2.146,.637*s,.784,.091),(2.129,.0,.767,.061)],bronze,n=8)
        spike((1.736,.883*s,.811),(1.964,1.057*s,1.296),.102,sun)
        for j in range(2):
            y=(.178+.266*j)*s
            spike((2.093,y,.839),(2.123,y,1.141),.126,ivory)
    piece('jaw',(.831,.0,1.159),'head')
    for s in sides:
        hub=(.893,1.339*s,1.716)
        oval(hub,(.276,.227,.213),bronze,11,7)
        fillet((.881,1.573*s,1.71),.149,.156,.063,gold,'xz',n=15)
        stroke([(.87,1.396*s,1.767,.126),(.751,1.723*s,1.904,.146),
                (.719,2.001*s,1.991,.124),(.811,2.233*s,1.814,.124),
                (.856,2.254*s,1.414,.147),(.95,2.142*s,1.116,.146),
                (.997,1.793*s,1.097,.164),(1.017,1.571*s,1.323,.101),
                (.959,1.483*s,1.669,.123)],lambda i,j:gold if i<4 else ochre,n=10,res=2)
        oval((.983,1.949*s,1.097),.224,ink,11,7)
        oval((1.131,1.957*s,1.114),.112,verm,9,5)
        piece('arm%d'%s,hub,'head')
    # Twin vent stacks rise through the heavy lid. Tapered fire leaves
    # move with the grate. The brighter transient flame is painted in play.
    mould([(-.292,0,2.294,1.362,1.176,.62),(-.289,0,2.462,1.362,1.158,.704),
           (-.371,0,2.673,.971,.798,.673),(-.376,0,2.713,.816,.657,.633)],
          lambda i,j:brass if j==0 else slate if i%3 else pine)
    for s in sides:
        for j in range(3):
            z=2.463+.076*j
            stroke([(-1.433+.153*j,.891*s,z),(-.481,.994*s,z),
                    (.743-.159*j,.906*s,z)],ochre,.039,n=6,res=1)
        stroke([(-1.111,.591*s,2.716,.039),(-1.113,.073*s,2.717,.038),
                (-.884,.079*s,2.731,.042),(-.883,.416*s,2.734,.031)],bronze,n=6,res=1)
        stroke([(.169,.119*s,2.708,.059),(.196,.579*s,2.717,.051),
                (-.031,.576*s,2.715,.036),(-.036,.316*s,2.713,.031)],brass,n=7,res=1)
        fillet((-.371,.43*s,2.733),.281,.264,.079,bronze,n=17)
        oval((-.371,.43*s,2.71),(.267,.246,.106),ruby,10,5)
        stream_of_fire((-.371,.429*s,2.688),-1,1.213)
    fillet((-.466,0,2.787),.342,.36,.083,brass,'xz',n=22)
    piece('lid',(-.286,0,2.314))

def model_58():
    # The keel of an abandoned ferry locks into a notch in the carapace.
    # Side planks rise at bow and stern. Both oars pivot inside rowlocks,
    # leaving the skipper's place empty beneath a torn battened sail.
    body([(-1.726,.874,.317,.278),(-1.392,.863,.79,.398),
          (-.831,.847,1.088,.517),(-.034,.912,1.163,.578),
          (.741,.891,1.078,.611),(1.183,.978,.793,.513),(1.476,1.123,.478,.426)],
         lambda i,j:pine if i<7 else mist,18)
    skirt([(-.176,0,.849,1.508,1.15),(-.162,0,1.137,1.689,1.326),
           (-.189,0,1.576,1.377,1.094),(-.244,.0,1.806,.983,.809),
           (-.197,0,1.894,.61,.492)],
          lambda i,j:slate if j==0 else pine if i%3 else verdigris,20)
    fillet((-.164,0,1.064),1.722,1.342,.083,deep_glaze,n=26)
    for s in sides:
        for j in range(6):
            a=.231+j*.513
            x=cos(a);y=s*sin(a)
            facet([(-.179+.973*x,.753*y,1.829,.254),
                   (-.209+1.426*x,1.123*y,1.457,.343),
                   (-.221+1.662*x,1.327*y,1.219,.226),
                   (-.221+1.822*x,1.361*y,.957,.011)],
                  (x,y,.537),[blue,jet,slate,ice if j%2 else mist],.593)
            stroke([(-.244+1.271*x,.941*y,1.657,.039),
                    (-.271+1.541*x,1.276*y,1.337,.036),
                    (-.261+1.677*x,1.322*y,1.17,.019)],slate,n=5)
        for j in range(3):
            x=-.791+.797*j
            z=1.616-.072*j
            stroke([(x,.47*s,1.893,.077),(x-.023,.873*s,1.747,.093),
                    (x+.044,1.056*s,z,.067)],umber,n=8)
    piece('core',(-.021,0,1.114))
    for f in sides:
        for s in sides:
            x=.816 if f==1 else -1.157
            y=.724*s
            shoulder=(x,y,1.036)
            elbow=(x-.153*f,1.149*s,.626)
            wrist=(x+.138*f,1.262*s,.339)
            stroke([(*shoulder,.311),(*elbow,.391),(*wrist,.248)],
                   lambda i,j:pine if i<4 else deep_glaze,n=11,res=3)
            oval((x+.237*f,1.307*s,.213),(.481,.357,.193),slate,11,6)
            for j in [-1,0,1]:
                ytoe=(1.326+.199*j)*s
                tip=(x+f*(.897-.12*abs(j)),ytoe+.1*j*s,.024)
                oval((x+.511*f,ytoe,.152),(.293,.127,.114),mist,9,5)
                spike((x+.624*f,ytoe,.161),tip,.098,bone)
                facet([(x-.042*f,(.942+.147*j)*s,.85,.147),(x-.239*f,(1.236+.149*j)*s,.721,.159),
                       (x-.546*f,(1.408+.124*j)*s,.441,.017)],
                      (.234*f,s,.419),[glaze,slate,ink,ice])
            piece('foot%d_%d'%(f,s),shoulder)
    # The upper and lower jaws are not cut from the same shape. Staggered
    # teeth leave a dark strip between the jaws when the mouth is shut.
    body([(.964,1.271,.522,.449),(1.281,1.41,.656,.501),
          (1.587,1.466,.589,.462),(1.934,1.389,.447,.313),
          (2.212,1.328,.391,.231),(2.439,1.314,.43,.244),
          (2.649,1.31,.354,.157)],
         lambda i,j:verdigris if i<3 else pine if i<7 else slate if i<10 else ink,16)
    for s in sides:
        oval((1.731,.427*s,1.613),(.253,.231,.223),pine)
        eye_cut((1.873,.501*s,1.661),.146,s,.836)
        stroke([(2.041,.337*s,1.703,.061),(1.812,.493*s,1.826,.107),
                (1.441,.671*s,1.777,.133),(1.06,.761*s,1.918,.009)],ice,n=8)
        stroke([(1.55,.427*s,1.717,.171),(1.378,.659*s,1.94,.119),
                (1.149,.816*s,2.041,.086),(.956,1.032*s,2.271,.008)],
               lambda i,j:ivory if i<5 else brass,n=8)
        oval((2.48,.19*s,1.476),(.182,.129,.097),slate,10,6)
        oval((2.582,.201*s,1.518),(.081,.087,.072),ink,9,4)
        for j in range(5):
            x=1.774+.191*j
            y=(.448-.051*sin(j*.74))*s
            h=.957 if j in [0,3] else 1.073
            spike((x,y,1.276),(x+.042,y+.039*s,h),.077,bone)
        for j in range(3):
            z=1.613-.133*j
            pennon([(1.664,.486*s,z,.078),(1.398,.693*s,z+.041,.139),
                    (1.256,.934*s,z-.061,.122),(.867,1.121*s,z+.094,.013)],
                   pearl if j==1 else ice,deep_glaze,(.492,s,.381))
        stroke([(2.364,.387*s,1.347,.034),(2.672,.621*s,1.271,.033),
                (2.643,.936*s,1.13,.042),(2.368,1.247*s,1.276,.033),
                (2.156,1.28*s,1.472,.006)],gold,n=7,res=3)
    for j in range(3):
        x=1.743+.193*j
        facet([(x,.0,1.524,.119),(x-.116,0,1.744-.061*j,.163),
               (x-.239,0,2.087-.171*j,.008)],(1,0,.214),
              [pine,slate,brass,ice],.841)
    piece('head',(1.029,0,1.323))
    body([(1.163,1.096,.324,.215),(1.54,1.017,.446,.168),
          (1.847,.992,.411,.136),(2.213,.946,.357,.104),
          (2.441,.949,.416,.124),(2.611,1.041,.277,.099)],
         lambda i,j:wine if i<6 else ice,12)
    for s in sides:
        for j in range(4):
            x=1.891+.193*j
            y=(.341+.063*sin(j*1.287))*s
            spike((x,y,1.017),(x+.029,y+.046*s,1.214),.073,ivory)
        for j in range(3):
            x=1.871+.203*j
            stroke([(x,.242*s,.972,.079),(x-.083,.193*s,.729,.071),
                    (x-.231,.24*s,.607,.053),(x-.261,.321*s,.483,.006)],ice,n=7)
    piece('jaw',(1.241,0,1.102),'head')
    stroke([(-1.203,.0,.891,.426),(-1.755,.0,.748,.336),
            (-2.121,.0,.619,.254),(-2.41,.0,.441,.149),(-2.631,.0,.524,.093),
            (-2.879,.0,.824,.028)],slate,n=12,res=3)
    for j in range(6):
        x=-1.646-.177*j
        z=.923-.049*j
        facet([(x,.0,z-.201,.143),(x-.09,0,z+.178,.113),
               (x-.241,0,z+.336,.008)],(1,0,.173),[ice,pine,slate,brass])
    piece('tail',(-1.239,0,.844))
    # Raised bow and plank cladding. The broken deck runs left to right.
    mould([(-.244,0,1.683,1.101,.456,.719),
           (-.239,0,1.948,1.436,.713,.612),(-.238,0,2.009,1.498,.767,.67)],
          lambda i,j:ash if j==0 else umber)
    planks=[(-2.114,.107,.59),(-1.667,.561,.163),(-1.156,.711,.036),
            (-.466,.769,.0),(.274,.76,.043),(.839,.604,.139),(1.331,.194,.441)]
    for s in sides:
        for j in range(4):
            base=1.764+.153*j
            rows=[]
            for x,y,z in planks:
                offset=.037*j
                q=base+z
                rows.append([(x,(y+offset)*s,q),(x,(y+.051+offset)*s,q+.056),
                             (x,(y+.053+offset)*s,q+.151),(x,(y-.043+offset)*s,q+.148)])
            sweep(rows,ash if j==0 else tea if j%2 else umber)
            if j==3:
                stroke([(x,(y+.176)*s,base+z+.17,.067) for x,y,z in planks],brass,n=7,res=2)
        for x,y,z in planks[1:6]:
            stroke([(x,y*s,1.843+z,.073),(x,(y+.183)*s,2.469+z,.061)],jet,n=7)
            oval((x,(y+.211)*s,2.319+z),.071,bronze,8,5)
        fillet((-.024,.943*s,2.277),.139,.164,.053,bronze,'yz',n=14)
        stroke([(-.807,.657*s,2.071,.046),(-.461,.0,3.383,.039),
                (.277,.726*s,2.292,.047)],ash,n=6,res=1)
    # Tiller, rowlocks, fixed mast and the prow's tied lantern.
    stroke([(-.477,.0,1.78,.129),(-.468,.0,3.211,.074),
            (-.521,0,4.166,.056)],ash,n=9,res=1)
    for z in [2.616,2.784,3.717,4.081]:fillet((-.493,.0,z),.091,.092,.032,bronze,n=10)
    stroke([(-1.588,.0,2.181,.073),(-2.191,.0,2.681,.071),
            (-2.394,.0,3.241,.059)],umber,n=7,res=1)
    fillet((-2.252,.0,2.836),.126,.123,.04,gold,'yz',n=13)
    stroke([(1.011,.0,2.253,.064),(1.374,.0,3.127,.042),
            (1.546,0,3.064,.031),(1.595,0,2.983,.032)],ash,n=7)
    oval((1.573,0,2.839),(.129,.143,.196),ruby,12,6)
    for z in [2.71,2.961]:fillet((1.573,0,z),.124,.123,.039,ochre,n=13)
    piece('ship',(-.246,.0,1.778))
    for s in sides:
        anchor=(-.024,.943*s,2.277)
        path=[(.302,.291*s,2.56,.068),(*anchor,.077),
              (-.682,2.007*s,1.357,.079),(-1.201,2.676*s,.451,.093)]
        stroke(path,ash,n=8,res=1)
        facet([(-.546,1.81*s,1.524,.097),(-.742,2.113*s,1.231,.191),
               (-1.088,2.492*s,.697,.24),(-1.264,2.787*s,.316,.218)],
              (.028,s,.753),[brass,tea,ash,umber],.256)
        stroke([(-.573,1.877*s,1.476,.086),(-.713,2.106*s,1.234,.121)],ink,n=8)
        piece('oar%d'%s,anchor,'ship')
    # Traditional battens. Negative space along the lower edge reads
    # as a torn sail in both front and rear silhouettes.
    def canvas(u,v):
        return (-.519+.286*sin(pi*u)-.081*(1-v),(.766+.276*(1-v))*(2*u-1),2.688+v*1.299+.182*u)
    rows=[]
    for j in range(8):
        v=.141+.859*j/7
        rows.append([canvas(h/14.,v) for h in range(15)])
    sweep(rows,lambda i,j:(ivory if (i+3*j)%5 else bone) if j>0 and 0<i<13 else ochre,False,False)
    for k in range(7):
        u=(k+.5)/7
        tracing([(*canvas(u,.202),.157),(*canvas(u,.083),.124),
                 (*canvas(u,-.13+.141*sin(k*2.357)),.047)],
                parchment if k%2 else ivory,None,(1,0,0))
    for v in [.141,.431,.724,1.]:
        stroke([(*canvas(i/10.,v),.041 if v<.9 else .059) for i in range(11)],umber,n=7,res=1)
        beam=canvas(.5,v)
        stroke([(-.498,.0,beam[2],.068),(*beam,.071)],ash,n=6,res=1)
    for d in [-1,1]:
        stroke([(*canvas(.5-.123*d,.36),.037),(*canvas(.5+.091*d,.583),.063),
                (*canvas(.5-.093*d,.813),.033)],blood,n=6,res=1)
        tracing([(-.531,.0,4.073,.114),(-.971,.0,4.167,.136),
                 (-1.274,.183*d,4.077,.081),(-1.727,.241*d,4.138+.041*d,.013)],
                ruby if d==1 else blood,verm,(0,1,.19),.016)
    piece('sail',(-.519,.0,2.834),'ship')

def model_59():
    # A thunder ox carrying its own drum frame. The beaters hinge on
    # two uprights behind the heads. The raised horns stay in front of it.
    body([(-1.61,1.153,.285,.331),(-1.378,1.266,.646,.578),
          (-.881,1.322,.741,.659),(-.315,1.307,.773,.711),(.074,1.393,.819,.779),
          (.673,1.421,.904,.841),(1.017,1.434,.773,.683),(1.224,1.519,.56,.497)],
         lambda i,j:slate if i<=7 else ink if j<4 else coat,16)
    for s in sides:
        for j in range(6):
            x=1.086-.147*j
            y=(.671+.176*sin(.536*j))*s
            z=1.813-.112*j
            pennon([(x,y*.761,z+.089,.158),(x-.231,y,z+.162,.227),
                    (x-.513,y+.161*s,z+.096,.278),(x-.621,y+.19*s,z-.187,.166),
                    (x-.763,y+.098*s,z-.49,.013)],
                   mist if j in [0,1,3] else coat,slate,(.176,s,.46))
        # Cloud scars cut into the flanks, lightning flowing toward
        # the drum lashings instead of terminating on the hooves.
        stroke([(-.319,.813*s,1.637,.063),(-.59,.79*s,1.407,.094),
                (-.411,.832*s,1.36,.076),(-.929,.787*s,1.17,.049),
                (-.686,.799*s,1.098,.046),(-1.046,.687*s,.967,.012)],glaze,n=6,res=1)
        stroke([(-.276,.762*s,1.507,.073),(-.127,.822*s,1.182,.081),
                (-.064,.683*s,.902,.067),(-.383,.576*s,.694,.029)],ruby,n=8)
        stroke([(-1.338,.446*s,1.597,.161),(-1.371,.677*s,1.967,.132),
                (-1.313,.811*s,2.557,.092),(-1.217,.844*s,2.767,.071)],ash,n=8,res=2)
        fillet((-1.303,.809*s,2.456),.12,.132,.049,gold,n=13)
        oval((-1.214,.844*s,2.749),.126,ochre,10,6)
        oval((-.316,.731*s,1.86),(.416,.411,.179),jet)
        for j in [-1,1]:
            stroke([(-.791+.464*j,.0,2.001,.084),(-.664+.369*j,.681*s,1.993,.081),
                    (-.537+.456*j,1.309*s,1.958,.058)],umber,n=8)
    fillet((.249,0,1.326),.876,.873,.109,blood,'yz',n=20)
    fillet((-.914,0,1.344),.739,.683,.077,brass,'yz',n=20)
    piece('core',(.0,0,1.226))
    for s in sides:
        for f in sides:
            x=.714 if f==1 else -1.144
            y=(.593 if f==1 else .526)*s
            knee=(x-.147*f,y,.793)
            hoof=(x+.062*f,y,.341)
            fillet((x+.048*f,y,.336),.227,.206,.064,bronze,n=13)
            fillet((x+.031*f,y,.484),.224,.212,.076,pine,n=13)
            for j in range(3):
                z=.71+.153*j
                facet([(x-.123,y,z+.033,.126),(x-.161,y+.283*s,z,.138),
                       (x-.376,y+.309*s,z-.264,.012)],(.241,s,.162),[ice,jet,slate,deep_glaze])
            animal_leg(f,s,(x,y,1.38 if f==1 else 1.254),knee,hoof,
                       .398 if f==1 else .369,coat,ink,True)
    # An ox muzzle and nose ring, set low between the solid eyebrows.
    body([(.784,1.587,.509,.462),(1.043,1.703,.77,.752),
          (1.326,1.774,.817,.701),(1.641,1.695,.647,.594),
          (1.843,1.482,.526,.461),(2.001,1.326,.399,.259)],
         lambda i,j:slate if i<5 else coat,17)
    oval((1.969,.0,1.338),(.324,.54,.316),mist,16,9)
    oval((1.987,.0,1.267),(.314,.509,.191),slate,13,6)
    fillet((2.224,.0,1.137),.233,.257,.069,gold,'yz',n=18)
    for s in sides:
        oval((2.217,.231*s,1.394),(.096,.164,.093),ink,9,5)
        eye_cut((1.644,.592*s,1.911),.167,s,.892)
        stroke([(1.883,.224*s,1.991,.068),(1.658,.549*s,2.024,.139),
                (1.417,.863*s,2.166,.117),(1.133,1.027*s,2.397,.009)],ivory,n=9)
        facet([(1.311,.697*s,1.79,.068),(1.184,.933*s,1.672,.203),
               (.913,1.256*s,1.637,.137),(.626,1.471*s,1.816,.011)],
              (.693,s,.429),[ink,blood,bronze,mist],.513)
        for j in range(5):
            x=1.643-.092*j
            y=(.491+.051*j)*s
            z=1.612-.088*j
            pennon([(x,y,z,.081),(x-.083,y+.228*s,z-.183,.194),
                    (x-.188,y+.217*s,z-.417,.113),
                    (x-.466,y+.309*s,z-.629,.007)],
                   mist if j%2 else slate,ink,(.356,s,.193))
        # Wax-white crescent horn with forged roots, and a blue electric vein.
        horn=[(1.169,.517*s,2.096,.236),(1.237,.921*s,2.192,.297),
              (1.308,1.471*s,2.103,.236),(1.328,1.946*s,2.284,.171),
              (1.416,2.182*s,2.696,.098),(1.588,2.267*s,3.134,.007)]
        stroke(horn,lambda i,j:pine if j<3 else frost if i<6 else ice,n=13,res=3)
        for k in [.849,1.036,1.163]:
            fillet((1.286,k*s,2.171),.303,.302,.048,bronze if k==1.036 else brass,'xz',n=15)
        stroke([(1.548,1.171*s,2.133,.042),(1.54,1.618*s,2.14,.062),
                (1.508,1.871*s,2.294,.052),(1.554,2.133*s,2.602,.028),
                (1.571,2.26*s,2.913,.012)],glaze,n=7,res=2)
        for j in range(2):
            z=2.287+.244*j
            spike((1.327,(1.916+j*.188)*s,z),
                  (1.289,(2.293+j*.17)*s,z+.151),.093,moon)
    for j in range(4):
        z=2.043+.124*j
        facet([(1.736-.18*j,0,z-.176,.147),(1.612-.133*j,.0,z+.177,.232),
               (1.357-.177*j,.0,z+.352,.144),(1.053-.114*j,.0,z+.424,.011)],(0,0,1),
              [jet,ink,deep_glaze,glaze if j==0 else slate],.566)
    # Forehead scar shaped like a broken lightning flash.
    stroke([(1.926,0,1.524,.021),(1.855,.102,1.827,.078),
            (1.845,-.094,1.82,.056),(1.721,.0,2.163,.091),
            (1.512,.072,2.384,.006)],glaze,n=7,res=1)
    piece('head',(.896,.0,1.721))
    stroke([(-1.298,0,1.369,.133),(-1.762,0,1.266,.119),
            (-1.988,.0,.936,.084),(-2.217,.0,.962,.069),
            (-2.451,.0,1.42,.069)],coat,n=8,res=3)
    for j in [-1,0,1]:
        facet([(-2.386,.037*j,1.188,.073),(-2.472,.176*j,1.496,.194),
               (-2.427,.219*j,1.694,.139),(-2.659,.245*j,1.914,.011)],
              (.136,1,.0),[jet,deep_glaze,slate,ice if j==0 else mist])
    piece('tail',(-1.391,.0,1.343))
    for s in sides:
        x=-.208
        y=.833*s
        # Lacquer barrel, hide membrane, double tacks, carrying ropes
        # and raised central boss. Both drums are free to recoil a few cm.
        skirt([(x,y,1.914,.487,.479),(x,y,2.057,.592,.593),(x,y,2.272,.636,.647),
               (x,y,2.513,.597,.592),(x,y,2.61,.544,.544)],
              lambda i,j:wine if i%3 else ruby,18)
        oval((x,y,2.612),(.533,.533,.041),frost,18,7)
        for z,r,c in [(1.973,.527,bronze),(2.081,.617,ink),
                      (2.476,.627,bronze),(2.563,.58,ink),(2.627,.548,ochre),
                      (2.652,.174,ruby)]:
            fillet((x,y,z),r,r,.041,c,n=20)
        oval((x,y,2.653),(.127,.128,.037),verm,11,6)
        for j in range(12):
            a=tau*j/12.
            c,d=cos(a),sin(a)
            oval((x+.608*c,y+.608*d,2.51),.049,gold,7,4)
            stroke([(x+.59*c,y+.59*d,2.442,.019),
                    (x+.637*cos(a+.211),y+.649*sin(a+.211),2.313,.041),
                    (x+.597*c,y+.593*d,2.111,.017)],bronze,n=5,res=1)
        piece('drum%d'%s,(x,y,1.946))
        pivot=(-1.236,.847*s,2.739)
        stroke([(-1.574,y,2.581,.077),(*pivot,.098),(-.744,y,3.004,.071),
                (-.219,y,3.142,.084)],ash,n=8,res=1)
        for px,pz in [(-1.154,2.786),(-.796,2.974),(-.447,3.074)]:
            fillet((px,y,pz),.09,.103,.033,gold,'yz',n=11)
        oval((-.223,y,3.142),(.164,.171,.149),ink,10,6)
        fillet((-.226,y,3.154),.177,.167,.041,bronze,'yz',n=12)
        for j in range(2):
            tracing([(-1.463,y,2.643,.039),(-1.787,y+.161*s,2.613,.114),
                     (-2.025,y+.256*s,2.358,.089),(-2.184,y+.427*s,2.477-.31*j,.013)],
                    blood if j==0 else verm,ruby,(0,s,.371),.022)
        piece('stick%d'%s,pivot)

def king_weapon(s,h,hand):
    # Three opposing pairs: the hooked sweep, the sun cleaver and the
    # raised thunder vajra. Each guard seats against its own clenched fist.
    grip=V(hand)
    axis=[V((.833,.483*s,.021)),V((.11,.879*s,.398)),V((.167,.174*s,.957))][h].normalized()
    lateral=[V((.361,-.326*s,.831)),V((.083,.317*s,-.765)),V((.093,.943*s,-.363))][h]
    lateral=(lateral-axis*lateral.dot(axis)).normalized()
    plane=lateral.cross(axis)
    def q(t,u=0.,w=0.):
        return tuple(grip+axis*t+lateral*u+plane*w)
    stroke([(*q(-.397),.073),(*q(.288),.087)],jet,n=8,res=1)
    for j in [-.367,-.249,.173,.247]:
        stroke([(*q(j),.098),(*q(j+.051),.097)],gold,n=7,res=1)
    oval(q(-.383),.119,brass,9,5)
    oval(q(-.434),.083,ruby,8,4)
    for sign in sides:
        spike(q(.239),q(.193,.233*sign),.11,bronze)
    if h==0:
        facet([(*q(.291),.083),(*q(.63,.05),.137),(*q(.911,.189),.193),
               (*q(1.179,.442),.139),(*q(1.271,.79),.008)],
              plane,[ink,ivory,pearl,slate],.461)
        stroke([(*q(.299,-.086),.026),(*q(.669,-.092),.038),(*q(.995,.02),.056),
                (*q(1.306,.359),.048),(*q(1.276,.772),.008)],glaze,n=6)
        stroke([(*q(.359,.051,s*.049),.021),(*q(.781,.142,s*.067),.031),
                (*q(1.048,.34,s*.071),.014)],bronze,n=5)
    elif h==1:
        stroke([(*q(.237),.099),(*q(.616),.091),(*q(.834),.054)],bronze,n=9)
        for sign in sides:
            facet([(*q(.596,.062*sign),.124),(*q(.794,.269*sign),.208),
                   (*q(.773,.562*sign),.151),(*q(.574,.744*sign),.087),(*q(.336,.838*sign),.007)],
                  plane,[bone,blue,ice,ivory],.569)
            stroke([(*q(.862),.052),(*q(.98,.291*sign),.058),(*q(.903,.594*sign),.051),
                    (*q(.664,.777*sign),.024),(*q(.33,.842*sign),.008)],gold,n=6,res=2)
        oval(q(.712),.201,ochre,11,6)
        oval(q(.713,.0,.147*s),.118,verm,9,5)
    else:
        facet([(*q(.219),.11),(*q(.516),.165),(*q(.829),.119),(*q(1.143),.011)],
              plane,[gold,slate,brass,pearl],.638)
        for sign in sides:
            facet([(*q(.246,.031*sign),.078),(*q(.367,.237*sign),.093),
                   (*q(.629,.288*sign),.123),(*q(.862,.146*sign),.043),
                   (*q(.924,.019*sign),.006)],plane,[brass,ash,ivory,bronze],.811)
        oval(q(.596),.117,verm,10,6)
    piece('blade%d_%d'%(h,s),hand,'arm%d_%d'%(h,s))

def model_60():
    # Six-armed guardian of the black sun. An actual pivot on the back
    # carries the open halo so apertures show sky rather than a black disc.
    skirt([(-.103,0,.824,.439,.538),(-.058,0,1.114,.496,.551),
           (.0,0,1.361,.421,.483),(-.034,0,1.617,.468,.536),
           (-.066,0,1.961,.493,.713),(-.066,0,2.129,.411,.581),
           (.0,0,2.222,.29,.333)],lambda i,j:jet if j<3 else slate if i%4 else mist,18)
    for s in sides:
        # Smooth heavy central plates leave the small hand shapes readable.
        for j in range(3):
            z=1.957-.168*j
            d=.489-.047*j
            stroke([(.453,.0,z-.159,.063),(.423,.232*s,z-.106,.122),
                    (.261,d*s,z-.027,.103),(-.093,(d+.143)*s,z,.083)],slate,n=9)
            stroke([(.489,.006*s,z-.19,.031),(.446,.221*s,z-.154,.047),
                    (.291,(d+.058)*s,z-.089,.04),(-.086,(d+.144)*s,z-.081,.022)],
                   gold if j==0 else ochre,n=6)
        for j in range(5):
            a=.277+.61*j
            x=cos(a);y=sin(a)*s
            tracing([(-.089+.417*x,.461*y,1.273,.158),(-.121+.581*x,.627*y,.911,.222),
                     (-.334+.687*x,.796*y,.619,.186),(-.541+.744*x,.827*y,.311+.083*j,.119),
                     (-.697+.771*x,.887*y,.26+.079*j,.013)],
                    jet if j%2 else slate,bronze,(x,y,.173),.039)
        for j in range(6):
            a=j*pi/12.
            oval((.473*cos(a),.654*sin(a)*s,1.787+.267*sin(a)),.109,ivory if j%2 else brass,8,5)
    for z,w,col in [(1.227,.533,ink),(1.318,.556,blood),(1.397,.498,bronze)]:
        fillet((-.011,0,z),w*.872,w,.073,col,n=16)
    fillet((.487,.0,1.317),.224,.223,.073,brass,'yz',n=17)
    oval((.526,.0,1.308),(.081,.169,.177),verm,11,6)
    fillet((-.041,.0,2.197),.436,.461,.126,blood)
    stroke([(-.177,0,1.908,.254),(-.887,0,2.164,.222)],ink,n=10,res=1)
    piece('core',(-.066,0,1.486))
    for s in sides:
        # Three hinges are staggered along the spine so none of the arms
        # starts out inside the next. The elbow leads into a flared vambrace.
        shoulders=[(.197,.479*s,1.736),(-.013,.614*s,1.956),(-.272,.453*s,2.104)]
        elbows=[(.536,.913*s,1.263),(.013,1.107*s,1.717),(-.39,.944*s,2.46)]
        grips=[(1.058,.891*s,1.332),(.212,1.654*s,1.984),(.079,1.051*s,2.911)]
        for h in range(3):
            p,e,g=shoulders[h],elbows[h],grips[h]
            v=V(g)-V(e)
            stroke([(*p,.217),(*tuple(V(p).lerp(V(e),.339)),.231),
                    (*e,.158),(*tuple(V(e).lerp(V(g),.431)),.176),(*g,.117)],
                   lambda i,j:coat if j<4 else slate,n=10,res=2)
            oval(p,(.233,.251,.248),mist,9,6)
            oval(e,.194,slate,9,5)
            for j in [.113,.59,.768]:
                anchor=V(e)+v*j
                stroke([(*tuple(anchor),.186),(*tuple(anchor+v*.094),.203)],
                       gold if j<.7 else ruby,n=10,res=1)
            for j in range(2):
                x,y,z=tuple(V(p).lerp(V(e),.169+.317*j))
                facet([(x-.18,y-.037*s,z-.057,.119),(x-.034,y+.168*s,z+.021,.173),
                       (x+.097,y+.33*s,z+.126,.019)],
                      (1,s,.073),[brass,slate,jet,bronze],.621)
            oval(g,(.236,.174,.173),ink,11,7)
            for j in range(3):
                oval((g[0]+.143,g[1]+.071*s,g[2]+(j-1)*.082),(.079,.099,.058),stone,7,4)
            piece('arm%d_%d'%(h,s),p)
            king_weapon(s,h,g)
        # Wrapping crimson wind-ribbons are fixed below the bottom arm,
        # well clear of the lacquer wheel rotating behind the shoulders.
        for j in range(2):
            tracing([(-.126,.401*s,1.277,.097),(-.678,.676*s,1.1+.115*j,.154),
                     (-1.097,.929*s,.733+.1*j,.127),(-1.418,1.324*s,.872-.123*j,.184),
                     (-1.807,1.543*s,1.286-.14*j,.104),(-2.163,1.618*s,1.184-.416*j,.021)],
                    ruby if j==0 else blood,verm,(.099,s,.426),.023)
        piece('veil%d'%s,(-.147,.497*s,1.214))
        sandal(s,(-.113,.328*s,1.188),(.331,.577*s,.789),(-.07,.577*s,.336),.329,slate)
    # Single cast, fluted ivory mask. A recessed beak and three pointed
    # crown tabs replace the human nose and jaw. No floating facial parts.
    oval((.051,0,2.512),(.477,.471,.51),ink,16,10)
    body([(.063,2.561,.383,.434),(.286,2.506,.414,.469),
          (.483,2.423,.31,.342),(.567,2.362,.148,.231)],
         lambda i,j:ice if i<=3 else ivory if i<8 else mist,16)
    for s in sides:
        eye_cut((.511,.203*s,2.449),.143,s,.706)
        stroke([(.641,.079*s,2.548,.024),(.449,.343*s,2.633,.126),
                (.39,.443*s,2.704,.073),(.166,.67*s,2.898,.013)],frost,n=8)
        facet([(.444,.189*s,2.356,.069),(.334,.346*s,2.302,.131),
               (.271,.436*s,2.051,.013)],(1,s,.161),[ivory,ink,bronze,slate])
        stroke([(.529,.194*s,2.344,.046),(.459,.26*s,2.226,.035),
                (.373,.173*s,2.134,.01)],ruby,n=6)
        stroke([(.009,.32*s,2.791,.118),(-.116,.512*s,3.014,.147),
                (-.024,.673*s,3.29,.089),(.263,.679*s,3.541,.009)],
               lambda i,j:bronze if i<=4 else gold,n=10,res=3)
        for j in range(5):
            z=2.713-.108*j
            y=.346+.039*j
            pennon([(.036,y*s,z,.084),(-.164,(y+.14)*s,z+.113,.189),
                    (-.463,(y+.247)*s,z+.073,.177),(-.837,(y+.326)*s,z-.083,.016)],
                   jet if j%2 else coat,slate,(.217,s,.447))
        fillet((-.023,.511*s,2.307),.096,.186,.041,ochre,'xz',n=12)
        oval((-.016,.517*s,2.136),.071,ruby,8,4)
    facet([(.576,0,2.592,.082),(.69,0,2.421,.139),
           (.649,.0,2.221,.107),(.574,.0,2.036,.006)],(1,0,.1),
          [ivory,slate,ink,ice],.734)
    for j in [-1,0,1]:
        c=abs(j)
        facet([(.349,.211*j,2.691,.116),(.266,.337*j,2.932,.189),
               (.09,.438*j,3.166-.081*c,.142),(-.14,.52*j,3.549-.261*c,.011)],
              (1,0,.173),[gold,ochre,jet,bronze],.594)
    oval((.519,0,2.823),(.123,.166,.193),brass,10,7)
    oval((.616,.0,2.814),(.071,.104,.118),ruby,9,6)
    piece('head',(-.027,.0,2.173))
    # Flame-wheel, forged on both sides. The empty centre, the offset
    # tongues and the broad rim distinguish the back of the silhouette.
    x=-.839
    z=2.224
    fillet((x,0,z),1.447,1.447,.143,slate,'yz',n=36)
    for dx,r,col,w in [(-.139,1.462,gold,.048),(.14,1.441,bronze,.059),
                       (.0,1.271,brass,.054),(.0,1.634,ochre,.056)]:
        fillet((x+dx,.0,z),r,r,w,col,'yz',n=36)
    oval((x,0,z),(.226,.437,.436),brass,16,8)
    fillet((x-.171,0,z),.399,.392,.067,ink,'yz',n=22)
    oval((x-.226,0,z),(.129,.34,.317),ruby,14,8)
    for j in range(12):
        a=tau*j/12.
        def spoke(r,da=0.,dx=.0):
            return (x+dx,r*cos(a+da),z+r*sin(a+da))
        facet([(*spoke(1.273,-.056),.133),(*spoke(1.634),.223),
               (*spoke(1.866,.132),.129),(*spoke(1.954,.272),.011)],
              (1,0,0),[bronze,ochre,verm,gold],.361)
        oval(spoke(1.441,.0,-.123),.11,bronze,9,5)
        oval(spoke(1.441,.0,.124),.076,verm,8,5)
        if j%2==0:
            facet([(*spoke(.287,-.17),.146),(*spoke(.719,-.226),.151),
                   (*spoke(1.103,-.097),.213),(*spoke(1.384,.0),.078)],
                  (1,0,0),[umber,brass,jet,bronze],.376)
    piece('wheel',(x,.0,z))
