"""37–48 山野小妖及三组共用的矿色和雕刻工具，入口见 yao_build.py。
用 incursion 生成 art/incursion.blend，飞行者在高度零处建模，场内另加飞行高度。
"""

# Keep the mineral colours on the existing cel steps. Warm paint is reserved
# for eye slits, ties and active metal. Buff paper catches the highest light.
glaze='6CD1EA'
deep_glaze='377088'
wine='5C1723'
parchment='DFD5B2'
verdigris='468F95'
pine='225767'
tea='976334'

def facet(path,normal,paints,thick=.38):
    """A raised diamond section with independently pigmented faces."""
    pos=[V(v[:3]) for v in path]
    rows=[]
    up=V(normal)
    for j,p in enumerate(pos):
        f=(pos[min(len(pos)-1,j+1)]-pos[max(j-1,0)]).normalized()
        side=f.cross(up).normalized()
        raised=side.cross(f)
        r=path[j][3]
        rows.append([p+raised*r*thick,p+side*r,p-raised*r*thick*.72,p-side*r])
    sweep(rows,lambda i,j:paints[i%len(paints)])

def fillet(center,w,h,r,col,plane='xy',n=20,start=.0,stop=tau):
    """Forged elliptical band. Sweep the radial section about a closed axis."""
    p=V(center)
    a,b={'xy':(V((1,0,0)),V((0,1,0))),
         'yz':(V((0,1,0)),V((0,0,1))),
         'xz':(V((1,0,0)),V((0,0,1)))}[plane]
    up=a.cross(b)
    rows=[]
    for k in range(n+1):
        t=start+(stop-start)*k/n
        q=p+a*w*cos(t)+b*h*sin(t)
        out=(a*h*cos(t)+b*w*sin(t)).normalized()
        rows.append([q+out*r*cos(i*tau/6)-up*r*sin(i*tau/6) for i in range(6)])
    sweep(rows,col,caps=stop-start<tau-.001)

def tracing(path,paint,edge=None,normal=(0.,0.,1.),t=.04):
    """Thick folded silk. A stitched selvedge follows the actual ribbon."""
    lines=[V(q[:3]) for q in path]
    rows=[]
    for j,pos in enumerate(lines):
        dir_=(lines[min(len(lines)-1,j+1)]-lines[max(j-1,0)]).normalized()
        sideways=dir_.cross(V(normal)).normalized()
        z=sideways.cross(dir_)
        r=path[j][3]
        rows.append([pos+sideways*r,pos+z*.238*r,pos-sideways*r])
    sweep(rows,paint,False,False)
    if edge:
        for j in [0,2]:
            stroke([(*tuple(row[j]),min(t,width[3]*.5)) for row,width in zip(rows,path)],edge,n=5,res=1)

def eye_cut(pos,size,s,angle=.7,paint=ember):
    """Visible from a grazing side view and from directly in front."""
    p=V(pos)
    out=V((cos(angle),s*sin(angle),.0))
    x=V((sin(angle),-s*cos(angle),-.18)).normalized()
    rot=Matrix.Rotation(s*angle,3,'Z')@Matrix.Rotation(-s*.18,3,'X')
    oval(p,(.62*size,1.37*size,.843*size),ink,10,5,rot)
    pupil=p+out*.435*size
    oval(pupil,(.431*size,1.06*size,.515*size),paint,9,5,rot)
    oval(pupil+out*.409*size+x*.121*size,(size*.182,size*.226,size*.317),sun,7,4,rot)

def animal_leg(f,s,p,hock,ankle,r,colour,shoe,hoof=False):
    """Counter-bent knee, ankle and planting surface. One rig pivot per leg."""
    q=V(p)
    a=V(ankle)
    b=V(hock)
    tube(spline([(*p,r*1.09),(*tuple(q.lerp(b,.57)),r*1.019),
                 (*hock,r*.749),(*ankle,r*.529)],3),colour,10)
    oval(q.lerp(b,.346),(r*1.131,r*.953,r*1.411),colour,10,6)
    foot=(a.x+.324*r,a.y,r*.491)
    if hoof:
        limb([(a.x,a.y,a.z+.17*r,r*.59,r*.54),
              (a.x+.085*r,a.y,.843*r,r*.69,r*.563),
              (a.x+.436*r,a.y,.132*r,r*.877,r*.655),
              (a.x+.419*r,a.y,.011,r*.851,r*.661)],shoe,9)
        spike((a.x+1.27*r,a.y,.021),(a.x+.814*r,a.y,.79*r),r*.124,ink)
    else:
        oval(foot,(1.171*r,r*.795,r*.511),shoe,10,5)
        for j in [-1,0,1]:
            oval((a.x+1.151*r,a.y+.464*r*j,.326*r),(.629*r,.363*r,.334*r),shoe,8,4)
    piece('foot%d_%d'%(f,s),p)

def sandal(s,p,knee,heel,w,col=coat):
    x,y,z=heel
    tube(spline([(*p,w),(*knee,w*1.146),(*heel,w*.692)],3),col,10)
    fillet((x,y,z),.761*w,.763*w,.147*w,ochre,n=10)
    oval((x+.412*w,y,.512*w),(1.276*w,.749*w,.531*w),jet,12,6)
    oval((x+1.19*w,y,.703*w),(.758*w,.734*w,.595*w),ink,10,5)
    stroke([(x-.573*w,y,.464*w,.242*w),(x+.611*w,y,.294*w,.283*w),
            (x+1.582*w,y,.381*w,.197*w),(x+1.989*w,y,.793*w,.058*w)],umber,n=7,res=2)
    piece('foot%d'%s,p)

def model_37():
    # Three rising ice vanes. The side rows fan outward independently.
    body([(-.72,.523,.153,.183),(-.584,.537,.395,.358),(-.223,.637,.562,.487),
          (.104,.601,.526,.434),(.336,.563,.441,.384),(.493,.553,.334,.287)],
         lambda i,j:mist if i<2 or i>11 else slate if i<7 else ivory,14)
    for s in sides:
        for j in range(4):
            x=.308-j*.214
            pennon([(x,.312*s,.799,.057),(x-.124,.462*s,.602,.163),
                    (x-.379,.502*s,.412,.011)],ice if j==1 else slate,jet,(.0,s,.14))
    piece('core',(-.08,0,.542))
    oval((.414,0,.569),(.371,.413,.351),ivory)
    body([(.451,.651,.33,.211),(.616,.601,.331,.235),(.78,.526,.249,.172),
          (.947,.472,.144,.093),(1.009,.487,.064,.062)],lambda i,j:mist if i<6 else chalk,12)
    oval((.997,0,.497),(.114,.131,.096),jet,11,6)
    oval((1.042,.0,.553),(.047,.071,.047),stone,8,4)
    for s in sides:
        oval((.31,s*.321,.829),(.103,.133,.186),ink,10,6)
        oval((.381,s*.345,.832),(.051,.107,.133),ochre,8,5)
        eye_cut((.717,s*.256,.622),.096,s,1.02)
        pennon([(.816,.066*s,.707,.018),(.662,.238*s,.813,.089),
                (.443,.378*s,.886,.024)],frost,ice,(.41,s,.6))
        spike((.604,.323*s,.512),(.293,.543*s,.419),.091,chalk)
        spike((.536,.332*s,.481),(.336,.504*s,.318),.068,bone)
    fillet((.418,0,.537),.429,.417,.043,blood,'yz',16)
    piece('head',(.294,0,.584))
    for s in sides:
        for f in sides:
            x=.337 if f==1 else -.406
            y=.293*s
            animal_leg(f,s,(x,y,.438),(x-.087*f,y,.257),(x,y,.153),.129,slate,ash)
        for row in range(2):
            for j in range(4):
                x=.283-j*.264+.051*row
                y=(.178+.157*row)*s
                z=.772-.119*row-.084*abs(j-1)
                l=.612+.142*cos(1.32*j+row*.427)
                w=.134 if row else .161
                end=(x-l*(.641+.178*j),y+s*(.297+.141*row+.119*sin(j*1.426+row*.626)),z+l*(.911-.478*row)-.036*j)
                a=V((x,y,z))
                b=V(end)
                facet([(*tuple(a),w*.44),(*tuple(a.lerp(b,.293)),w),
                       (*tuple(a.lerp(b,.731)),w*.512),(*end,.004)],(0,s*.78,.79),
                      [glaze,deep_glaze,pine,pearl] if not row else [blue,slate,ink,ice],.637)
        piece('quill%d'%s,(-.132,.21*s,.665))
    for j in range(4):
        x=.239-j*.289
        z=.813-(j-1)**2*.041
        l=.589+.122*sin(.7+j*1.47)
        facet([(x,.0,z,.08),(x-.064,.0,z+.242,.18),(x-.271,.0,z+l*.83,.102),
               (x-.372-.096*j,.0,z+l,.006)],(.9,.0,.38),[moon,glaze,pine,deep_glaze],.886)
    for s in sides:
        stroke([(-.793,.044*s,.681),(-.561,.141*s,.944),(-.081,.179*s,1.054),(.204,.126*s,.997)],ochre,.031)
    oval((-.791,0,.661),(.079,.125,.108),gold,8,5)
    oval((-.853,0,.671),(.047,.073,.067),ember,7,5)
    piece('crown',(.0,.0,.781))

def model_38():
    # Low-headed ram. The horn grows from the skull behind the ears,
    # curling past its cheek and back to the low striking point.
    body([(-.831,.702,.167,.162),(-.693,.731,.427,.386),(-.414,.742,.471,.42),
          (-.014,.743,.466,.404),(.273,.753,.494,.449),(.527,.798,.438,.396),
          (.681,.821,.279,.305)],
         lambda i,j:mist if i<4 else slate if i<7 else coat,14)
    for s in sides:
        for j in range(4):
            x=.298-.224*j
            pennon([(x,.071*s,1.081,.078),(x-.154,.341*s,1.053,.182),
                    (x-.266,.457*s,.941,.146),(x-.378,.493*s,.774,.016)],
                   mist if j%2 else coat,slate,(.118,s,.3))
    fillet((-.16,0,.716),.486,.488,.058,blood,'yz')
    fillet((.371,0,.784),.498,.482,.076,pine,'yz')
    fillet((.396,0,.784),.517,.488,.033,bronze,'yz')
    piece('core',(-.033,0,.753))
    for f in sides:
        x=.367 if f==1 else -.511
        for s in sides:
            y=.296*s
            a=x+.071*f
            fillet((a,y,.196),.139,.136,.024,glaze,n=12)
            animal_leg(f,s,(x,y,.722),(x-.041*f,y,.416),(a,y,.144),
                       .189,coat if f==1 else slate,ice,True)
    oval((.622,0,.918),(.399,.376,.376),mist,14,8)
    body([(.537,.945,.284,.274),(.764,.963,.33,.366),(.912,.871,.26,.319),
          (1.094,.688,.206,.184),(1.192,.661,.134,.129)],
         lambda i,j:ivory if i<3 else slate if i<10 else frost,12)
    oval((1.147,0,.671),(.114,.183,.108),ink)
    for s in sides:
        eye_cut((.993,.221*s,.846),.108,s,.791)
        stroke([(1.086,.084*s,.911),(.918,.267*s,1.032),(.636,.366*s,1.079)],frost,.062)
        pennon([(.782,.249*s,.709,.022),(.891,.182*s,.58,.101),
                (.714,.196*s,.401,.063),(.661,.221*s,.306,.006)],
               ice,ivory,(.624,s,.198))
        facet([(.572,.189*s,1.037,.079),(.407,.367*s,1.153,.153),
               (.093,.429*s,1.247,.006)],(.317,.823*s,.416),[ink,slate,ice,pearl],.621)
        horn=[(.653,.214*s,1.162,.126),(.713,.407*s,1.341,.179),(.531,.544*s,1.447,.173),
              (.274,.612*s,1.273,.133),(.298,.63*s,.974,.096),(.534,.65*s,.812,.07),
              (.844,.638*s,.841,.049),(1.087,.562*s,1.039,.005)]
        stroke(horn,lambda i,j:gold if i<=3 else bronze if i<=7 else sun,n=11,res=3)
        ridge=[(.818,.451*s,1.407,.025),(.622,.666*s,1.49,.041),(.331,.713*s,1.342,.046),
               (.339,.698*s,1.0,.027),(.529,.714*s,.839,.02),(.838,.669*s,.862,.006)]
        stroke(ridge,ivory,n=6)
        for j in range(3):
            angle=.641*j
            x=.619-.35*sin(angle)
            z=1.111+.316*cos(angle)
            stroke([(x+.106*sin(angle),.698*s,z-.133*cos(angle),.035),
                    (x,.723*s,z,.03),(x-.129*sin(angle),.636*s,z+.146*cos(angle),.026)],umber,n=5)
    facet([(.873,0,1.022,.138),(.846,0,1.257,.131),(.648,0,1.442,.068),(.526,0,1.511,.003)],
          (1.,0,.5),[moon,glaze,ice,frost])
    piece('head',(.464,0,.878))
    stroke([(-.691,0,.832,.129),(-.846,0,.979,.134),(-.951,0,1.116,.094),(-1.014,0,1.137,.012)],ivory)
    piece('tail',(-.686,0,.832))

def model_39():
    # The membrane is stitched into a raised spar extending from wrist
    # to heel. Both paws follow the same rolling wing, not the trunk.
    body([(-.657,-.115,.123,.077),(-.487,-.082,.292,.173),(-.237,-.016,.298,.217),
          (.169,.017,.279,.223),(.354,.063,.219,.184)],
         lambda i,j:tea if i<6 else parchment,12)
    for s in sides:
        stripe([(.131,.136*s,.206),(-.09,.182*s,.172),(-.286,.201*s,.112),(-.536,.117*s,.064)],jet,.039)
        stripe([(.066,.069*s,.245),(-.214,.091*s,.201),(-.493,.083*s,.1)],frost,.025)
    fillet((.249,.0,.031),.27,.218,.058,ruby,'yz')
    piece('core')
    oval((.394,0,.078),(.32,.316,.278),ochre)
    for s in sides:
        oval((.146,.188*s,.287),(.093,.114,.151),ash,8,5)
        oval((.537,.168*s,-.03),(.181,.142,.116),frost,10,6)
        eye_cut((.577,.252*s,.118),.097,s,.966)
        stripe([(.689,.019*s,.129),(.594,.168*s,.213),(.409,.247*s,.287),(.189,.201*s,.226)],ivory,.045)
    oval((.679,0,.027),(.117,.167,.105),bone,10,5)
    oval((.744,0,.058),(.074,.093,.063),jet,9,5)
    piece('head',(.224,0,.069))
    for s in sides:
        elbow=(.172,.601*s,.116)
        wrist=(.456,.957*s,.052)
        knee=(-.396,.541*s,-.028)
        heel=(-.566,.778*s,-.096)
        # Fabric forms a single loose scoop. Red edging follows the tip,
        # alternating exposed russet and the buff lining on the underside.
        spans=[(.189,.581,.037,.0),(.441,.482,.004,.022),(.651,.438,-.048,.021),
               (.761,.462,-.04,.083),(.873,.506,.012,.247)]
        rows=[]
        for j,(y,d,z,bias) in enumerate(spans):
            line=[]
            for i in range(8):
                v=i/7.
                x=(-.109+d*(1-2*v))+bias
                line.append((x,y*s,z+.135*(1-v)-.133*sin(pi*v)))
            rows.append(line if s<0 else list(reversed(line)))
        sweep(rows,lambda i,j:tea if j<=1 else umber if j==2 else ruby,False,False)
        stroke([(.194,.219*s,.048,.099),(*elbow,.077),(*wrist,.061)],tea,n=7)
        stroke([(-.319,.165*s,-.012,.103),(*knee,.092),(*heel,.059)],ash,n=7)
        for j in range(3):
            oval((wrist[0]+.073,wrist[1]+s*(j-1)*.061,wrist[2]),(.122,.042,.041),parchment,7,4)
            oval((heel[0]-.061,heel[1]+s*(j-1)*.051,heel[2]-.041),(.096,.041,.039),jet,7,4)
        stroke([(*wrist,.038),(.123,.94*s,.0,.057),(-.236,.897*s,-.143,.046),(*heel,.037)],gold,n=6)
        piece('wing%d'%s,(-.114,.161*s,.03))
    stroke([(-.501,.0,-.072,.114),(-.804,0,-.051,.146),(-1.058,.0,.016,.209),
            (-1.322,.0,.153,.152),(-1.451,.0,.347,.081),(-1.459,0,.431,.012)],
           lambda i,j:ash if j<5 else ivory,n=10,res=2)
    for s in sides:
        stroke([(-.706,.167*s,-.014,.014),(-.949,.194*s,.026,.049),
                (-1.262,.147*s,.163,.042),(-1.423,.076*s,.349,.003)],ochre,n=5)
    piece('tail',(-.516,.0,-.094))

def model_40():
    # Bamboo bracts grow over a lacquered old festival mask. Its skin
    # changes from ochre to reed green and opens along the flanks.
    skirt([(.0,0,.307,.316,.332),(.0,0,.521,.411,.427),(.0,0,.696,.388,.381),
           (.0,0,.822,.308,.288)],lambda i,j:leaf if j==0 else moss,14)
    for j in range(7):
        a=j*tau/7.+.449
        x,y=cos(a),sin(a)
        facet([(.221*x,.224*y,.748,.122),(.417*x,.437*y,.582,.194),
               (.443*x,.462*y,.359,.151),(.521*x,.536*y,.233,.016)],
              (x,y,.21),[moss,leaf,umber,parchment],.393)
    fillet((.0,0,.632),.438,.45,.041,brass,n=14)
    oval((.439,0,.636),.086,ruby,10,6)
    piece('core',(.0,0,.584))
    for s in sides:
        sandal(s,(.018,.157*s,.414),(.092,.254*s,.261),(.0,.26*s,.116),.123,umber)
        stroke([(.028,.293*s,.756,.117),(.074,.441*s,.633,.104),(.332,.543*s,.806,.087)],moss,n=8)
        oval((.34,.543*s,.868),(.104,.116,.137),ash)
        for j in range(3):
            spike((.344,.543*s+.051*j*s,.902),(.439-.069*j,(.518+.084*j)*s,1.114-.037*j),
                  .052,brass)
        fillet((.304,.533*s,.769),.104,.101,.034,parchment,n=10)
        piece('arm%d'%s,(.043,.316*s,.727))
    oval((.0,0,.988),(.368,.379,.299),pine,14,9)
    oval((.201,0,.956),(.226,.314,.234),ink)
    for s in sides:
        eye_cut((.391,.167*s,.954),.089,s,.743)
        stroke([(.469,.013*s,.991,.049),(.369,.207*s,1.053,.046),
                (.127,.404*s,1.038,.038),(-.074,.517*s,1.182,.009)],parchment,n=6)
        facet([(.303,.114*s,.911,.068),(.296,.211*s,.843,.089),
               (.119,.433*s,.887,.019)],(1,s,.391),[moss,pine,brass,ash])
    spike((.428,0,.949),(.507,0,.759),.076,ochre)
    piece('head',(.0,.0,.787))
    skirt([(-.021,0,1.026,.396,.396),(-.042,0,1.222,.373,.393),
           (-.113,0,1.557,.156,.177),(-.209,0,1.778,.036,.043)],pine,13)
    fillet((-.018,.0,1.096),.437,.423,.049,tea,n=14)
    for tier in range(2):
        for j in range(5):
            a=tau*j/5.+1.156*tier
            x,y=cos(a),sin(a)
            z=1.063+.265*tier
            r=.401-.11*tier
            facet([(-.056+r*x,.981*r*y,z,.165),(-.073+r*x,r*y,z+.125,.211),
                   (-.143+.839*r*x,.817*r*y,z+.312,.119),
                   (-.259+.706*r*x,.683*r*y,z+.477+.026*sin(j*1.9),.008)],
                  (x,y,.369),[jade if tier else verdigris,leaf,pine,parchment if tier else ochre],.397)
    for s in sides:
        pennon([(-.103,.0,1.544,.031),(-.318,.191*s,1.781,.094),
                (-.523,.353*s,1.823,.089),(-.72,.427*s,1.721,.003)],jade,moss,(0,s,.79))
    piece('sprout',(-.064,0,1.116),'head')

def stream_of_fire(p,dir_,s):
    x,y,z=p
    for i in [-1,0,1]:
        h=s*(.783 if i else 1.171)
        facet([(x,y,z,.073*s),(x+.066*dir_,y+.076*i*s,z+.146*h,.101*s),
               (x+.13*dir_,y+.086*i*s,z+.295*h,.058*s),
               (x+.021*dir_,y+.11*i*s,z+.465*h,.004)],
              (0,1,.61),[gold if i==0 else ruby,ember,blood,sun if i==0 else verm],.83)

def model_41():
    # A potter's iron-rich black bowl bound by nine firecracker tubes.
    # The "eyes" are kiln vents and the arms hang from the bowl's lugs.
    skirt([(.0,0,.231,.314,.307),(.0,0,.349,.477,.471),
           (.0,0,.634,.572,.578),(.0,0,.853,.529,.533),
           (.0,0,1.065,.318,.316),(.0,0,1.133,.269,.263)],
          lambda i,j:coat if j<2 else slate if j==2 else silk,22)
    for z,r,w,c in [(.249,.346,.046,bronze),(.499,.543,.043,wine),(.573,.577,.047,ruby),
                    (.929,.468,.049,ochre),(1.077,.326,.046,ink),(1.128,.304,.047,brass)]:
        fillet((0,0,z),r,r,w,c)
    for s in sides:
        stroke([(.546,.066*s,.71,.073),(.528,.183*s,.746,.119),
                (.443,.343*s,.832,.064)],ink,n=8,res=3)
        stroke([(.592,.091*s,.738,.036),(.592,.213*s,.757,.085),
                (.479,.392*s,.852,.018)],ember,n=7,res=3)
        stroke([(.649,.172*s,.746),(.598,.298*s,.798)],frost,.036)
        stroke([(-.444,.128*s,.852,.033),(-.197,.426*s,1.032,.047),
                (.174,.453*s,.987,.053),(.421,.363*s,.814,.054)],
               wine,n=7)
    for j in range(9):
        a=1.931+j*.301
        x=cos(a);y=sin(a)
        high=.816+.283*abs(sin(j*1.217))
        tube([(.553*x,.553*y,.381,.101),(.641*x,.641*y,.615,.108),
              (.613*x,.613*y,high,.096)],ruby if j%2 else wine,8)
        for z in [.414,high-.127,high-.005]:
            r=.579 if z<.61 else .622
            fillet((x*r,y*r,z),.1,.09,.017,gold,n=8)
    tracing([(.391,.0,1.059,.063),(.532,.0,.924,.115),(.592,.0,.609,.089),
             (.565,.0,.379,.073),(.478,.0,.284,.033)],parchment,None,(1,0,.3))
    stroke([(.586,.0,.866,.027),(.612,-.033,.776,.018),(.614,.016,.72,.021),
            (.606,-.01,.591,.024),(.585,.02,.436,.014)],blood,n=5)
    piece('core',(.0,.0,.667))
    for s in sides:
        fillet((.0,.554*s,.743),.133,.161,.053,ochre,'xz',n=13)
        stroke([(.058,.608*s,.678,.071),(.061,.68*s,.511,.086),
                (.306,.691*s,.409,.062)],bronze,n=8)
        for j in range(3):
            spike((.235,.673*s,.434),(.513,(.593+j*.086)*s,.413+j*.061),
                  .051,jet)
        oval((.311,.677*s,.423),.109,ash,9,5)
        piece('arm%d'%s,(.0,.512*s,.776))
        sandal(s,(0,.231*s,.397),(-.082,.318*s,.261),(.086,.311*s,.123),.126,ash)
    skirt([(.0,0,1.122,.357,.358),(.0,0,1.199,.34,.343),
           (.0,0,1.249,.231,.226),(.0,0,1.266,.157,.151)],slate)
    fillet((0,0,1.171),.346,.346,.038,bronze)
    fillet((0,0,1.262),.151,.149,.06,jet,n=14)
    oval((.0,.0,1.279),(.117,.116,.051),ember,9,5)
    piece('lid',(.0,.0,1.084))
    fuse=[(.0,.0,1.23,.063),(.073,0,1.46,.053),(.0,.0,1.598,.041),
          (-.207,.0,1.637,.052),(-.348,.0,1.561,.045)]
    stroke(fuse,lambda i,j:ink if i%2 else ochre,n=10,res=3)
    oval((-.341,.0,1.563),.119,verm,10,5)
    stream_of_fire((-.354,.0,1.49),-1,.872)
    piece('fuse',(.0,.0,1.255),'lid')

def model_42():
    # A lacquered red skimmer with amber pterostigma and dark wing veins.
    body([(-.451,.0,.078,.073),(-.323,.024,.137,.134),
          (-.083,.037,.164,.159),(.099,.023,.191,.164),(.201,.017,.119,.102)],
         lambda i,j:verm if i<5 else wine,12)
    for x in [-.261,-.177,.037]:
        fillet((x,0,.031),.166,.162,.032,ink if x>0 else bronze,'yz',n=11)
    for s in sides:
        for j in range(3):
            x=.07-.116*j
            stroke([(x,.133*s,.011,.042),(x+.071,.276*s,-.116,.034),
                    (x-.117,.306*s,-.266,.022),(x-.191,.24*s,-.264,.006)],jet,n=5)
    piece('core')
    oval((.241,.0,.061),(.229,.199,.187),ink,11,7)
    for s in sides:
        oval((.32,.139*s,.112),(.147,.132,.151),blood)
        oval((.37,.19*s,.136),(.099,.089,.114),ember,9,6)
        oval((.411,.222*s,.158),.056,sun,8,5)
        spike((.339,.053*s,-.054),(.543,.066*s,-.106),.057,ochre)
    stripe([(.263,.0,.222),(.339,0,.239),(.448,0,.166)],bronze,.037)
    piece('head',(.124,0,.042))
    for s in sides:
        for f in sides:
            x=.044 if f==1 else -.184
            z=.099 if f==1 else .038
            pull=.28 if f==1 else -.583
            span=1.302 if f==1 else 1.123
            outer=(x+pull,span*s,z+.153)
            inner=(x,.083*s,z)
            # The wing is narrow at its hinge. Tapered vein lines split
            # the forward amber shield from the darker trailing membrane.
            for j in range(2):
                width=.195 if j==0 else .163
                sign_=1. if j==0 else -1.
                pennon([(*inner,.035),(x+pull*.226+sign_*.047,s*.431,z+.123,.079),
                        (x+.583*pull+sign_*.067,s*span*.683,z+.157,width*.637),
                        (x+.816*pull+sign_*.058,s*span*.866,z+.143,.083),(*outer,.011)],
                       ivory if j==0 else verm,bronze if j==0 else wine,(0,.31*s,1),.163)
            stroke([(*inner,.037),(x+.216*pull,s*.441,z+.127,.024),
                    (x+.662*pull,s*span*.798,z+.175,.022),(*outer,.012)],jet,n=5)
            oval((x+.798*pull+.069,s*span*.879,z+.171),(.059,.099,.033),ruby,8,4)
            piece('wing%d_%d'%(f,s),inner)
    for a,x in enumerate([-.426,-.594,-.784]):
        tube([(x,0,.011,.102-.009*a),(x-.139,.0,.016,.08-.007*a),
              (x-.197,.0,.021,.067-.004*a)],ruby if a%2 else verm,8)
        fillet((x-.142,.0,.015),.083-.007*a,.081-.007*a,.023,ink,'yz',n=9)
    piece('tail',(-.344,0,.018))
    stroke([(-.914,.0,.022,.069),(-1.066,.0,.041,.081),(-1.229,.0,.052,.088),
            (-1.406,0,.122,.126),(-1.503,.0,.211,.064)],ember,n=8)
    for s in sides:
        facet([(-1.298,.023*s,.079,.059),(-1.533,.098*s,.118,.093),
               (-1.723,.134*s,.23,.007)],(0,0,1),[ruby,verm,ink,gold],.64)
    fillet((-1.277,.0,.069),.106,.104,.029,ink,'yz',n=10)
    piece('tip',(-.907,0,.022),'tail')

def model_43():
    # A small wader carrying a single notched leaf. The stalk is fixed
    # behind the neck. Its open notch always starts over the brow.
    skirt([(.0,0,.212,.311,.314),(.0,0,.377,.386,.383),
           (.0,0,.557,.347,.339),(.0,0,.707,.246,.25)],
          lambda i,j:pine if j<1 else jade,13)
    oval((.162,.0,.513),(.224,.212,.19),pearl)
    fillet((0,0,.394),.391,.387,.055,slate)
    for j in range(9):
        a=tau*j/9.
        x,y=cos(a),sin(a)
        facet([(.213*x,.216*y,.412,.077),(.33*x,.33*y,.311,.168),
               (.421*x,.421*y,.204,.156),(.482*x,.48*y,.157,.014)],(x,y,.1),
              [ivory,ice,pine,bone if j%3 else ruby],.471)
    piece('core',(.03,.0,.522))
    for s in sides:
        stroke([(-.022,.172*s,.332,.113),(-.164,.236*s,.214,.091),
                (-.036,.217*s,.112,.074)],leaf,n=9)
        oval((.051,.22*s,.091),(.182,.147,.085),ink)
        for j in range(3):
            oval((.173+.038*(j%2),.228*s+.095*(j-1),.064),(.126,.069,.061),mist,8,5)
        piece('foot%d'%s,(.0,.189*s,.361))
        stroke([(.021,.23*s,.632,.104),(.066,.439*s,.453,.115),(.283,.546*s,.541,.082)],moss,n=9)
        fillet((.246,.52*s,.519),.096,.109,.029,gold,'yz',n=11)
        oval((.341,.571*s,.567),(.114,.113,.091),pine,11,6)
        for j in range(3):
            finger=(.484+.041*(j%2),(.442+.112*j)*s,.567+.073*(j%2))
            stroke([(.364,.568*s,.552,.056),(*finger,.024)],leaf,n=7)
            oval(finger,.063,parchment,7,5)
        piece('arm%d'%s,(.0,.241*s,.641))
    oval((.074,0,.897),(.368,.41,.293),moss,14,8)
    oval((.279,0,.864),(.221,.313,.144),pine,12,6)
    for s in sides:
        oval((.326,.232*s,1.003),(.141,.139,.153),leaf,10,7)
        eye_cut((.417,.242*s,.966),.113,s,.639)
        oval((.371,.229*s,.831),(.091,.128,.049),ivory,9,5)
        pennon([(.146,.221*s,.923,.073),(-.044,.331*s,.904,.114),
                (-.227,.438*s,1.063,.007)],ice,jade,(0,s,.33))
    fillet((.051,.0,.712),.273,.276,.067,blood)
    oval((.186,.0,.744),(.268,.264,.097),pearl,10,6)
    piece('head',(.024,0,.714))
    stroke([(-.112,0,.966,.084),(-.162,.0,1.212,.062),
            (-.147,0,1.351,.079)],pine,n=8)
    def leaf_point(a,r):
        # Undulate the rim while keeping a single break in the leaf.
        d=r*(1.+.061*sin(5*a))
        return (-.157+.831*d*cos(a),.899*d*sin(a),
                1.329+d*(.086+.122*cos(a))+.087*r**2*sin(5*a))
    rows=[]
    for k in range(31):
        a=.427+(tau-.854)*k/30.
        rows.append([leaf_point(a,d) for d in [.021,.54,.814,1.]])
    sweep(rows,lambda i,j:jade if j%5<3 else verdigris,False,False)
    for j in range(7):
        a=.427+(tau-.854)*j/6.
        stroke([(*leaf_point(a,d),.026 if d<.7 else .017) for d in [.021,.53,.811,1.]],
                leaf if j%2 else parchment,n=5,res=1)
    stroke([(*row[-1],.024) for row in rows],leaf,n=6,res=1)
    for j in range(5):
        a=j*tau/5.
        c=cos(a);s=sin(a)
        facet([(-.162,.0,1.31,.078),(-.147+.132*c,.134*s,1.476,.131),
               (-.144+.264*c,.264*s,1.63,.006)],(c,s,.379),
              [verm,ivory,pearl,ruby],.394)
    oval((-.143,0,1.524),.106,sun,9,6)
    piece('leaf',(-.138,0,1.163),'head')

def model_44():
    # Sarasa carp. A dark and a pale margin on every paired fin keep
    # the splayed caudal fork distinct from the wings of the dragonfly.
    rows=[(-.788,-.113,.107,.126),(-.594,-.067,.152,.21),(-.201,-.013,.253,.342),
          (.147,.02,.324,.392),(.376,.021,.312,.369),(.647,.0,.236,.251),(.796,.0,.124,.144)]
    def coat_koi(i,j):
        if (j==1 and i<4) or (j==3 and 1<=i<=7) or (j==5 and 2<=i<=6):return blood
        return ivory if i<=5 else ice if i<9 else frost
    body(rows[:5],coat_koi,16)
    pennon([(-.604,0,.063,.04),(-.396,0,.314,.107),(-.131,0,.486,.116),
            (.16,.0,.416,.076),(.351,.0,.314,.011)],ruby,gold,(0,1,0))
    for s in sides:
        for j in range(4):
            x=.084-.163*j
            y=.324-.044*j
            stroke([(x,y*s,.129,.014),(x-.063,(y+.012)*s,.064,.026),
                    (x-.093,(y+.013)*s,-.094,.023),(x-.027,y*s,-.161,.012)],ochre,n=5)
        facet([(-.207,.143*s,-.064,.029),(-.357,.284*s,-.197,.092),
               (-.602,.397*s,-.232,.006)],(0,s,.67),[blood,verm,pearl,sun])
    piece('core',(.036,0,0))
    body([(.254,.017,.352,.413)]+rows[4:],
         lambda i,j:verm if i<5 and j>=1 else parchment if i<8 else ivory,16)
    oval((.782,.0,-.017),(.091,.167,.101),ochre)
    oval((.848,.0,-.01),(.05,.101,.044),ink)
    for s in sides:
        eye_cut((.614,.206*s,.089),.104,s,1.039)
        stroke([(.671,.086*s,.171,.036),(.601,.192*s,.206,.041),
                (.376,.329*s,.194,.013)],gold,n=6)
        stroke([(.501,.274*s,.191,.031),(.369,.327*s,.033,.046),
                (.346,.293*s,-.164,.032),(.237,.181*s,-.22,.01)],ruby,n=6)
        stroke([(.753,.116*s,-.073,.025),(.887,.283*s,-.083,.023),
                (.756,.441*s,-.084,.026),(.496,.548*s,.069,.004)],brass,n=5)
    piece('head',(.236,0,.01))
    for s in sides:
        for j in range(3):
            d=.633-.094*j
            x=.014-.132*j
            facet([(.269,.344*s,-.017,.067),(.132-.057*j,(.219+d*.5)*s,-.117,.111),
                   (x,(.331+d*.66)*s,-.094,.07),(x-.28,(.333+d)*s,-.073+.044*j,.007)],
                  (0,.26*s,1),[pearl,ruby,ochre,bone] if j%2 else [verm,bronze,blood,ice],.462)
        piece('wing%d'%s,(.243,.249*s,-.012))
    stroke([(-.473,.0,-.064,.194),(-.781,.0,-.113,.127),(-1.069,.0,-.094,.086)],
           lambda i,j:ivory if j<2 else ruby,n=10,res=2)
    fillet((-.916,0,-.107),.118,.128,.027,bronze,'yz',n=12)
    piece('tail',(-.481,.0,-.069))
    for s in sides:
        for j in range(3):
            angle=.426+.264*j
            direction=V((-cos(angle),.194*s,.94*s*sin(angle)))
            base=V((-1.001,.0,-.082))
            mid=base+direction*.359
            end=base+direction*(.529+.131*j)
            facet([(*tuple(base),.064),(*tuple(mid),.136),(*tuple(end),.009)],
                  (0,-1,.51),[verm,ruby,bone,gold] if j else [ivory,ice,ruby,pearl],.571)
    piece('tip',(-1.038,.0,-.109),'tail')

def model_45():
    # The sting is the lightning conductor. Its three ridges converge
    # on the same tip as the ground-line warning. Four pairs of true
    # legs sit under the thorax; the two long chelae are not legs.
    body([(-.684,.391,.111,.119),(-.441,.414,.297,.182),(-.113,.399,.369,.209),
          (.241,.446,.371,.263),(.438,.443,.303,.203),(.562,.376,.19,.123)],
         lambda i,j:coat if i<5 else ink,12)
    for j in range(5):
        x=.143-j*.171
        r=.372-.019*j
        oval((x,.0,.466),(.153,r,.19-.008*j),slate if j%2 else silk,10,6)
        fillet((x-.061,0,.459),r*.991,.19-.007*j,.03,ink,'yz',n=12)
    for s in sides:
        stroke([(.286,.097*s,.681,.056),(.101,.172*s,.644,.042),
                (-.021,.079*s,.643,.033),(-.279,.148*s,.614,.034),
                (-.203,.047*s,.615,.026),(-.462,.061*s,.604,.012)],glaze,n=5,res=1)
        eye_cut((.423,.238*s,.539),.078,s,.817)
        spike((.446,.196*s,.383),(.711,.046*s,.266),.101,brass)
        facet([(.413,.084*s,.576,.076),(.246,.164*s,.701,.084),
               (.118,.223*s,.814,.007)],(0,s,.536),[glaze,slate,ice,bronze])
    piece('core',(.0,.0,.424))
    for s in sides:
        for j in range(4):
            x=.222-j*.217
            y=.31-.018*j
            d=.214-j*.141
            a=(x,y*s,.392)
            b=(x+d*.69,(y+.246)*s,.478)
            c=(x+d,(y+.43)*s,.271)
            e=(x+d*1.477,(y+.459)*s,.024)
            stroke([(*a,.086),(*b,.071),(*c,.054),(*e,.012)],coat,n=7,res=2)
            oval(b,(.091,.089,.086),slate,8,4)
            stroke([(*b,.051),(*tuple(V(b).lerp(V(c),.421)),.043)],bronze,n=6)
            piece('foot%d_%d'%(j,s),a)
        stroke([(.24,.251*s,.393,.109),(.379,.579*s,.286,.127),
                (.581,.819*s,.414,.106),(.773,.816*s,.421,.137)],ink,n=9)
        oval((.77,.811*s,.439),(.242,.174,.17),slate)
        fillet((.726,.813*s,.436),.18,.18,.041,ochre,'yz',n=11)
        stroke([(.738,.854*s,.494,.134),(.994,.873*s,.482,.113),
                (1.208,.697*s,.443,.076),(1.29,.466*s,.362,.007)],
               lambda i,j:ice if i<3 else slate,n=9)
        facet([(.784,.796*s,.421,.073),(.882,.663*s,.37,.108),
               (1.094,.421*s,.452,.011)],(.137,s,.422),[ochre,slate,jet,glaze])
        piece('arm%d'%s,(.21,.239*s,.393))
    tail=[(-.573,.0,.417,.116),(-.846,.0,.413,.143),(-1.043,.0,.672,.151),
          (-1.021,.0,.972,.139),(-.791,.0,1.211,.134),(-.521,.0,1.301,.107)]
    stroke(tail,lambda i,j:pine if i<5 else ink,n=10,res=2)
    for j in range(1,len(tail)-1):
        x,y,z,r=tail[j]
        oval((x,y,z),(r*1.206,r*1.216,r*1.218),slate,10,6)
        for s in sides:oval((x,y+.147*s,z),.063,glaze,8,4)
    piece('tail',tail[0][:3])
    oval((-.472,.0,1.311),(.224,.179,.177),bronze)
    for s in sides:
        facet([(-.552,.047*s,1.33,.066),(-.423,.124*s,1.483,.087),
               (-.227,.151*s,1.55,.004)],(0,s,.36),[jade,pine,ochre,sun])
    facet([(-.422,0,1.348,.12),(-.181,.0,1.231,.126),
           (-.046,.0,1.072,.067),(.146,.0,.907,.004)],
          (.291,0,1),[moon,pine,deep_glaze,glaze],.776)
    piece('tip',(-.526,0,1.289),'tail')

def temple_bell(p,r,paint):
    x,y,z=p
    skirt([(x,y,z-.98*r,.83*r,.83*r),(x,y,z-.821*r,.776*r,.776*r),
           (x,y,z-.513*r,.629*r,.629*r),(x,y,z+.133*r,.563*r,.563*r),
           (x,y,z+.404*r,.351*r,.351*r),(x,y,z+.453*r,.116*r,.116*r)],paint,14)
    for dz,w,c in [(-.921,.879,gold),(-.734,.721,ash),(-.142,.617,brass),(.172,.579,sun)]:
        fillet((x,y,z+dz*r),w*r,w*r,.094*r,c,n=14)
    for i in range(7):
        a=tau*i/7.
        oval((x+.581*r*cos(a),y+.581*r*sin(a),z-.342*r),.121*r,sun,7,5)
    fillet((x,y,z+.513*r),.25*r,.334*r,.109*r,brass,'yz',n=12)
    oval((x,y,z-1.02*r),.249*r,ink,9,6)

def model_46():
    # Owl with the temple bell caught in its talons. The bell has its
    # own pivot to lag behind a wingbeat and strike as the cone lights.
    oval((-.094,.0,-.138),(.413,.391,.42),umber,14,9)
    oval((.151,.0,-.157),(.216,.293,.311),bone,11,6)
    for s in sides:
        for j in range(4):
            x=.229-.136*j
            pennon([(x,.201*s,-.076,.031),(x-.063,.323*s,-.248,.113),
                    (x-.171,.417*s,-.514,.007)],
                   ivory if j<2 else ash,ochre,(.231,s,.09))
        for j in range(2):
            stroke([(.029,(.104+.073*j)*s,-.351,.043),(.121,(.142+.061*j)*s,-.483,.048),
                    (.217,(.121+.074*j)*s,-.511,.043),(.233,(.109+.071*j)*s,-.586,.008)],
                   brass,n=7,res=2)
    fillet((.0,.0,-.042),.432,.394,.062,ruby)
    piece('core')
    oval((.131,.0,.171),(.373,.442,.352),ash,14,9)
    for s in sides:
        oval((.332,.209*s,.189),(.166,.223,.241),ivory,12,7)
        oval((.414,.207*s,.19),(.138,.176,.167),ink,11,7)
        oval((.49,.222*s,.202),(.086,.118,.124),flame,10,6)
        oval((.564,.231*s,.213),(.038,.053,.081),jet,9,5)
        oval((.576,.213*s,.248),.028,sun,7,4)
        pennon([(.542,.011*s,.201,.019),(.461,.181*s,.353,.082),
                (.248,.433*s,.471,.104),(-.043,.642*s,.618,.005)],
               mist,ice,(.533,.122*s,.538))
        facet([(.189,.196*s,.348,.063),(.076,.341*s,.612,.116),
               (-.126,.436*s,.777,.007)],(.93,s,.516),[umber,ivory,jet,ash])
        for j in range(2):
            pennon([(.314,.321*s,.21-.146*j,.063),(.126,.441*s,.116-.143*j,.117),
                    (-.133,.52*s,.053-.192*j,.013)],ochre,ivory,(.463,s,.262))
    facet([(.401,0,.267,.062),(.587,.0,.153,.086),(.56,.0,-.068,.007)],
          (1,0,0),[gold,ochre,umber,sun],.924)
    piece('head',(.026,.0,.011))
    for s in sides:
        for j in range(7):
            x=.156-.093*j
            y=.311+.063*sin(j*.627)
            d=1.113-.092*j
            tip=x-.264-.139*j
            pennon([(x,.239*s,.0,.098),(x-.028,(y+.234)*s,.013,.126),
                    (x-.183,(y+.576)*s,-.047,.134),(tip,(y+d)*s,-.224-.034*j,.013)],
                   bone if j in [1,4] else ash,ochre if j%2 else slate,(.316,.213*s,1))
            pennon([(x,.252*s,.083,.081),(x-.156,(y+.214)*s,.137,.154),
                    (x-.318,(y+.431)*s,.047,.133),(x-.543,(y+.594)*s,-.16,.013)],
                   tea if j%3==0 else slate,mist,(0,.326*s,1))
        stroke([(.197,.256*s,.131,.094),(.213,.661*s,.163,.108),
                (.114,.978*s,.127,.061),(-.083,1.32*s,-.129,.012)],ash,n=8)
        stroke([(.164,.681*s,.191,.043),(-.027,.734*s,.139,.048),
                (-.378,.666*s,.123,.059),(-.741,.571*s,.107,.008)],ivory,n=6,res=2)
        stroke([(.098,.994*s,.133,.041),(-.193,.929*s,.051,.039),
                (-.546,.946*s,-.018,.041),(-.847,.937*s,-.119,.011)],bone,n=6,res=2)
        piece('wing%d'%s,(.033,.241*s,.039))
    temple_bell((.143,0,-.602),.336,ochre)
    piece('bell',(.143,.0,-.383))
    for j in range(-2,3):
        facet([(-.283,.063*j,-.196,.071),(-.599,.176*j,-.271,.114),
               (-.976+.061*abs(j),.207*j,-.431,.061)],(0,0,1),[ash,jet,bone,slate])
    piece('tail',(-.29,.0,-.181))

def model_47():
    # A bundle of folded funeral paper with a narrow stamped mask.
    # The strips bend on the hand dowels. Paper is light at the cuffs
    # so both travelling edges are visible on dark ground.
    skirt([(-.163,.0,.147,.253,.34),(-.081,.0,.418,.262,.337),(.0,0,.637,.181,.209),
           (.0,.0,.794,.193,.291),(-.016,.0,.986,.169,.227),(.0,.0,1.074,.132,.111)],
          lambda i,j:blood if i%4 else verm,14)
    for j in range(9):
        a=tau*j/9.
        x=cos(a);y=sin(a)
        tracing([(.161*x,.186*y,.701,.079),(-.059+.254*x,.273*y,.45,.126),
                 (-.197+.319*x,.394*y,.219,.133),
                 (-.426+.344*x,.421*y,.105+.063*(j%3),.038)],
                ruby if j%2 else ivory,ochre,(x,y,.29),.013)
    for s in sides:
        tracing([(.014,.081*s,1.078,.066),(.143,.221*s,.963,.064),
                 (.203,.0,.781,.041),(.137,-.143*s,.638,.086)],
                bone,None,(1,.12*s,0))
    fillet((.0,.0,.689),.181,.239,.063,ink,n=14)
    oval((.193,.0,.682),.077,gold,8,4)
    piece('core',(.0,.0,.711))
    for s in sides:
        sandal(s,(-.011,.106*s,.486),(.173,.124*s,.307),(.143,.176*s,.128),.113,slate)
        stroke([(.0,.166*s,.967,.096),(.063,.378*s,.928,.124),
                (.33,.549*s,1.011,.144)],lambda i,j:ivory if j<=3 else ruby,n=9,res=3)
        fillet((.309,.543*s,1.012),.141,.153,.039,ochre,'yz',n=12)
        oval((.378,.578*s,1.076),(.126,.091,.071),jet,9,6)
        piece('arm%d'%s,(.0,.181*s,.928))
        tracing([(.328,.564*s,1.029,.096),(.301,.736*s,.87,.166),
                 (.03,.899*s,.618,.149),(-.286,1.061*s,.676,.184),
                 (-.551,1.078*s,.921,.112),(-.917,.951*s,.977,.014)],
                frost,blood,(0,.77*s,1),.035)
        tracing([(.343,.567*s,.984,.066),(.328,.677*s,.748,.104),
                 (.056,.795*s,.531,.143),(-.21,.953*s,.413,.106),
                 (-.49,.974*s,.556,.011)],blood,verm,(0,.61*s,1),.018)
        piece('sleeve%d'%s,(.362,.553*s,1.026),'arm%d'%s)
    oval((-.067,0,1.293),(.283,.291,.296),ink)
    skirt([(.147,0,1.003,.106,.119),(.173,.0,1.147,.127,.196),
           (.15,.0,1.367,.146,.238),(.085,.0,1.461,.15,.16)],ivory,10)
    for s in sides:
        eye_cut((.273,.103*s,1.216),.078,s,.577)
        stroke([(.258,.181*s,1.207,.023),(.242,.151*s,1.126,.02),
                (.215,.143*s,1.043,.007)],ruby,n=5)
        pennon([(.219,.01*s,1.342,.039),(.169,.209*s,1.318,.087),
                (.138,.29*s,1.126,.103),(.131,.348*s,.883,.006)],ink,slate,(1,s,.31))
        facet([(.036,.139*s,1.473,.076),(-.121,.302*s,1.579,.151),
               (-.246,.424*s,1.668,.134),(-.369,.504*s,1.736,.01)],
              (.967,0,.324),[jet,slate,verm,coat],.811)
        stroke([(.027,.164*s,1.494,.03),(.003,.294*s,1.486,.071),
                (-.106,.401*s,1.574,.033)],verm,n=5)
        spike((.086,.181*s,1.423),(-.193,.497*s,1.567),.054,brass)
    facet([(.311,0,1.348,.077),(.283,0,1.462,.116),(.104,0,1.721,.009)],
          (1,0,.12),[ochre,ash,brass,sun])
    stroke([(.296,.0,1.259,.026),(.327,0,1.349,.044),(.289,.0,1.461,.011)],ruby,n=6)
    piece('head',(.0,.0,1.051))
    for s in sides:
        tracing([(-.066,.194*s,1.426,.056),(-.291,.183*s,1.277,.136),
                 (-.384,.104*s,1.044,.108),(-.6,.163*s,.829,.13),
                 (-.884,.19*s,.658,.006)],ink,slate,(0,s,.143),.027)
        tracing([(-.181,.11*s,1.433,.041),(-.34,.256*s,1.187,.052),
                 (-.641,.337*s,1.033,.068),(-.854,.491*s,1.16,.013)],
                verm,ruby,(0,s,.326),.019)
    piece('tail',(-.116,0,1.331),'head')

def model_48():
    # The dream eater carries its stolen sleep in a jade incense box.
    # A lifted banded snout and short jointed tail move in opposition.
    body([(-.947,.591,.207,.227),(-.771,.621,.403,.404),(-.439,.629,.529,.479),
          (.012,.606,.519,.41),(.329,.633,.438,.418),(.533,.694,.319,.325)],
         lambda i,j:coat if j in [0,1,4] else bone if i>6 else ivory,14)
    for s in sides:
        tracing([(-.306,.198*s,1.079,.307),(-.302,.437*s,.944,.326),
                 (-.361,.552*s,.754,.283),(-.341,.549*s,.47,.216)],
                pine,gold,(.121,s,.741),.029)
        fillet((-.326,.563*s,.72),.13,.147,.033,bronze,'xz',n=12)
        oval((-.326,.571*s,.718),.086,ruby,9,6)
    fillet((.253,0,.653),.452,.471,.083,blood,'yz')
    skirt([(-.29,0,1.009,.241,.233),(-.29,.0,1.138,.32,.311),
           (-.302,.0,1.279,.262,.251),(-.304,.0,1.361,.177,.176)],
          lambda i,j:brass if i%5 else jade,14)
    fillet((-.302,.0,1.28),.284,.277,.052,bronze)
    oval((-.294,.0,1.357),(.153,.151,.123),glaze)
    fillet((-.301,.0,1.451),.141,.141,.047,gold,'yz',n=13)
    piece('core',(-.103,.0,.628))
    for f in sides:
        x=.357 if f==1 else -.612
        for s in sides:
            y=.267*s
            animal_leg(f,s,(x,y,.681),(x-.048*f,y,.386),(x+.029*f,y,.148),
                       .213,slate if f==1 else coat,ink,True)
    oval((.59,0,.761),(.417,.402,.406),slate,14,9)
    body([(.449,.933,.291,.212),(.681,.847,.329,.239),
          (.832,.764,.316,.18),(1.013,.676,.127,.094)],
         lambda i,j:coat if i<7 else parchment,12)
    for s in sides:
        oval((.468,.309*s,1.064),(.11,.167,.177),ice,10,6)
        oval((.518,.341*s,1.037),(.098,.123,.131),ink,9,5)
        eye_cut((.821,.27*s,.799),.087,s,.748)
        stroke([(.941,.083*s,.881,.016),(.821,.243*s,.927,.069),
                (.552,.361*s,1.009,.018)],ivory,n=7)
        stroke([(.762,.291*s,.578,.071),(.894,.362*s,.453,.069),
                (1.063,.379*s,.477,.046),(1.153,.349*s,.599,.007)],frost,n=7,res=3)
    piece('head',(.388,0,.756))
    path=[(.847,.0,.796,.194),(1.078,.0,.696,.126),(1.17,0,.516,.107),
          (1.346,.0,.439,.081),(1.462,.0,.573,.076),(1.423,.0,.664,.103)]
    stroke(path,lambda i,j:mist if j%4 else jet,n=9,res=3)
    fillet((1.417,.0,.658),.098,.108,.028,bronze,n=12)
    oval((1.416,.0,.68),(.071,.084,.021),ink,9,5)
    piece('nose',(.878,.0,.786),'head')
    stroke([(-.732,0,.698,.088),(-.931,0,.854,.094),(-1.076,.0,.713,.051),
            (-1.102,.0,.526,.097),(-1.193,.0,.443,.004)],slate,n=8)
    piece('tail',(-.788,0,.763))
