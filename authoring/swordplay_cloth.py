"""Embroidery, articulated layers and grip inserts for swordplay.py."""
skin='E8AF8C';light_skin='F6CEAD';skin_shadow='B4785D';cool_gold='DFBC75'
indigo='22404C';glaze='6CD0BA';pine='215358';cloud='8DAAAA'
red_lake='981821';silk_red='DF291E';ember_red='FF5630'
neck=(0.,0.,1.47)
head=(0.,0.,1.665)
hip=(0.,0.,.86)
belt=(.0,.0,.94)
hand=(.706,-.45,1.27)

def kneaded_white(i,p,c):
    # Narrow folds alternate between pale celadon underpainting and snow.
    x,y,z=p
    if c[1]<.52 or c[0]-c[2]>.17:return c[:3]
    drag=abs(y)-.149*(z-1.)
    crease=max(0.,sin(53.*drag+x*11.+z*4.))**7
    light=.932+.051*sin(z*20.-x*13.)-.135*crease
    return tuple(c[j]*light+.021*j*crease for j in range(3))

def make_tailor():
    group('布衣 · 交领与腰佩',(0,0,0))
    start()
    reuse('hero',16317,18002)
    # Heavy knotted buckle close to the pelves. Its pendant swings separately.
    oval((.194,-.005,.931),(.023,.084,.071),ink,16,8)
    ring((.213,-.006,.931),.061,.058,.01,cool_gold,'yz')
    oval((.221,-.006,.931),(.026,.041,.041),glaze)
    for s in sides:
        repeat_leg(s,[(.207,.048,.903,.014),(.192,.109,.885,.012),(.126,.177,.868,.008),
                   (.029,.231,.887,.012),(-.168,.109,.894,.011)],gold)
    for z,h,c in [(.988,.009,cool_gold),(.964,.012,coat2),(.894,.011,brass),(.869,.01,jet)]:
        ring((.0,.0,z),.183,.219,h,c)
    for s in sides:
        repeat_leg(s,[(.149,.119,.977,.014),(.128,.163,.968,.011),
                      (.106,.184,.947,.012),(.049,.218,.911,.015),
                      (.002,.221,.891,.012)],silk_red)
    finish('waist',hip)
    reuse('hero',0,48)
    reuse('hero',12845,16317,colour=kneaded_white)
    # Worn dark binding under the two crossing collar panels.
    for s in sides:
        path=[(.002,.213,1.431,.031),(.127,.173,1.342,.031),(.174,.087,1.245,.037),
              (.171,.009,1.161,.027)] if s<0 else [
              (.011,.217,1.42,.038),(.145,.145,1.312,.032),(.18,.062,1.198,.032),
              (.172,-.058,1.089,.029),(.158,-.117,.973,.024)]
        repeat_leg(s,path,indigo)
        repeat_leg(s,[(x+.018,y+.021,z+.006,.0087)for x,y,z,w in path],cool_gold)
        repeat_leg(s,[(x+.024,y-.012,z+.003,.0097)for x,y,z,w in path],pearl)
        for i in range(3):
            j=i*.037
            repeat_leg(s,[(-.087,.186,1.285-j,.002),(-.131,.142,1.233-j,.009),
                        (-.167,.066,1.158-j,.016),(-.166,.026,1.066-j,.001)],cloud)
    finish('chest',belt,'waist')
    reuse('hero',18266)
    finish('sheath',(-.221,0,1.115),'chest')
    # Clasp, carved jade ring, silk cord and a threadbare red tassel.
    stripe([(.127,-.133,.957,.014),(.183,-.176,.897,.012),(.193,-.199,.861,.015)],gold)
    ring((.201,-.211,.798),.073,.072,.018,pine,'xz')
    ring((.199,-.225,.798),.071,.067,.012,glaze,'xz')
    stripe([(.131,-.234,.798,.012),(.16,-.235,.841,.008),(.183,-.235,.857,.001)],pearl)
    tassel((.201,-.217,.726),.596,-1,.063)
    finish('charm',(.132,-.143,.942),'waist')
    # Folded front panels stop the thighs showing through in a deep stance.
    for s in sides:
        rows=[]
        for j in range(19):
            u=j/18
            pts=[]
            for k in range(11):
                f=k/10
                x=.184-.162*f*f+u*(.064-.134*f)+.014*sin(10.*f+.6*u)
                y=s*(-.027+(.205+.101*u)*f)
                z=.886-.486*u-.057*sin(f*3.)*u+.081*u*f
                pts.append((x,y,z))
            rows.append(pts)
        def hems(i,j):
            if j==17 or i==0:return jet
            if j==16 or i==1:return brass
            if i==7:return cloud
            if i in [2,6,8]:return ivory
            return pearl if i in [3,4] else ice
        sweep(rows,hems,False,False)
        finish('pleat'+str(s),(.019,.063*s,.861),'waist')

    group('斗笠 · 旧漆与系缨',(0,0,0))
    def fringe(i,p):
        # Sweep the locks back from the outer canthus. The chin must project
        # beyond the scarf even with the head a little bowed.
        if 2128<=i<3348:
            d=min(1.,max(.0,(1.747-p.z)/.13))
            p.x-=.052*d
            p.z-=.032*d
        elif i<1296 and p.z<1.589:
            p.x+=.018*(1.-(p.z-1.493)/.096)*max(.0,p.x/.162)
        return p
    reuse('hero',48,3348,shape=fringe)
    for s in sides:
        repeat_leg(s,[(.086,.094,1.644,.002),(.116,.081,1.64,.009),
                      (.137,.058,1.634,.01),(.149,.021,1.633,.004)],ink)
        repeat_leg(s,[(.087,.097,1.628,.002),(.127,.073,1.623,.006),
                      (.144,.054,1.621,.006),(.15,.023,1.619,.002)],jet)
        repeat_leg(s,[(.121,.078,1.59,.001),(.139,.073,1.579,.003),
                      (.151,.049,1.571,.001)],skin_shadow)
        repeat_leg(s,[(.082,.084,1.542,.003),(.118,.058,1.52,.005),
                      (.154,.014,1.509,.004)],ash)
        repeat_leg(s,[(.143,.04,1.542,.001),(.163,.018,1.545,.004),
                      (.167,.0,1.545,.004)],ash)
        oval((.143,.054*s,1.615),(.006,.009,.0095),ink)
        oval((.149,.053*s,1.618),.0028,pearl)
        # The longer cheek locks continue down past the shoulder.
        repeat_leg(s,[(.062,.104,1.701,.025),(.084,.112,1.623,.016),
                      (.063,.112,1.57,.013),(.081,.116,1.494,.007),
                      (.042,.124,1.416,.002)],jet)
    stripe([(.154,.0,1.622,.009),(.171,.0,1.59,.01),
            (.181,.0,1.579,.008),(.163,.0,1.572,.005)],light_skin)
    finish('head',neck,'chest')
    def lift(i,p):
        # Ease up the front so the gaze survives the elevated camera.
        x,y,z=p
        p.z+=.024+.165*x-.019*abs(y)
        p.y*=1.035
        return p
    reuse('hero',3348,12375,shape=lift)
    reuse('hero',12375,12443,shape=lift)
    reuse('hero',12610,12678,shape=lift)
    def brim(r,z,w,colour,offset=.0,arc=tau):
        path=[]
        for i in range(73):
            angle=offset+arc*i/72
            x=.011+.447*r*cos(angle)
            y=.428*r*sin(angle)
            path.append((x,y*1.035,z+.076*x+.02*y+.004*sin(angle*3),w))
        stroke(path,colour,n=6,res=1)
    brim(1.003,1.787,.013,ink)
    brim(.994,1.80,.008,brass)
    brim(.959,1.806,.006,cool_gold,-1.871,1.872)
    brim(.392,1.905,.009,red_lake)
    brim(.369,1.912,.005,ember_red)
    # Red silk passes through a bronze boss at the back. It is intentionally
    # small enough to leave the dominant silhouette quiet and charcoal-black.
    for s in sides:
        repeat_leg(s,[(-.149,.034,1.913,.013),(-.181,.103,1.896,.024),
                    (-.24,.146,1.864,.022),(-.326,.201,1.818,.002)],red_lake)
        oval((-.317,.318*s,1.769),(.027,.026,.026),cool_gold)
    finish('hat',head,'head')
    for s in sides:
        root=(-.317,.318*s,1.769)
        repeat_leg(s,[(-.318,.318,1.769,.009),(-.329,.33,1.66,.009),(-.338,.337,1.564,.008)],gold)
        oval((-.333,.336*s,1.573),(.021,.021,.029),glaze)
        tassel((-.34,.336*s,1.541),.41,-1)
        finish('cord'+str(s),root,'hat')

    group('布衣 · 广袖、胫衣与流发',(0,0,0))
    for s in sides:
        side='L' if s>0 else 'R'
        for kind,host in [('thigh','waist'),('skirt','waist'),('hair','head'),('sash','chest')]:
            code=kind+side
            reuse(code,colour=kneaded_white if kind=='skirt' else None)
            finish(code,source[code][0],host)
        boot='foot'+side
        reuse(boot,0,421)
        finish('shin'+side,source[boot][0],'thigh'+side)
        reuse(boot,421)
        for sign in sides:
            repeat_leg(s,[(-.092,.142+sign*.052,.038,.004),(.014,.142+sign*.068,.043,.007),
                          (.152,.142+sign*.058,.047,.007),(.218,.142+sign*.024,.061,.003)],slate)
            repeat_leg(s,[(.068,.142+sign*.046,.124,.006),(.127,.142+sign*.048,.101,.007),
                          (.17,.142+sign*.041,.087,.003)],brass)
        repeat_leg(s,[(.156,.142,.091,.015),(.189,.142,.094,.017),
                      (.212,.142,.113,.007),(.216,.142,.139,.001)],jet)
        finish(boot,(.0,s*.143,.124),'shin'+side)
        arm='arm'+side
        def cinch(i,p):
            if i>=3688:return p
            x=max(0.,p.x)
            # The outer cuff lies over a fitted vambrace. Shorten the fall
            # under the elbow without making the arm itself smaller.
            p.z+=.274*max(0.,1.211-p.z)
            p.y=s*(.228+.316*x+.813*(abs(p.y)-.228-.316*x))
            p.x-=.096*max(.0,min(1.,(x-.34)/.26))
            return p
        reuse(arm,0,3978,shape=cinch,colour=kneaded_white)
        for i in range(3):
            # Stack of indigo and brass rings on a padded wrist.
            v=.538+.046*i
            repeat_leg(s,[(v,.417+i*.009,1.182+i*.02,.069-.006*i),
                          (v+.019,.421+i*.009,1.191+i*.02,.068-.006*i)],
                          [ink,cool_gold,jet][i])
        repeat_leg(s,[(.569,.429,1.195,.057),(.636,.439,1.233,.052),
                      (.702,.451,1.266,.041),(.714,.449,1.272,.024)],skin)
        finish(arm,source[arm][0],'chest')
        if s>0:
            # A Taoist sword-hand. Two extended fingers run forward, palm down.
            # The thumb closes over the last two fingertips below the palm.
            def finger(path,c):
                stroke([(.706+x,.45+y,1.27+z,r) for x,y,z,r in path],c,n=9,res=3)
            oval((.712,.45,1.27),(.086,.071,.041),skin)
            oval((.67,.45,1.255),(.064,.049,.037),skin_shadow)
            finger([(.033,-.036,.014,.026),(.081,-.035,.011,.022),
                    (.145,-.029,.013,.019),(.198,-.03,.017,.015),
                    (.213,-.03,.019,.005)],light_skin)
            finger([(.032,.006,.013,.026),(.089,.009,.012,.021),
                    (.141,.013,.011,.018),(.206,.011,.012,.014),
                    (.224,.012,.015,.004)],skin)
            finger([(.059,-.012,.026,.003),(.091,-.011,.026,.004),
                    (.154,-.009,.019,.003),(.201,-.011,.014,.002)],ash)
            for i in [0,1]:
                d=i*.023
                finger([(.016,.036+d,.007,.024),(.067-d*.2,.037+d,.002,.022),
                        (.078-d*.3,.036+d,-.034,.019),(.049,.031+d,-.057,.017),
                        (.024,.028+d,-.042,.012)],skin)
            finger([(-.039,-.033,-.009,.024),(-.011,-.066,-.023,.025),
                    (.043,-.046,-.054,.019),(.059,-.008,-.063,.018),
                    (.062,.028,-.053,.012)],light_skin)
            finish('signL',(.706,.45,1.27),arm)

def make_sword():
    group('兵刃 · 剑脊、红缨与握法',(0,0,0))
    def blade_width(i,p):
        if p.x>.27:p.z=1.12*(p.z-hand[2])+hand[2]
        return p
    reuse('blade',shape=blade_width)
    ox,oy,oz=hand
    def point(x,y,z):return ox+x,oy+y,oz+z
    # A swept, dark bronze guard. The two wings are fluted on both faces.
    for s in sides:
        path=[(.127,0.,.0,.047),(.11,.0,.071,.034),(.136,.0,.136,.025),
              (.193,.0,.19,.016),(.211,.0,.217,.003)]
        stripe([(*point(x,y,z*s),r) for x,y,z,r in path],jet)
        for f in sides:
            stripe([(*point(x+.011,f*r*.764,z*s),r*.55)for x,y,z,r in path],brass)
            stripe([(*point(x-.009,f*r*.855,z*s),r*.36)for x,y,z,r in path],sun)
        oval(point(.14,s*.047,.0),(.062,.024,.064),ink)
        ring(point(.14,s*.069,.0),.042,.044,.012,cool_gold,'xz')
        oval(point(.14,s*.074,.0),(.028,.012,.033),glaze)
        stripe([(*point(.246,s*.019,.0),.011),(*point(.65,s*.017,.0),.008),
                (*point(1.445,s*.009,.0),.002)],blue)
        stripe([(*point(.212,s*.017,.013),.005),(*point(.73,s*.018,.014),.004),
                (*point(1.471,s*.009,.007),.001)],frost)
    stripe([(*point(-.253,.0,.0),.024),(*point(-.208,.0,.0),.038),
            (*point(-.086,.0,.0),.028)],jet)
    ring(point(-.186,.0,.0),.034,.035,.009,gold,'yz')
    ring(point(-.23,.0,.0),.039,.039,.009,brass,'yz')
    oval(point(-.253,.0,.0),(.029,.042,.045),glaze)
    finish('blade',hand,'armR')
    # This knot has its own pivot and hangs under gravity as the sword turns.
    knot=point(-.265,.0,.0)
    stripe([(*knot,.012),(*point(-.27,-.009,-.05),.014),
            (*point(-.265,.0,-.139),.009)],ruby)
    oval(point(-.265,.0,-.084),(.026,.027,.031),glaze)
    tassel(point(-.265,.0,-.151),.662,-1,.032)
    finish('sword_knot',knot,'blade')
    def spear_pos(i,p):
        # Keep the long spear's handle thin enough to close both hands.
        taper=.709 if -.9<p.x<.936 else .939
        if p.x>1.34:
            taper*=.747
            p.x+=.083*(p.x-1.34)
        p.y*=taper
        p.z*=taper
        return p+V(hand)
    reuse('spear',shape=spear_pos)
    for s in sides:
        stripe([(*point(1.343,s*.03,.0),.007),(*point(1.499,s*.093,.0),.014),
                (*point(1.746,s*.058,.0),.01),(*point(2.026,s*.004,.0),.002)],frost)
    finish('spear',hand,'armR')
    for s in sides:
        side='L' if s>0 else 'R'
        root=(ox,-oy*s,oz)
        # The fist and the handle share one exact frame, with the thumb
        # opposed to four fingers wrapping a cylinder, even as the wrist turns.
        def grip(p):
            return (ox+p[0],s*(.45+p[1]),oz+p[2])
        def spine(path,c):
            stroke([(*grip(pt),pt[3]) for pt in path],c,n=9,res=3)
        oval(grip((-.012,.026,-.007)),(.081,.037,.061),skin)
        oval(grip((-.081,.022,-.012)),(.053,.036,.041),skin_shadow)
        for i in range(4):
            x=-.046+i*.032
            length=1.-abs(i-1.8)*.058
            spine([(x,.05,-.009,.024),(x,.044,.034,.019),(x,.013,.046,.018),
                   (x,-.028,.032,.017),(x,-.036,-.008,.014*length),(x,-.021,-.022,.011*length)],light_skin if i%2 else skin)
        spine([(-.045,.019,-.042,.023),(.011,-.011,-.051,.024),(.048,-.04,-.031,.021),
               (.048,-.048,.003,.015),(.028,-.046,.019,.012)],light_skin)
        finish('grip'+side,root,'arm'+side)

def make_seal():
    group('掌心 · 朱札与指诀',(0,0,0))
    ox,oy,oz=hand
    for folded in [False,True]:
        def finger(corners,col=skin):
            stroke([(ox+x,oy+y,oz+z,r) for x,y,z,r in corners],col,n=9,res=3)
        oval((ox,oy,oz),(.041,.066,.073),skin)
        oval((ox-.063,oy,oz-.016),(.062,.049,.038),skin_shadow)
        finger([(-.042,.041,-.024,.024),(.011,.081,-.012,.021),
               (.043,.061,.039,.016) if folded else (.024,.106,.024,.017),
               (.028,.037,.047,.014) if folded else (.035,.116,.05,.011)],light_skin)
        for k in range(4):
            y=.041-k*.03
            tip=.177-.023*abs(1-k)
            closed=folded and k>=2
            finger([(-.009,y,.018,.021),(.003,y,.058,.018),
                   (.045 if closed else .006,y*1.17,.077 if closed else .127,.015),
                   (.063 if closed else .011,y*1.25,.034 if closed else tip,.012)],skin if k%2 else light_skin)
        finish('pinch' if folded else 'palm',hand,'armR')
    # A single folded, slightly curled talisman with paired vermilion bars,
    # seal knots and a torn foot. Its lower third sits between finger and thumb.
    for side in [-1,1]:
        def paper(y,z,x=.0):
            return (ox+.013+side*(.003+x)+.514*z*z,oy+y+.019,oz+.052+z)
        rows=[]
        for j in range(13):
            z=j*.036-.071
            rows.append([paper(y,z) for y in [-.096,-.086,-.07,.07,.086,.096]])
        sweep(rows,lambda i,j:verm if i in [1,3] or j in [1,10] else sun,False,False)
        for path in [[(-.043,.208),(.044,.208)],[(.0,.235),(-.015,.152),(.041,.162),(-.033,.101),(.035,.091),(.002,.032)],
                      [(-.043,.147),(-.033,.201)],[(.033,.182),(.047,.131)],
                      [(-.033,.009),(-.033,.051),(.028,.051),(.028,.009),(-.033,.009)]]:
            stroke([(*paper(y,z,.006),.007) for y,z in path],red_lake,res=1)
    finish('scroll',hand,'armR')
