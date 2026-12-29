"""Four regional captains and their defences."""
def model_24():
    # A tiger guardian in a patched cassock. Its heavy forearms close around
    # an actual seam of space between both palms. Stone beads hang at the chest.
    skirt([(-.046,.0,.371,.493,.58),(-.081,.0,.633,.479,.598),(.0,.0,.951,.333,.389),
           (-.036,.0,1.127,.27,.334),(.026,.0,1.442,.396,.53),(.0,.0,1.714,.304,.492),
           (.041,.0,1.819,.201,.23)],lambda i,j:[slate,coat2,jet,coat2,slate,ink][i%6],18)
    for i in range(11):
        a=tau*i/11.
        x,y=cos(a),sin(a)
        hem=.242+.118*cos(i*2.038)
        pennon([(.316*x,.356*y,1.099,.071),(.437*x,.512*y,.846,.136),(.487*x-.074,.601*y,.592,.198),
                (.578*x-.107,.664*y,hem,.211)],[auburn,slate,blood,bronze][i%4],brass if i%3==0 else auburn,(x,y,.171))
    for s in sides:
        stroke([(-.046*s,.419*s,1.727,.166),(.174,.24*s,1.633,.137),(.318,.114*s,1.514,.118),
                (.343,-.176*s,1.264,.095),(.159,-.304*s,1.173,.083)],clay if s>0 else blood,n=10)
    ring((.0,.0,1.073),.339,.391,.077,umber)
    ring((.0,.0,1.148),.351,.411,.031,gold)
    for j in range(17):
        a=tau*j/17.
        x=.492*cos(a)
        y=.514*sin(a)
        z=1.336+.291*(1.-cos(a))
        oval((x,y,z),.108 if j else .159,slate if j%3 else brass,12,7)
        oval((x+.028,y-.038,z+.072),.031,bone,6,4)
    ring((.517,.0,1.247),.134,.182,.03,gold,'yz')
    tassel((.494,.0,1.058),1.307)
    # Old iron mandorla supported by a fork behind the shoulders.
    ring((-.384,.0,1.979),.712,.743,.062,brass,'yz',36)
    ring((-.379,.0,1.981),.644,.669,.023,gold,'yz',32)
    for i in range(13):
        a=pi*i/12.
        spike((-.401,.676*cos(a),1.982+.724*sin(a)),
              (-.461,.866*cos(a),1.982+.917*sin(a)),.069,bronze)
    piece('core',(.0,.0,1.085))
    oval((.107,.0,2.01),(.371,.419,.392),bronze,18,10)
    for s in sides:
        oval((-.021,.315*s,2.233),(.135,.182,.164),coat2)
        oval((.051,.358*s,2.264),(.114,.11,.124),auburn)
        oval((.366,.136*s,1.928),(.211,.187,.171),ivory)
        brow_eye((.367,.231*s,2.072),.116,s)
        repeat_leg(s,[(.476,.067,2.096,.039),(.399,.257,2.209,.082),(.269,.389,2.244,.061),(.016,.483,2.374,.022)],bone)
        repeat_leg(s,[(.419,.131,2.106,.029),(.354,.296,2.197,.043),(.144,.381,2.225,.067),(.011,.47,2.147,.003)],jet)
        repeat_leg(s,[(.411,.159,2.048,.018),(.319,.337,2.062,.033),(.278,.416,2.029,.043),(.134,.469,1.947,.006)],ink)
        spike((.483,.157*s,1.871),(.465,.124*s,1.673),.057,frost)
        for j in range(4):
            z=2.098-.107*j
            repeat_leg(s,[(.213,.226,z,.11),(.172,.383,z-.051,.137),
                          (-.085,.492,z-.043,.091),(-.267,.603,z+.081,.002)],ivory if j!=1 else jet,n=9)
            repeat_leg(s,[(.452,.136,1.967-.036*j,.011),(.441,.314,1.947-.044*j,.014),
                          (.312,.571,1.951-.055*j,.003)],bone,5)
    oval((.534,.0,1.997),(.093,.109,.067),ink)
    for j in range(3):
        x=.114+.087*j
        z=2.399-.036*j
        stripe([(x,.244,z-.09,.004),(x,.0,z,.049),(x,-.229,z-.09,.003)],jet)
    stroke([(.267,.0,2.368,.044),(.418,.0,2.228,.031),(.431,.0,2.114,.009)],jet)
    oval((.409,0,2.211),(.047,.051,.069),verm)
    piece('head',(.027,0,1.746))
    for s in sides:
        repeat_leg(s,[(.02,.387,1.643,.211),(.04,.653,1.528,.263),(.074,.807,1.187,.237),
                      (.393,.796,1.11,.203),(.713,.591,1.313,.149)],lambda i,j:blood if j<4 else bronze if j<8 else jet,n=12)
        for j in range(3):
            x=.421+j*.072
            ring((x,(.77-j*.044)*s,1.148+j*.043),.192,.193,.028,brass,'yz')
        oval((.771,.54*s,1.479),(.172,.128,.241),bronze)
        for j in range(4):
            x=.622+.081*j
            repeat_leg(s,[(x,.557,1.487,.063),(x+.03,.546,1.683,.061),(x-.039,.534,1.809-.038*abs(j-1),.013)],bone)
        piece('arm'+str(s),(.041,.437*s,1.547))
        repeat_leg(s,[(.0,.243,.917,.187),(.064,.301,.57,.176),(-.023,.323,.221,.129),(.055,.342,.109,.112)],coat2)
        oval((.167,.326*s,.11),(.226,.167,.114),jet)
        ring((.0,.321*s,.252),.169,.159,.019,gold)
        piece('foot'+str(s),(.015,.236*s,.78))

def model_25():
    # A standing sword casket. Gilded gates swing out and five swords tip
    # forward. The two counterweights trail the moving guard rail.
    blockpiece((-.027,.0,.862),(.27,.407,.57),jet,bronze)
    blockpiece((-.027,.0,.363),(.357,.476,.111),slate,brass)
    blockpiece((-.027,.0,1.428),(.357,.473,.094),bronze,gold)
    blockpiece((-.019,.0,1.51),(.309,.389,.074),coat2,brass)
    for s in sides:
        blockpiece((-.041,.393*s,.918),(.269,.064,.551),blood,brass)
        for z in [.492,1.267]:
            blockpiece((-.045,.413*s,z),(.277,.077,.061),bronze,gold)
        ring((.008,.463*s,.903),.171,.217,.028,brass,'xz')
        spike((.013,.469*s,.712),(.018,.524*s,1.129),.074,gold)
        for j in sides:
            x=.213*j
            repeat_leg(s,[(x,.289,.407,.114),(x*.919,.398,.208,.073),(x*1.43,.427,.066,.067),
                          (x*1.774,.483,.022,.012)],coat2,n=9)
            ring((x,.393*s,.241),.102,.098,.024,brass)
        repeat_leg(s,[(-.271,.312,.514,.102),(-.309,.487,1.106,.1),(-.366,.494,1.607,.091),
                      (-.299,.666,1.892,.051),(-.204,.879,2.043,.004)],bronze)
        oval((-.276,.517*s,1.78),.087,verm)
    # Laced rear plates and a diamond-shaped bronze lock.
    for s in sides:
        stripe([(-.301,-.331*s,.493,.028),(-.33,.0,.91,.042),(-.312,.331*s,1.317,.028)],brass)
        for z in [.643,1.232]:
            oval((-.312,.257*s,z),.047,gold,8,5)
    ring((-.323,.0,.927),.152,.19,.039,bronze,'yz')
    spike((-.353,.0,.81),(-.427,.0,1.117),.092,verm)
    # Open case cavity and the guardian eye.
    blockpiece((.287,.0,.934),(.047,.361,.451),auburn,bronze)
    ring((.349,.0,1.061),.184,.221,.052,gold,'yz')
    oval((.383,.0,1.067),(.099,.146,.156),verm)
    oval((.461,.0,1.061),(.034,.059,.116),sun)
    piece('core',(.0,.0,.991))
    for s in sides:
        blockpiece((.384,.182*s,.934),(.052,.195,.446),slate,bronze)
        blockpiece((.448,.092*s,.929),(.031,.032,.423),brass,gold)
        stripe([(.458,.309*s,1.212,.019),(.462,.208*s,1.074,.051),(.462,.306*s,.992,.024),
                (.463,.194*s,.849,.034),(.462,.306*s,.647,.008)],gold)
        piece('door'+str(s),(.351,.344*s,.92))
        ring((.014,.504*s,.741),.127,.158,.028,gold,'xz')
        tassel((.019,.536*s,.62),1.292,-1,.074*s)
        piece('knot'+str(s),(.013,.487*s,.881))
    for j in range(-2,3):
        y=.142*j
        a=.371*j
        d=V((.0,sin(a),cos(a)))
        side=V((.0,cos(a),-sin(a)))
        start=V((.012,y,1.481))
        length=1.458-.172*abs(j)
        def blade(t):return start+d*(length*t)
        handle=[(*blade(-.136),.064),(*blade(.157),.061),(*blade(.223),.043)]
        tube(handle,blood,8)
        stroke([(*(blade(.145)-side*.216),.028),(*blade(.189),.069),
                (*(blade(.145)+side*.216),.028)],brass)
        sections=[]
        for t,w in [(.209,.081),(.291,.113),(.689,.094),(.877,.074),(1.,.003)]:
            mid=blade(t)
            thick=V((.541*w,.0,.0))
            sections.append([mid+thick,mid+side*w,mid-thick,mid-side*w])
        sweep(sections,lambda i,k:moon if i%2 else mist)
        stroke([(*(blade(.24)+V((.049,.0,.0))),.022),(*(blade(.587)+V((.052,.0,.0))),.019),
                (*blade(.917),.006)],gold if j==0 else ivory)
        piece('sword'+str(j),start)

def model_26():
    # River clam with a pearl and a pleated turquoise shell. The radial ribs
    # begin at the hinge, so the same edge meets the mantle at every angle.
    def valve(s):
        def at(a,r):
            end=.998+.051*sin(a*12.)**2
            w=r*end
            z=.546+s*(.083+.389*sin(pi*r)*(.793+.217*cos(a*12.)**2))+.083*r
            return V((-.849+1.971*w*cos(a),1.243*w*sin(a),z))
        rows=[]
        for j in range(11):
            r=(j+.001)/10.001
            rows.append([at((i-24)*1.426/24.,r)for i in range(49)])
        sweep(rows,lambda i,j:ink if j==0 else stone if j==9 else [blue,slate,slate,mist][i%4],False,False)
        rim=[(*p,.039)for p in rows[-1]]
        stroke(rim,gold if s==1 else bone,n=7,res=1)
        for j in range(-6,7):
            angle=j*1.426/6.
            stroke([(*at(angle,i*.1),.041-.018*i/10.) for i in range(1,11)],bone if j%2 else ice,n=7,res=1)
            if j%2==0:
                q=at(angle,.822)
                oval(q,.074,brass,9,6)
            if j%3==1:
                point=at(angle,.748)
                spike(point,point+V((.132,.187*sin(angle),s*.19)),.09,stone)
        for j in range(2):
            ridge=[(*at((i-24)*1.426/24.,.69+.16*j),.019) for i in range(49)]
            stroke(ridge,brass if j else jade,n=5,res=1)
    valve(-1)
    oval((-.013,.0,.369),(.927,.836,.252),slate,18,10)
    oval((-.088,.0,.206),(.77,.574,.204),jet,16,9)
    oval((.088,.0,.527),(.872,.83,.151),auburn,24,8)
    for j in range(16):
        a=j*tau/16
        x=.084+.796*cos(a);y=.731*sin(a)
        oval((x,y,.548),(.119,.131,.076),blood if j%2 else bronze,8,5)
    ring((.231,.0,.579),.37,.338,.082,brass)
    oval((.286,.0,.683),(.351,.348,.322),ivory,16,11)
    oval((.412,-.137,.924),(.097,.083,.064),frost)
    oval((-.819,.0,.589),(.227,.41,.211),bronze)
    piece('core',(.0,.0,.524))
    valve(1)
    ring((-.649,.0,.86),.221,.224,.031,gold,'yz')
    for s in sides:
        repeat_leg(s,[(-.722,.129,.844,.11),(-.739,.291,1.012,.082),
                      (-.789,.418,1.174,.023),(-.669,.563,1.288,.003)],bronze)
    piece('valve',(-.831,.0,.584))
    for s in sides:
        for j in range(3):
            x=.503-.456*j
            repeat_leg(s,[(x,.492,.39,.094),(x+.178,.819,.339,.098),(x+.179,1.031,.191,.076),
                          (x+.289,1.134,.114,.051),(x+.449,1.24,.141,.037),
                          (x+.511,1.243,.208,.019),(x+.491,1.191,.251,.006)],jade if j%2 else blue,n=8)
            stripe([(x+.097,.841*s,.393,.029),(x+.196,1.026*s,.268,.031),
                    (x+.294,1.141*s,.154,.022),(x+.48,1.256*s,.182,.003)],ice)
        repeat_leg(s,[(.556,.18,.412,.068),(.893,.322,.377,.064),(1.102,.352,.284,.041),
                      (1.344,.233,.251,.015),(1.386,.133,.319,.003)],bronze,n=8)
        piece('tentacle'+str(s),(.011,.542*s,.364))

def model_27():
    # Jackal huntsman. Horn in the left hand, crescent spear in the right.
    # The standard's pointed cloth is a second readable cue when he faces away.
    skirt([(-.081,.0,.821,.43,.499),(.0,.0,1.117,.328,.351),(.0,.0,1.358,.346,.377),
           (.067,.0,1.599,.419,.551),(.046,.0,1.856,.338,.529),(.103,.0,1.943,.221,.239)],
           lambda i,j:jet if i%4 else silk,16)
    for j in range(10):
        a=tau*j/10.
        x,y=cos(a),sin(a)
        pennon([(.302*x,.383*y,1.187,.096),(.489*x-.166,.561*y,.839,.172),
                (.566*x-.239,.627*y,.593,.178),(.634*x-.37,.684*y,.364+.131*cos(a*4.),.023)],
                blood if j in [0,4,5,6] else coat,brass if j%3 else slate,(x,y,.08))
    for j in range(4):
        z=1.21+j*.141
        r=.359+.031*j
        ring((.014+j*.017,0,z),r,r*1.223,.064,slate)
        ring((.014+j*.017,0,z+.037),r,r*1.223,.018,brass)
    ring((0,0,1.128),.389,.431,.092,blood)
    ring((0,0,1.193),.406,.444,.031,bronze)
    ring((.491,.0,1.534),.107,.202,.04,gold,'yz')
    oval((.528,.0,1.517),(.083,.074,.102),ember)
    for s in sides:
        # Wolf pelts binding the shoulders to the cuirass.
        for i in range(5):
            x=.392-i*.155
            y=.331+.076*sin(i)
            z=1.891+.062*sin(i*2.)
            repeat_leg(s,[(x,.187,z,.114),(x-.052,y,z+.094,.117),(x-.077,y+.173,z+.074,.093),
                          (x-.189,y+.328,z-.032,.101),(x-.371,y+.357,z-.223,.003)],
                          stone if i%2 else bone,n=8)
        stripe([(.368,.196*s,1.242,.031),(.37,.282*s,1.413,.042),(.146,.456*s,1.764,.052),
                (-.281,.366*s,1.937,.044)],bronze)
    stroke([(-.217,.113,1.021,.061),(-.481,.152,1.726,.054),(-.812,.267,2.711,.046),
            (-.934,.311,3.212,.037)],clay)
    spike((-.849,.303,3.014),(-1.022,.338,3.419),.109,gold)
    ring((-.821,.273,2.869),.121,.143,.034,brass,'xz')
    piece('core',(.0,0,1.144))
    for j in range(3):
        z=2.963-j*.211
        x=-.886+.074*j
        pennon([(x,.328,z,.099),(x-.328,.318,z-.046,.151),(x-.706,.112,z+.019,.124),
                (x-1.057,.098,z-.133,.139),(x-1.452+.234*j,.164,z-.261+.18*cos(j),.005)],
                [blood,verm,auburn][j],bronze if j==0 else blood,(.24,1.,.031))
    stripe([(-.841,.313,2.989,.037),(-1.312,.251,2.991,.044),(-1.637,.039,3.079,.026),
            (-2.037,.077,2.797,.011)],gold)
    piece('flag',(-.786,.289,2.783))
    body([(-.229,2.153,.192,.217),(.009,2.213,.394,.393),(.253,2.219,.392,.368),
          (.469,2.174,.312,.261),(.673,2.094,.211,.141),(.904,2.092,.131,.113)],
         lambda i,j:coat2 if i<6 else bone,12)
    oval((.897,.0,2.157),(.099,.146,.072),ink)
    for s in sides:
        brow_eye((.501,.266*s,2.242),.122,s)
        repeat_leg(s,[(.618,.157,2.251,.044),(.482,.283,2.391,.088),(.234,.393,2.446,.108),
                      (-.096,.457,2.393,.063),(-.316,.567,2.489,.003)],mist)
        repeat_leg(s,[(.837,.11,2.073,.018),(.641,.191,2.029,.038),(.397,.321,2.061,.024)],ink)
        spike((.718,.168*s,2.063),(.611,.232*s,1.868),.064,ivory)
        repeat_leg(s,[(.074,.189,2.386,.145),(-.034,.309,2.63,.119),
                      (-.167,.414,2.852,.038),(-.264,.432,2.971,.003)],jet,n=10)
        pennon([(.121,.254*s,2.531,.069),(.039,.316*s,2.71,.063),(-.176,.402*s,2.914,.008)],
               blood,verm,(1.,.21*s,.0))
        for k in range(3):
            z=2.31-k*.117
            repeat_leg(s,[(.316,.233,z,.076),(.231,.346,z-.056,.096),(.02,.429,z-.123,.073),
                          (-.27,.596,z-.219,.003)],ivory if k%2 else stone,n=7)
        ring((.013,.421*s,2.303),.081,.107,.019,gold,'xz')
    stroke([(.6,.0,2.343,.044),(.338,.0,2.503,.107),(.153,0,2.618,.131),(-.188,.0,2.712,.009)],brass)
    spike((.216,.0,2.539),(.072,.0,2.944),.099,verm)
    piece('head',(.123,.0,1.93))
    for s in sides:
        repeat_leg(s,[(.031,.241,1.011,.198),(.213,.329,.631,.166),(-.043,.344,.344,.106),
                      (-.079,.352,.219,.111),(.081,.396,.106,.099)],lambda i,j:slate if j<4 else jet)
        oval((.191,.388*s,.114),(.211,.151,.117),coat)
        for k in range(3):
            spike((.288,(.319+.078*k)*s,.103),(.482,(.288+.113*k)*s,.054),.048,bone)
        ring((-.027,.363*s,.33),.144,.138,.031,brass)
        piece('foot'+str(s),(.0,.26*s,1.034))
    # Horn flares from the hand to a metal-rimmed bell.
    stroke([(.059,.428,1.722,.206),(-.009,.731,1.463,.211),(.227,.814,1.286,.169),
            (.514,.719,1.364,.137),(.726,.539,1.558,.122)],slate,n=10)
    oval((.719,.541,1.558),.152,coat)
    stroke([(.756,.168,1.901,.038),(.811,.326,1.786,.066),(.773,.566,1.617,.106),
            (.713,.828,1.589,.144),(.592,1.068,1.698,.184),(.441,1.229,1.977,.239)],
            lambda i,j:bone if j<8 else brass,n=11)
    ring((.429,1.241,1.997),.259,.233,.039,gold)
    oval((.441,1.254,2.017),(.184,.175,.034),jet)
    tassel((.611,.956,1.539),1.236)
    piece('horn',(.056,.439,1.717))
    stroke([(.079,-.406,1.726,.189),(.103,-.656,1.427,.198),(.284,-.759,1.296,.177),
            (.501,-.759,1.249,.14),(.783,-.677,1.347,.114)],slate,n=10)
    for x in [.418,.554]:
        ring((x,-.753,1.273),.17,.166,.041,brass,'yz')
    oval((.788,-.667,1.359),.152,coat)
    piece('arm',(.087,-.41,1.696))
    origin=V((.788,-.667,1.359))
    axis=V((.861,-.041,.539)).normalized()
    across=V((-.539,0,.861)).normalized()
    def pole(length):return origin+length*axis
    stroke([(*pole(-1.731),.044),(*pole(-.337),.053),(*pole(.873),.041),(*pole(1.224),.064)],bronze)
    spike(pole(-1.593),pole(-1.896),.084,stone)
    for j in range(4):oval(pole(.918+.074*j),.084,slate if j%2 else gold)
    for s in sides:
        pennon([(*pole(1.116),.018),(*(pole(1.349)+across*s*.102),.133),
               (*(pole(1.598)+across*s*.116),.09),(*pole(2.067),.003)],ice,frost,(.12,-1.,.07))
        stripe([(*pole(1.27),.039),(*(pole(1.191)+across*s*.228),.044),
                (*(pole(1.386)+across*s*.325),.022),(*(pole(1.483)+across*s*.288),.004)],gold)
    stroke([(*pole(1.143),.048),(*pole(2.109),.003)],bone)
    tassel(pole(1.109),1.399)
    piece('spear',origin,'arm')
