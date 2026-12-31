"""49–54 精英，入口见 yao_build.py。用 captains 生成 art/captains.blend。
刀、雷叉、双拳和袖口均以手中握点为轴，随手臂运动。
"""

def plum(p,r,normal=(1.,.0,.0)):
    up=V(normal).normalized()
    a=up.orthogonal().normalized()
    b=up.cross(a)
    for j in range(5):
        loc=V(p)+r*.592*(cos(j*tau/5)*a+sin(j*tau/5)*b)
        oval(loc,.436*r,verm if j%2 else ruby,6,4)
    oval(V(p)+up*.256*r,.341*r,sun,6,4)

def fan_cutter(s):
    # Through-tang grip, ferrules on both ends and an oval fire-steel guard.
    h=V((.493,.714*s,1.043))
    axis=V((.914,.401*s,.076)).normalized()
    side=V((-.401*s,.914,0))
    stroke([(*tuple(h-axis*.433),.047),(*tuple(h-axis*.39),.062),
            (*tuple(h+axis*.218),.075)],ink,n=9)
    for j in [-.415,-.376,-.261,.153,.228]:
        q=h+j*axis
        stroke([(*tuple(q),.082),(*tuple(q+axis*.037),.071)],gold,n=8,res=1)
    oval(h-axis*.423,.093,ruby,9,5)
    guard=h+axis*.211
    oval(guard,(.071,.143,.216),bronze,12,7,Matrix.Rotation(s*.412,3,'Z'))
    oval(guard+axis*.041,(.067,.113,.171),gold,11,6,Matrix.Rotation(s*.412,3,'Z'))
    # Inner bevel follows the blade's curve; a sliver of blue iron on
    # the far side preserves its cutting edge in the reverse view.
    spine=[(.716,.819*s,1.052,.083),(.91,.899*s,1.072,.114),
           (1.183,1.033*s,1.157,.148),(1.462,1.214*s,1.36,.183),
           (1.598,1.295*s,1.597,.136),(1.662,1.324*s,1.937,.006)]
    facet(spine,side,[slate,deep_glaze,ice,ivory] if s==1 else [ivory,ice,deep_glaze,slate],.283)
    edge=[(.764,.826*s,.976,.021),(.953,.919*s,.963,.035),
          (1.244,1.07*s,1.027,.047),(1.591,1.268*s,1.234,.054),
          (1.735,1.345*s,1.579,.037),(1.662,1.324*s,1.937,.004)]
    stroke(edge,moon,n=6,res=3)
    stroke([(.815,.892*s,1.078,.016),(1.156,1.084*s,1.167,.026),
            (1.473,1.263*s,1.383,.023),(1.611,1.344*s,1.717,.003)],ink,n=5)
    piece('blade%d'%s,h,'arm%d'%s)

def model_49():
    # An empty lamellar coat, a pierced swallow mask and a flowering hat pin.
    skirt([(-.08,0,.653,.426,.439),(-.036,0,.981,.323,.291),(-.095,0,1.253,.374,.402),
           (-.1,0,1.423,.317,.391),(-.086,0,1.576,.194,.175)],
          lambda i,j:coat if i%6 else silk,20)
    for s in sides:
        stroke([(-.161,.068*s,1.593),(.054,.233*s,1.44),(.284,.183*s,1.205),(.236,-.227*s,.924)],ash,.06)
        for j in range(3):
            z=1.254-.11*j
            x=.216-.016*j
            stroke([(x-.011,.063*s,z,.056),(x,.21*s,z+.011,.054),(.019,.321*s,z+.064,.051)],
                   slate,n=7,res=2)
            oval((x+.042,.147*s,z+.021),.031,gold,7,4)
        for j in range(4):
            a=j*1.031
            ca=cos(a);sa=sin(a)
            tracing([(-.063+.253*ca,.247*sa*s,.923,.176),(-.093+.437*ca,.383*sa*s,.661,.192),
                     (-.304+.538*ca,.513*sa*s,.416,.163),(-.457+.599*ca,.513*sa*s,.337,.048)],
                    coat if j%2 else slate,jet,(ca,sa*s,.13),.026)
    for z in [.882,.95]:fillet((-.073,.0,z),.362,.341,.06,blood)
    oval((.292,.0,.916),(.073,.123,.116),brass)
    plum((.354,0,.913),.103)
    piece('core',(-.072,0,.974))
    for s in sides:
        sandal(s,(-.12,.237*s,.741),(.03,.379*s,.475),(-.109,.431*s,.199),.189,slate)
    # Kasa and mask. Lower beak, cheeks and dark mask are built around
    # the same head pivot so the eyes stay under the brim while bending.
    oval((-.036,0,1.662),(.304,.325,.335),ink)
    for s in sides:
        eye_cut((.229,.19*s,1.667),.127,s,.72)
        pennon([(.296,.076*s,1.581,.032),(.242,.23*s,1.513,.134),
                (-.074,.369*s,1.621,.129),(-.387,.425*s,1.689,.007)],
               chalk,ice,(.799,s,.379))
        stroke([(.314,.039*s,1.739,.031),(.223,.224*s,1.759,.059),
                (-.013,.338*s,1.797,.057),(-.295,.443*s,1.791,.006)],frost,n=7)
        stroke([(.262,.217*s,1.509),(.154,.322*s,1.606),(-.031,.387*s,1.637)],ruby,.031)
    facet([(.206,0,1.666,.101),(.381,0,1.584,.092),(.484,0,1.491,.052),(.481,0,1.421,.004)],
          (0,0,1),[sun,ash,brass,gold],.761)
    hat_start=len(vs)
    skirt([(-.094,0,1.781,.793,.784),(-.101,0,1.866,.761,.751),
           (-.14,0,2.028,.351,.346),(-.163,0,2.146,.105,.096)],
          lambda k,j:jet if j==0 else slate if k%2 else coat,22)
    fillet((-.094,0,1.824),.783,.78,.037,ochre,n=26)
    fillet((-.092,0,1.776),.81,.803,.024,ruby,n=26)
    fillet((-.148,0,2.079),.259,.254,.061,blood)
    for j in range(10):
        a=tau*j/10.
        stroke([(-.15+.211*cos(a),.218*sin(a),2.082,.031),
                (-.11+.742*cos(a),.754*sin(a),1.864,.021)],slate,n=5,res=1)
    for s in sides:
        stroke([(-.079,.0,2.106,.053),(-.231,.306*s,2.11,.042),
                (-.372,.502*s,2.074,.031),(-.624,.669*s,2.167,.014)],bronze,n=6)
        plum((-.229,.294*s,2.13),.117,normal=(.56,s,.84))
        plum((-.529,.621*s,2.129),.078,normal=(.491,s,.919))
    for i in range(hat_start,len(vs)):
        pos=V(vs[i])
        pos.z+=.079+.328*(pos.x+.094)
        vs[i]=pos
    piece('head',(-.082,0,1.478))
    for s in sides:
        tracing([(-.226,.108*s,1.459,.075),(-.598,.269*s,1.367,.139),(-.816,.312*s,1.259,.093),
                 (-1.126,.293*s,1.517,.117),(-1.444,.482*s,1.581,.021)],
                ruby if s==1 else blood,ember,(.0,s,.417),.017)
    piece('tail',(-.226,0,1.459))
    for s in sides:
        stroke([(-.106,.324*s,1.347,.173),(-.052,.564*s,1.129,.192),
                (.213,.676*s,1.013,.165),(.366,.702*s,1.026,.117)],coat,n=11,res=3)
        for j in range(3):
            x=-.109+.023*j
            y=(.412+.078*j)*s
            z=1.414-.118*j
            oval((x,y,z),(.263,.179,.136),slate if j%2 else coat)
            stroke([(x+.187,y,z+.054),(x+.079,y+.144*s,z+.042),(x-.176,y+.101*s,z+.016)],
                   bronze if j==0 else ash,.033)
        for x in [.18,.311]:
            fillet((x,.678*s,1.02),.168,.173,.037,bronze,'yz',n=14)
        oval((.458,.707*s,1.042),(.166,.113,.129),jet)
        for j in range(3):
            oval((.417+.061*j,.766*s,1.074),(.041,.068,.071),mist,7,4)
        piece('arm%d'%s,(-.11,.312*s,1.362))
        fan_cutter(s)

def model_50():
    # Long iron-grey arms wrap around the storm. The palms have four
    # hooked fingers and an opposed thumb. Two brass wind rings meet
    # on the back of each wrist, leaving the knuckles free to strike.
    body([(-.701,.833,.219,.178),(-.489,.861,.339,.347),
          (-.231,.842,.408,.386),(.036,1.011,.576,.527),
          (.311,1.141,.728,.641),(.541,1.153,.563,.453)],
         lambda i,j:slate if i<7 else mist if j>2 else jet,16)
    oval((.41,0,.841),(.287,.347,.332),stone,13,8)
    for s in sides:
        for j in range(5):
            x=.344-.11*j
            y=(.611-.057*j)*s
            z=1.49-.087*j
            pennon([(x,y*.84,z,.096),(x-.167,y,z-.021,.193),
                    (x-.338,y+.038*s,z-.131,.136),(x-.643,y+.073*s,z-.302,.012)],
                   ice if j<2 else slate,mist,(.147,s,.21))
        for j in range(4):
            x=.523-.09*j
            z=1.576+.036*j
            stroke([(x,.127*s,z-.146,.158),(x-.209,.166*s,z,.121),
                    (x-.462,.211*s,z-.036,.068),(x-.661,.226*s,z+.011,.006)],ice if j%2 else mist,n=7)
        for j in range(7):
            a=pi*j/14.
            pearl_pos=(.723-.43*sin(a),.675*s*sin(a),.913+.469*sin(a))
            oval(pearl_pos,.103,bronze if j%2 else jade,9,5)
    for z,col in [(.641,gold),(.711,ink),(.771,blood)]:
        fillet((-.171,0,z),.408,.384,.057,col,n=16)
    piece('core',(-.021,0,.951))
    for s in sides:
        stroke([(-.349,.199*s,.764,.209),(-.212,.42*s,.509,.203),
                (-.623,.51*s,.26,.139),(-.421,.51*s,.137,.104)],coat,n=10,res=3)
        oval((-.358,.503*s,.136),(.263,.172,.123),mist,11,6)
        for j in range(4):
            offset=(-1.47+j)*.074
            oval((-.177+.092*cos(j*.97-1.5),.493*s+offset,.086),(.174,.052,.073),slate,7,4)
        fillet((-.511,.509*s,.201),.153,.149,.038,gold,n=13)
        piece('foot%d'%s,(-.372,.219*s,.807))
    oval((.647,0,1.456),(.439,.456,.464),slate,17,9)
    oval((.87,0,1.438),(.283,.327,.337),tea,14,9)
    for s in sides:
        oval((.511,.437*s,1.538),(.14,.118,.163),ochre,9,6)
        oval((.588,.497*s,1.533),(.068,.073,.098),wine,8,5)
        fillet((.553,.519*s,1.383),.084,.139,.027,gold,'xz',n=11)
        eye_cut((1.077,.167*s,1.481),.105,s,.661)
        stroke([(1.19,.023*s,1.522,.029),(1.071,.176*s,1.59,.084),
                (.83,.367*s,1.669,.102),(.57,.477*s,1.776,.022)],ivory,n=8)
        for j in range(4):
            z=1.597-.107*j
            pennon([(.892,.233*s,z,.073),(.717,.417*s,z+.026,.133),
                    (.423,.491*s,z-.073,.136),(.143,.552*s,z-.237,.013)],
                   frost,ice,(.664,s,.147))
        pennon([(.926,.154*s,1.662,.082),(.861,.269*s,1.846,.146),
                (.719,.34*s,1.951,.096),(.457,.391*s,2.017,.007)],ivory,stone,(1,s,0))
        spike((1.062,.147*s,1.169),(1.226,.159*s,1.359),.058,sun)
    oval((1.09,0,1.317),(.174,.217,.139),bronze)
    oval((1.199,0,1.368),(.097,.139,.071),ink)
    oval((1.094,0,1.139),(.141,.231,.12),umber)
    fillet((.69,0,1.718),.423,.466,.036,gold)
    oval((1.072,0,1.73),.092,ruby,9,6)
    piece('head',(.399,0,1.339))
    for s in sides:
        p=(.274,.51*s,1.269)
        elbow=(.114,.96*s,.88)
        wrist=(.718,1.159*s,.472)
        stroke([(*p,.327),(.311,.812*s,1.188,.303),(*elbow,.217),
                (.374,1.061*s,.671,.279),(*wrist,.18)],slate,n=12,res=3)
        oval((.299,.744*s,1.166),(.317,.308,.364),mist,12,7)
        for j in range(4):
            x=.467-.138*j
            z=1.3-.093*j
            pennon([(x,.648*s,z+.171,.062),(x-.063,.837*s,z+.098,.136),
                    (x-.233,1.087*s,z,.189),(x-.489,1.249*s,z-.176,.012)],
                   ice if j<2 else slate,mist,(.313,s,.426))
        q=(.514,1.114*s,.613)
        fillet(q,.272,.29,.073,gold,'yz',n=18)
        fillet((.634,1.143*s,.538),.271,.276,.063,jade,'yz',n=18)
        fillet((.763,1.204*s,.504),.256,.272,.061,bronze,'yz',n=18)
        for j in range(5):
            a=tau*j/5.
            oval((.643,(1.126+.253*cos(a))*s,.534+.241*sin(a)),.062,sun,7,4)
        piece('arm%d'%s,p)
        oval((.839,1.16*s,.393),(.261,.23,.223),slate,13,7)
        for j in range(4):
            y=(1.16+.104*(j-1.5))*s
            x=1.011+.116*cos(j*.947-1.39)
            stroke([(.889,y,.386,.079),(x,y,.319,.087),(x+.067,y,.152,.066),
                    (x+.019,y,.053,.057)],mist,n=7,res=2)
            oval((x+.01,y,.065),(.087,.061,.056),ash,7,4)
        stroke([(.827,.992*s,.411,.096),(.984,.88*s,.361,.089),
                (1.063,.907*s,.279,.052)],mist,n=7)
        piece('hand%d'%s,wrist,'arm%d'%s)
    stroke([(-.491,0,.843,.113),(-.876,.017,.877,.124),(-1.291,.021,1.32,.106),
            (-1.212,.0,1.789,.083),(-.89,0,1.897,.073),(-.821,0,1.661,.067),
            (-.973,0,1.603,.026)],mist,n=9,res=3)
    for z in [1.31,1.42]:fillet((-1.277,0,z),.119,.112,.027,bronze,n=12)
    piece('tail',(-.489,.0,.857))

def model_51():
    # The soot-black saddle takes the weight of a small pot furnace.
    # A break in the fore guard gives the tusks room to sweep upward.
    body([(-1.336,.937,.257,.218),(-1.134,.908,.536,.449),
          (-.717,.937,.648,.573),(-.056,.998,.734,.617),
          (.434,1.059,.766,.682),(.848,1.076,.617,.602),(1.104,.973,.443,.408)],
         lambda i,j:slate if i<6 else coat,16)
    for s in sides:
        for j in range(5):
            x=.747-.358*j
            y=(.714-.044*j)*s
            z=1.332-.083*j
            for step in range(2):
                d=.263*step
                facet([(x-.143,y*.546,z+.193-d,.191),(x-.117,y*.899,z+.011-d,.257),
                       (x-.221,y+.077*s,z-.134-d,.184),(x-.391,y+.073*s,z-.268-d,.014)],
                      (.281,s,.12),[slate,jet,ink,ochre if step or j==0 else mist],.691)
            oval((x-.146,y+.067*s,z-.139),.064,bronze,7,4)
        stroke([(.134,.592*s,1.603,.111),(.037,.793*s,1.271,.113),
                (.03,.791*s,.948,.098),(.171,.629*s,.581,.094)],blood,n=8)
        stroke([(-.793,.516*s,1.482,.091),(-.933,.648*s,1.172,.094),
                (-1.014,.594*s,.912,.086),(-.927,.421*s,.531,.084)],ochre,n=8)
    oval((-.349,0,1.499),(.904,.623,.19),jet,14,7)
    for x in [-.317,-.453]:
        fillet((x,0,1.499),.621,.606,.084,bronze,n=18)
    piece('core',(-.064,.0,1.061))
    for f in sides:
        x=.534 if f==1 else -.879
        for s in sides:
            y=.497*s
            a=x+.074*f
            for z,col in [(.334,bronze),(.447,jet)]:
                fillet((a,y,z),.211,.192,.051,col,n=12)
            animal_leg(f,s,(x,y,1.076),(x-.096*f,y,.643),(a,y,.241),
                       .324 if f==1 else .292,coat,ink,True)
    body([(.68,1.128,.348,.391),(.991,1.193,.649,.593),(1.261,1.141,.623,.483),
          (1.536,.973,.491,.328),(1.756,.826,.392,.26),(1.892,.813,.301,.162)],
         lambda i,j:coat if i<5 else jet if j!=4 else ash,17)
    for j in range(4):
        x=1.267-.179*j
        z=1.512+.044*j
        facet([(x,.0,z,.161),(x-.106,.0,z+.197,.239),
               (x-.311,.0,z+.342,.128),(x-.526,.0,z+.368,.009)],
              (0,0,1),[blood,ink,jet,verm],.668)
    for s in sides:
        eye_cut((1.491,.488*s,1.112),.134,s,1.063)
        stroke([(1.616,.307*s,1.246,.041),(1.419,.523*s,1.326,.099),
                (1.194,.661*s,1.354,.117),(.843,.831*s,1.542,.009)],bronze,n=8)
        facet([(1.172,.382*s,1.359,.071),(1.072,.628*s,1.52,.205),
               (.864,.792*s,1.702,.15),(.676,.99*s,1.821,.011)],
              (1,s,.418),[slate,blood,ink,jet],.432)
        for j in range(3):
            z=1.228-.131*j
            pennon([(1.322,.494*s,z,.076),(1.158,.673*s,z,.153),
                    (.923,.857*s,z-.064,.174),(.579,1.012*s,z-.211,.013)],
                   coat if j else slate,ink,(.28,s,.142))
        # Broad, worn tusks with crimped root guards and secondary teeth.
        stroke([(1.469,.321*s,.699,.116),(1.71,.512*s,.643,.147),
                (1.988,.656*s,.754,.112),(2.118,.78*s,.992,.078),
                (2.154,.799*s,1.293,.011)],
               lambda i,j:parchment if i>4 else frost,n=10,res=3)
        stroke([(1.607,.428*s,.66,.153),(1.715,.515*s,.649,.169)],brass,n=9,res=1)
        spike((1.552,.411*s,.718),(1.621,.661*s,.969),.094,ivory)
    oval((1.929,.0,.819),(.147,.362,.231),slate,14,8)
    for s in sides:oval((2.036,.157*s,.841),(.066,.079,.09),ink,9,5)
    fillet((1.989,.0,.644),.174,.177,.043,gold,'yz',n=15)
    piece('head',(.776,.0,1.114))
    stroke([(-1.116,.0,.961,.089),(-1.421,.0,1.177,.056),
            (-1.544,.0,1.036,.039),(-1.418,.0,.991,.041),(-1.623,.0,1.258,.051)],
           coat,n=7,res=3)
    facet([(-1.511,.0,1.159,.076),(-1.652,.0,1.317,.106),
           (-1.736,.0,1.563,.011)],(0,1,0),[verm,blood,jet,ruby])
    piece('tail',(-1.142,0,.991))
    base=-.391
    skirt([(base,0,1.471,.458,.477),(base,0,1.689,.605,.597),
           (base,0,2.136,.576,.568),(base,0,2.263,.465,.457),
           (base,0,2.297,.377,.373)],jet,18)
    for z,r,w,c in [(1.603,.549,.049,bronze),(1.72,.604,.061,ash),
                    (2.107,.574,.059,ochre),(2.246,.517,.047,bronze),(2.324,.48,.073,mist)]:
        fillet((base,.0,z),r,r,w,c,n=18)
    for j in range(12):
        a=tau*j/12.
        x=cos(a);y=sin(a)
        stroke([(base+.59*x,.59*y,1.807,.037),(base+.59*x,.59*y,1.923,.078),
                (base+.579*x,.579*y,2.041,.041)],verm if j%2 else ember,n=6)
        oval((base+.571*x,.574*y,2.168),.061,bronze,7,5)
    oval((base,.0,2.32),(.398,.39,.089),ruby,14,7)
    for j in range(5):
        a=tau*j/5.
        stream_of_fire((base+.213*cos(a),.214*sin(a),2.261),-1,.822+.318*cos(a))
    stream_of_fire((base,0,2.32),-1,1.721)
    piece('kiln',(base,.0,1.504))

def model_52():
    # A living jelly bell. Two supporting arms trail below a fine ribbed
    # canopy; three longer lashes end in the same drop shapes as its spell.
    skirt([(.0,0,1.118,.329,.337),(.0,0,1.339,.519,.519),
           (.0,0,1.521,.591,.584),(.0,0,1.679,.436,.438)],
          lambda i,j:pine if j==0 else ink,18)
    fillet((0,0,1.213),.423,.426,.064,bronze)
    for j in range(8):
        a=tau*j/8.
        x=cos(a);y=sin(a)
        oval((x*.489,y*.489,1.326),.096,moon,8,4)
        pennon([(.372*x,.372*y,1.329,.066),(.433*x,.454*y,1.012,.113),
                (.543*x,.535*y,.811,.056),(.371*x,.37*y,.613,.013)],
               ice,glaze,(x,y,.22))
    piece('core',(.0,.0,1.331))
    # The upper hood has eight radial ribs and a billowing, lobed rim.
    hood=[(1.451,.916),(1.534,.981),(1.687,.974),(1.999,.819),
          (2.209,.576),(2.319,.373),(2.361,.138),(2.375,.019)]
    def dome(a,i):
        z,r=hood[i]
        t=cos(a*8.)
        d=r*(1.+.03*t)
        z+=max(.0,.095-.027*i)*t
        return (d*cos(a),d*sin(a),z)
    rows=[[dome(tau*j/32.,i) for j in range(32)] for i in range(len(hood))]
    sweep(rows,lambda j,i:pine if i==0 else verdigris if (j//4)%2==0 else deep_glaze)
    for j in range(8):
        a=tau*j/8.
        x=cos(a);y=sin(a)
        stroke([(*dome(a,i),.048 if i<=1 else .032) for i in range(8)],ice,n=6)
        a+=tau/16.
        x=cos(a);y=sin(a)
        oval((.918*x,.922*y,1.808),(.087,.091,.146),moon,9,5)
        facet([(.941*x,.942*y,1.514,.135),(.984*x,.968*y,1.357,.132),
               (1.061*x,1.059*y,1.126,.008)],(x,y,.096),[ivory,slate,pine,glaze],.278)
    for i,c in [(0,gold),(1,glaze)]:
        stroke([(*dome(tau*j/32.,i),.048 if i==0 else .03) for j in range(33)],c,n=6,res=1)
    fillet((0,0,2.329),.368,.363,.059,ochre)
    oval((0,0,2.392),(.279,.281,.181),pearl,13,8)
    for j in range(5):
        a=tau*j/5.
        x=cos(a);y=sin(a)
        facet([(.126*x,.126*y,2.264,.089),(.316*x,.322*y,2.389,.134),
               (.297*x,.31*y,2.622,.013)],(x,y,.172),[glaze,deep_glaze,ink,ice])
    piece('hood',(0,0,1.519))
    for s in sides:
        for j in range(3):
            x=.24-.279*j
            y=.394+.139*j
            z=.017+.067*j
            path=[(x,.391*s,1.388,.121),(x+.141,(y+.141)*s,1.029,.106),
                  (x-.124,(y+.181)*s,.776,.079),
                  (x-.093,(y-.11)*s,.333,.063),
                  (x-.281,(y-.173)*s,z+.083,.054),
                  (x-.592,(y-.126)*s,z+.018,.024)]
            stroke(path,ice if j==1 else mist,n=8,res=3)
            oval((x-.594,(y-.126)*s,z+.024),(.084,.048,.041),moon,7,5)
        piece('arm%d'%s,(0,.362*s,1.331))
        thread=[(.059,.613*s,1.55,.073),(.181,.926*s,1.232,.077),
                (.463,1.069*s,.977,.056),(.529,.857*s,.611,.041),
                (.398,.821*s,.404,.033)]
        stroke(thread,glaze,n=8,res=4)
        oval((.404,.821*s,.381),.128,moon,10,6)
        facet([(.355,.816*s,.491,.042),(.397,.821*s,.342,.134),
               (.396,.821*s,.141,.007)],(1,s,.134),[pearl,glaze,pine,deep_glaze],.847)
        tracing([(.038,.642*s,1.461,.171),(-.11,.853*s,1.163,.243),
                 (-.191,1.046*s,.756,.216),(.071,.991*s,.537,.137),
                 (.073,1.274*s,.369,.121),(-.089,1.341*s,.244,.016)],
                verdigris,pearl,(.167,s,.31),.037)
        piece('veil%d'%s,(.0,.51*s,1.43))
    stroke([(.17,.0,1.332,.067),(.323,.0,1.026,.045),(.404,.0,.86,.073)],bronze,n=8)
    oval((.429,.0,.683),(.246,.244,.273),glaze,12,7)
    fillet((.418,.0,.706),.247,.243,.044,gold)
    facet([(.439,.0,.811,.116),(.447,.0,.494,.203),(.455,.0,.182,.005)],
          (1,0,0),[moon,deep_glaze,glaze,frost],.672)
    piece('bell',(.147,.0,1.248))

def thunder_fork(s):
    # A fork grips the hand at an oblique angle, centre tine projecting
    # forward, with two curved outer tines on the same forging.
    grip=V((.421,.803*s,1.028))
    axis=V((.447,.346*s,.84)).normalized()
    lateral=V((.182,.892*s,-.471)).normalized()
    def shaft(t,d=0.):
        return tuple(grip+axis*t+lateral*d)
    stroke([(*shaft(-.849),.059),(*shaft(-.703),.062),
            (*shaft(.746),.071),(*shaft(1.023),.042)],ink,n=10,res=1)
    for j in [-.861,-.639,-.192,.194,.677,.811]:
        stroke([(*shaft(j-.043),.091),(*shaft(j+.048),.094)],bronze,n=9,res=1)
    spike(shaft(-.853),shaft(-1.141),.101,ice)
    for k in sides:
        facet([(*shaft(.787,.0),.097),(*shaft(.887,.216*k),.091),
               (*shaft(1.181,.327*k),.071),(*shaft(1.481,.286*k),.013)],
              (.217,-s,.673),[glaze,slate,ochre,moon],.783)
    facet([(*shaft(.782),.093),(*shaft(1.097),.154),(*shaft(1.37),.092),
           (*shaft(1.777),.008)],(0,s,.485),[moon,slate,deep_glaze,ice],.579)
    oval(shaft(.867),.133,gold,9,6)
    oval(shaft(.926),.097,glaze,9,5)
    piece('blade%d'%s,grip,'arm%d'%s)

def model_53():
    # Crouched temple yaksha, scarlet lightning woven into the high sash.
    # A cloth storm-banner on the spine lags behind an overhead strike.
    skirt([(-.117,0,.693,.293,.391),(-.083,0,.876,.299,.379),
           (-.027,0,1.126,.267,.311),(.041,0,1.364,.339,.471),
           (.012,0,1.531,.33,.518),(-.011,.0,1.688,.221,.221)],
          lambda i,j:deep_glaze if i%4 else ice,16)
    oval((.283,0,1.351),(.181,.373,.266),slate,12,7)
    for s in sides:
        for j in range(3):
            z=1.566-.14*j
            stroke([(.431,.0,z-.126,.027),(.393,.211*s,z-.036,.048),
                    (.264,.433*s,z,.062),(.076,.491*s,z+.029,.074)],bronze if j==0 else mist,n=7)
        for j in range(4):
            x=.149-.136*j
            y=.249+.114*sin(.976*j)
            tracing([(x,y*s,.98,.146),(x-.012,(y+.049)*s,.789,.129),
                     (x-.153,(y+.131)*s,.634,.119),(x-.324,(y+.142)*s,.491+.016*j,.081)],
                    jet,bronze,(0,s,.41),.024)
        spike((-.091,.149*s,1.512),(-.533,.439*s,2.031),.096,bronze)
        # Opposite folds on the two panels keep the sash readable overhead.
        tracing([(-.246,.082*s,.987,.061),(-.522,.271*s,.883,.149),
                 (-.74,.446*s,.703,.134),(-1.046,.482*s,.724,.151),
                 (-1.318,.493*s,.871,.025)],ruby,wine,(0,s,.392),.033)
    for z,col in [(.931,blood),(1.007,ruby),(1.077,ochre)]:
        fillet((-.066,0,z),.313,.362,.068,col)
    oval((.277,0,.977),(.101,.141,.132),gold)
    oval((.356,0,.991),.077,glaze)
    piece('core',(.0,0,1.033))
    for s in sides:
        sandal(s,(-.029,.212*s,.826),(.219,.431*s,.571),(-.134,.439*s,.227),.226,coat)
        p=(.037,.417*s,1.422)
        stroke([(*p,.209),(-.128,.679*s,1.126,.219),(.041,.776*s,.97,.167),
                (.341,.817*s,1.032,.142)],blue,n=11)
        for j in range(3):
            center=(-.036-j*.033,(.509+j*.054)*s,1.522-j*.112)
            oval(center,(.321,.286,.132),coat if j%2==0 else slate,10,6)
            fillet(center,.321,.281,.036,brass,n=12)
        for j in range(3):
            spike((-.011-.123*j,.541*s,1.547),(-.194-.194*j,(.876+.072*j)*s,1.887-.071*j),.102,moon)
        for x in [.139,.293]:
            fillet((x,.808*s,1.007),.18,.168,.055,bronze,'yz',n=13)
        oval((.427,.819*s,1.041),(.171,.14,.151),ink)
        for j in range(4):
            oval((.354+j*.053,(.898+.037*sin(j*.87))*s,.979+.064*j),
                  (.071,.056,.061),mist,8,4)
        piece('arm%d'%s,p)
        thunder_fork(s)
    oval((.141,0,1.852),(.367,.397,.396),slate,14,9)
    oval((.309,0,1.687),(.19,.281,.201),ink,12,6)
    oval((.322,0,1.601),(.164,.241,.107),deep_glaze,11,6)
    for s in sides:
        eye_cut((.437,.178*s,1.837),.118,s,.817)
        stroke([(.504,.0,1.906,.036),(.397,.159*s,1.979,.093),
                (.193,.321*s,2.028,.106),(.0,.469*s,2.161,.019)],ivory,n=8)
        pennon([(.434,.096*s,1.796,.061),(.344,.243*s,1.683,.104),
                (.144,.384*s,1.663,.092),(-.093,.594*s,1.764,.009)],
               mist,glaze,(1,s,.417))
        spike((.42,.181*s,1.613),(.563,.228*s,1.831),.074,ivory)
        stroke([(.149,.226*s,2.038,.13),(.06,.337*s,2.227,.101),
                (-.031,.386*s,2.461,.066),(.119,.417*s,2.644,.004)],
               lambda i,j:bronze if j<2 else ivory,n=9,res=2)
        for j in range(4):
            z=2.191-.136*j
            facet([(.039,.163*s,z-.144,.076),(-.196,.312*s,z,.198),
                   (-.464,.338*s,z+.083,.126),(-.664,.47*s,z+.214,.007)],
                  (.221,s,.252),[ink,jet,blue,slate])
    spike((.441,.0,1.936),(.563,.0,1.756),.094,mist)
    piece('head',(.101,0,1.567))
    stroke([(-.194,0,1.207,.074),(-.397,.0,1.507,.091),(-.607,0,2.321,.069),
            (-.729,0,2.784,.051)],ash,n=8,res=1)
    spike((-.698,.0,2.658),(-.806,0,2.999),.1,gold)
    for j in range(2):
        z=2.548-.412*j
        tracing([(-.639,.0,z,.239),(-1.003,.0,z+.027,.224),
                 (-1.227,.059,z-.051,.213),(-1.498,.162,z+.029,.166),
                 (-1.897+.13*j,.119,z-.117,.018)],
                ruby if j==0 else wine,bronze,(0,1,0),.023)
        stroke([(-.751,.026,z+.139,.016),(-1.076,.081,z-.058,.036),
                (-1.164,.089,z+.056,.033),(-1.473,.21,z-.04,.011)],sun,n=5,res=1)
    piece('tail',(-.216,0,1.323))

def model_54():
    # The puppet's shoulders carry a bronze yoke. A fixed axle passes
    # through the chest. Its hands steady the rim as the glass rotates.
    skirt([(-.18,0,.243,.394,.422),(-.112,0,.469,.352,.399),(-.061,0,.854,.265,.297),
           (-.073,0,1.167,.223,.306),(-.066,0,1.316,.264,.433),(-.073,0,1.529,.178,.202)],
          lambda i,j:pine if j<2 else jet if i%2 else slate,16)
    for s in sides:
        for j in range(4):
            a=.284+j*.81
            x,y=cos(a),sin(a)*s
            tracing([(-.106+.194*x,.211*y,1.119,.129),(-.162+.317*x,.381*y,.673,.143),
                     (-.341+.42*x,.473*y,.417,.166),(-.512+.541*x,.579*y,.233,.142),
                     (-.729+.627*x,.577*y,.068+.117*(j%2),.011)],
                    ink if j%2 else deep_glaze,bronze if j%2 else pine,(x,y,.128),.021)
        # The ribbon tails are tucked through a slot in the beam.
        for j in range(2):
            x=-.097-.143*j
            tracing([(x,.136*s,1.587,.076),(x-.221,.347*s,1.281,.112),
                     (x-.469,.481*s,1.309,.108),(x-.669,.802*s,1.219,.099),
                     (x-.882,.877*s,1.431-.214*j,.011)],
                    ruby if j==0 else parchment,wine,(0,s,.412),.017)
        stroke([(-.069,.187*s,1.316,.071),(.109,.48*s,1.264,.078),
                (.313,.623*s,1.067,.068),(.552,.661*s,1.009,.049)],brass,n=8)
        oval((-.041,.438*s,1.347),.169,umber,10,5)
    stroke([(-.2,.0,1.083,.129),(.179,.0,1.077,.182),(.566,.0,1.081,.242)],bronze,n=11)
    fillet((-.103,.0,1.537),.232,.252,.066,ruby)
    piece('core',(-.046,.0,.991))
    for s in sides:
        sandal(s,(-.081,.136*s,.571),(.143,.239*s,.335),(.011,.256*s,.156),.159,umber)
        stroke([(-.016,.418*s,1.371,.109),(-.022,.689*s,1.046,.088),
                (.306,.752*s,.817,.119),(.549,.641*s,.844,.076)],ochre,n=8)
        oval((.014,.693*s,1.042),.14,ink,11,6)
        oval((.069,.763*s,1.062),.106,gold,10,6)
        for j in range(3):
            p=(.104+j*.122,(.742-.043*j)*s,.949-.063*j)
            fillet(p,.149,.139,.053,jet if j%2 else bronze,'yz',n=13)
        oval((.57,.61*s,.814),(.141,.124,.1),ink,10,5)
        for j in range(3):
            x=.471+j*.106
            stroke([(x,.631*s,.807,.039),(x+.068,.569*s,.829,.048),
                    (x+.109,.526*s,.932,.029)],brass,n=6,res=2)
        piece('arm%d'%s,(-.019,.381*s,1.314))
    oval((-.03,0,1.744),(.279,.339,.384),coat)
    # A visor hammered into a single hooked plate under the crest.
    body([(.014,1.749,.252,.264),(.169,1.727,.28,.249),
          (.334,1.697,.106,.151),(.36,1.701,.037,.093)],
         lambda i,j:bone if i<5 else brass,12)
    for s in sides:
        eye_cut((.251,.186*s,1.732),.093,s,.797)
        stroke([(.344,.024*s,1.82,.043),(.216,.244*s,1.887,.066),
                (.063,.337*s,1.944,.049),(-.143,.509*s,2.148,.012)],gold,n=7)
        for j in range(3):
            z=1.94-.194*j
            pennon([(.089,.186*s,z,.089),(-.057,.336*s,z,.127),
                    (-.226,.412*s,z+.054,.092),(-.489,.594*s,z+.184,.013)],
                   bone if j==0 else slate,bronze,(.411,s,.118))
        fillet((-.067,.38*s,1.69),.077,.133,.031,bronze,'xz',n=10)
        oval((-.087,.391*s,1.559),.059,ruby,7,4)
    fillet((-.289,0,1.786),.141,.139,.036,brass,'yz',n=14)
    oval((-.311,0,1.789),.096,bronze,8,5)
    for s in sides:
        stroke([(-.314,.057*s,1.708,.033),(-.289,.16*s,1.826,.031),
                (-.161,.273*s,1.955,.029),(-.073,.264*s,2.024,.014)],ivory,n=5)
    for j in [-1,0,1]:
        x=-.147
        h=2.369-.214*abs(j)
        facet([(x,.14*j,1.877,.078),(x,.189*j,2.057,.139),
               (x-.143,.284*j,h,.026)],(1,0,.121),[brass,ash,ochre,parchment])
    oval((.066,.0,2.021),.116,ruby)
    piece('head',(-.016,.0,1.491))
    mirror_center=(.576,0,1.081)
    body([(.413,1.081,.326,.326),(.516,1.081,.542,.542),(.592,1.081,.571,.571),
          (.646,1.081,.497,.497)],lambda i,j:bronze if j==0 else slate,24)
    for x,r,w,c in [(.507,.492,.054,tea),(.58,.558,.029,gold),(.634,.513,.039,bronze),
                    (.669,.429,.034,jet),(.689,.389,.031,parchment)]:
        fillet((x,0,1.081),r,r,w,c,'yz',n=28)
    oval((.662,0,1.081),(.064,.401,.401),deep_glaze,21,10)
    for j in range(8):
        a=tau*j/8.
        y=cos(a);z=sin(a)
        oval((.663,.489*y,1.081+.489*z),.061,gold,8,5)
        d=1. if j%2 else .741
        facet([(.603,.511*y,1.081+.511*z,.11),(.577,.633*y,1.081+.633*z,.07),
               (.519,(.557+.182*d)*y,1.081+(.557+.182*d)*z,.006)],
              (1,0,0),[ochre,ink,brass,sun])
    for a in [0.,pi]:
        def mirror_pt(u,v):
            return (.733,.335*(cos(a)*u-sin(a)*v),1.081+.335*(sin(a)*u+cos(a)*v))
        stroke([(*mirror_pt(x,y),w) for x,y,w in [(-.004,.943,.022),(.411,.678,.061),
                (.476,.315,.104),(.324,.036,.117),(-.114,-.267,.069),(-.031,-.528,.016)]],
               frost if a==.0 else pine,n=7,res=2,ell=.662)
    oval((.766,.0,1.081),(.054,.113,.11),gold,10,6)
    oval((.822,.0,1.081),.07,verm,8,5)
    piece('wheel',mirror_center)
