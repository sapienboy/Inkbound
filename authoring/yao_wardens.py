"""The three challengers of the outer range. X is forward. Z is up.
All paint and geometry is authored here in Blender's local mesh coordinates.
The rotating fittings are separate pieces so anticipation has a silhouette.
"""
def model_34():
    # A temple lion carrying a clapper bell in a lacquered yoke. The flank
    # rune plates are pinned to the ribs, leaving the heavy paws free.
    body([(-1.25,1.07,.18,.23),(-1.,1.06,.53,.51),(-.45,1.12,.586,.534),
          (.13,1.14,.63,.587),(.65,1.215,.666,.715),(.98,1.178,.427,.511)],slate,20)
    for s in sides:
        for k in range(5):
            x=.437-.283*k
            oval((x,.52*s,1.31),(.28,.129,.341),bronze if k%2 else ochre)
            stroke([(x+.19,.603*s,1.425),(x,.692*s,1.227),(x-.1,.57*s,1.029)],gold,.035)
        stroke([(-.946,.56*s,1.162),(-.841,.683*s,1.782),(-.62,.618*s,1.946),
                (.151,.601*s,1.92),(.386,.663*s,1.423)],auburn,.084)
        for x in [-.757,.065]:
            oval((x,.682*s,1.718),.084,sun)
    piece('core',(.0,0,1.123))
    # Hollow flared lip, twin ridges, bosses and the hanging tongue.
    skirt([(-.364,0,1.649,.72,.712),(-.364,0,1.78,.71,.705),(-.364,0,1.981,.58,.58),
           (-.364,0,2.45,.51,.512),(-.364,0,2.59,.36,.379),(-.364,0,2.64,.187,.2)],ochre,26)
    for z,r,c in [(1.68,.736,gold),(1.73,.722,ash),(1.817,.665,sun),(2.017,.594,ink),
                  (2.081,.575,gold),(2.404,.53,gold),(2.51,.473,bronze)]:
        ring((-.364,0,z),r,r,.044,c)
    for k in range(14):
        a=tau*k/14
        p=(-.364+.555*cos(a),.555*sin(a),2.26)
        oval(p,.08,ash)
        oval((p[0]+.029*cos(a),p[1]+.029*sin(a),p[2]+.023),.051,sun)
        stripe([(-.364+.64*cos(a-.146),.64*sin(a-.146),1.88),
                (-.364+.623*cos(a),.623*sin(a),1.979),
                (-.364+.64*cos(a+.146),.64*sin(a+.146),1.88)],auburn,.029)
    ring((-.364,0,2.681),.178,.231,.068,gold,'yz')
    piece('bell',(-.364,0,2.646))
    oval((1.047,0,1.45),(.684,.709,.71),auburn,21,14)
    oval((1.312,0,1.571),(.506,.579,.475),ochre)
    for s in sides:
        # Folded ears, temple curls, ivory tusks and a split brow ridge.
        plume([(1.071,.427*s,1.821,.09),(.924,.648*s,2.08,.212),(.768,.694*s,2.312,.016)],(1,0,0),ruby,gold)
        for j in range(7):
            a=-1.22+.409*j
            x=1.066-.104*cos(a); y=s*(.36+.336*cos(a)); z=1.501+.657*sin(a)
            col=bronze if j%2 else auburn
            oval((x,y,z),(.296,.207,.235),col)
            stroke([(x+.231,y+s*.184*cos(k*.78),z+.186*sin(k*.78)) for k in range(8)],gold,.039,6)
        brow_eye((1.682,s*.333,1.701),.135,s,.058)
        plume([(1.834,.071*s,1.848,.032),(1.69,s*.316,1.945,.14),(1.412,s*.58,2.067,.089),
               (1.183,s*.79,2.149,.01)],(1,0,.24),gold,sun)
        oval((1.651,.214*s,1.415),(.269,.273,.176),chalk)
        spike((1.749,.269*s,1.42),(1.828,.22*s,1.131),.09,sun)
        stroke([(1.674,.31*s,1.4),(1.683,.68*s,1.386),(1.401,.84*s,1.575)],gold,.033)
        horn=[(1.125,.256*s,1.93,.143),(.94,.426*s,2.292,.14),(.64,.486*s,2.488,.073),(.57,.4*s,2.718,.004)]
        stroke(horn,chalk,.06,10,3)
    oval((1.827,.0,1.506),(.167,.201,.119),ink)
    oval((1.863,.0,1.56),(.09,.15,.037),gray)
    spike((1.497,.0,1.893),(1.44,.0,2.416),.119,flame)
    piece('head',(.779,0,1.447))
    oval((1.57,0,1.224),(.321,.39,.124),ash)
    for s in sides:spike((1.72,s*.338,1.209),(1.884,s*.354,1.467),.061,chalk)
    ring((1.943,.0,1.245),.176,.177,.034,gold,'yz')
    piece('jaw',(1.329,0,1.295),'head')
    for s in sides:
        for fore in sides:
            x=.641 if fore>0 else -.8
            y=.467*s
            bend=x+(-.262 if fore<0 else .142)
            stroke([(x,y,1.246,.242),(bend,y,.754,.31),(x,y,.34,.173)],slate,.2,12,3)
            for z in [.388,.512]:ring((x,y,z),.236,.218,.057,gold)
            oval((x+.104,y,.21),(.371,.273,.206),auburn)
            for j in [-1,0,1]:
                oval((x+.279,y+.141*j,.123),(.188,.108,.122),bronze)
                spike((x+.363,y+.138*j,.114),(x+.548,y+.16*j,.059),.077,chalk)
            piece('foot%d_%d'%(fore,s),(x,y,1.171))
    stroke([(-1.081,0,1.16,.144),(-1.641,0,1.285,.12),(-1.83,0,1.941,.086),(-1.619,0,2.141,.136)],gold)
    for s in [-1,0,1]:
        pennon([(-1.78,0,1.79,.06),(-1.816,s*.192,2.094,.164),(-1.48,s*.203,2.445,.046),
                (-1.567,s*.262,2.634,.001)],ruby,sun,(0,1,0))
    piece('tail',(-1.033,.0,1.13))

def model_35():
    # A crescent-tailed kite, bronze-edged flight feathers unfolding in
    # pairs from the shoulder. Wing tip arcs correspond to the returning cut.
    teal='3C9798'
    deep='13374C'
    body([(-1.13,1.17,.092,.093),(-.74,1.28,.397,.302),(-.09,1.376,.511,.483),
          (.53,1.492,.363,.411),(.84,1.603,.263,.268)],deep,18)
    oval((.31,.0,1.369),(.571,.423,.441),pearl,18,11)
    for s in sides:
        for i in range(4):
            x=.349-.228*i
            pennon([(x+.24,s*.321,1.595,.061),(x,s*.463,1.423,.122),
                    (x-.364,s*.397,1.262,.012)],moon if i%2 else teal,deep,(0,s,.1))
    ring((.533,.0,1.506),.419,.419,.047,gold,'yz')
    oval((.61,.0,1.171),(.096,.131,.15),ruby)
    piece('core',(.0,.0,1.421))
    oval((.792,.0,1.843),(.421,.381,.424),chalk,18,11)
    for s in sides:
        pennon([(.971,.219*s,1.976,.091),(.752,.332*s,1.917,.182),(.367,.39*s,1.879,.068),
                (.023,.353*s,1.941,.001)],deep,blue,(0,s,.26))
        brow_eye((.998,.295*s,1.982),.102,s,.043)
        pennon([(1.201,.042*s,2.05,.036),(.982,.312*s,2.166,.089),(.682,.352*s,2.333,.097),
                (.211,.344*s,2.441,.001)],gold,sun,(0,s,.6))
        stroke([(.662,.196*s,2.069,.083),(.247,.301*s,2.359,.095),(-.236,.433*s,2.471,.046),
                (-.591,.527*s,2.603,.006)],ruby,.0,7,4)
    body([(1.,1.887,.193,.094),(1.184,1.882,.212,.181),(1.392,1.866,.118,.129),
          (1.512,1.749,.048,.095),(1.496,1.614,.009,.011)],gold,13)
    stroke([(1.165,.0,1.78,.107),(1.321,.0,1.718,.096),(1.476,.0,1.71,.017)],ink)
    piece('head',(.573,.0,1.634))
    for s in sides:
        stroke([(.14,.314*s,1.511,.189),(.221,.986*s,1.726,.209),(.561,1.678*s,1.957,.138),
                (.282,2.391*s,2.174,.064),(-.229,2.954*s,2.461,.017)],deep,.0,10,3)
        # Three vanes overlap each quill, connecting the carpus to the tip.
        for j in range(11):
            f=j/10.; x=.211+.27*sin(f*pi)
            y=.379+1.811*f; z=1.527+.438*f
            end=(x-.953-.552*sin(f*pi)-.56*f,y+.249+f*.584,z+.274*f-.489*(1.-f))
            t=(end[0],s*end[1],end[2])
            shaft=[(x,y*s,z,.067),(x-.31,(y+.136)*s,z-.034,.239),
                   (x-.783,(y+.258+.25*f)*s,z+.286*f-.266,.215),(*t,.003)]
            pennon(shaft,[deep,blue,teal][j%3],moon if j%3==2 else deep,(0,0,1))
            stripe([(x-.059,(y+.019)*s,z+.064),(x-.518,(y+.204)*s,z+.026),t],sun if j%4==1 else pearl,.019,5)
            pennon([(x+.043,y*s,z+.092,.051),(x-.176,(y+.121)*s,z+.116,.143),
                    (x-.613,(y+.346)*s,z-.021,.007)],chalk if j%3 else moon,teal)
        # The polished outer hook, not a rigid floating sword.
        pennon([(.152,.452*s,1.74,.031),(.435,1.327*s,1.938,.124),(.578,1.969*s,2.142,.149),
                (.167,2.709*s,2.333,.142),(-.598,3.08*s,2.499,.078),(-1.198,3.153*s,2.626,.004)],chalk,teal)
        stripe([(.172,.481*s,1.826),(.414,1.386*s,2.026),(.519,1.871*s,2.216),(.157,2.741*s,2.394)],gold,.042,7)
        oval((.387,1.416*s,2.072),(.125,.162,.115),ruby)
        piece('wing'+str(s),(.098,.299*s,1.522))
        # Curled talons sit below the breast, free of the tail.
        stripe([(.18,.197*s,1.34),(-.042,.295*s,.989),(.223,.322*s,.765)],gold,.069,9)
        for j in [-1,0,1]:
            stroke([(.214,.322*s,.771,.067),(.386,.324*s+j*.079,.71,.052),
                    (.473,.32*s+j*.121,.636,.021),(.398,.329*s+j*.118,.591,.003)],bronze)
        piece('claw'+str(s),(.158,.197*s,1.301))
    for i in range(-2,3):
        w=i*.384; col=teal if i%2 else moon
        pennon([(-.568,.0,1.38,.1),(-1.166,w*.316,1.364,.188),(-1.89,w*.88,1.641,.177),
                (-2.613+.46*abs(i),w*1.35,1.78+.315*abs(i),.003)],col,deep)
    for s in sides:
        pennon([(-.486,.191*s,1.392,.047),(-1.299,.45*s,1.064,.09),(-1.932,.712*s,.972,.074),
                (-2.537,.884*s,1.252,.004)],ruby,gold)
    piece('tail',(-.486,.0,1.293))

def model_36():
    # Magistrate with a star dial. The yoke carries the dial and its spokes;
    # the two broad sleeves hold opposite stones at their fingertips.
    midnight='202342'
    lilac='81719B'
    silk='EEE4CF'
    skirt([(-.144,0,.269,.652,.71),(-.081,0,.53,.678,.668),
           (.0,0,1.29,.408,.437),(.0,0,1.603,.273,.31)],midnight,24)
    for i in range(14):
        a=i*tau/14.
        def petal(z,r):return (.974*r*cos(a)-.114*(1.-z),r*sin(a),z)
        pennon([(*petal(1.44,.316),.056),(*petal(.784,.597),.141),
                (*petal(.427,.716),.161),(*petal(.177+.09*cos(a*4.),.768),.026)],
               lilac if i%3==2 else slate,gold if i%2 else midnight,(cos(a),sin(a),0))
    for s in sides:
        oval((.076,.218*s,.167),(.361,.147,.16),ink)
        spike((.271,.221*s,.151),(.569,.221*s,.197),.063,gold)
    piece('core',(0,0,1.322))
    skirt([(.0,0,1.204,.411,.463),(.0,0,1.434,.312,.412),(-.049,0,2.053,.462,.697),
           (.0,0,2.177,.294,.343)],midnight,20)
    for z in [1.32,1.43]:ring((.0,0,z),.423,.473,.047,gold)
    oval((.43,0,1.368),(.081,.204,.163),ruby)
    for s in sides:
        stripe([(.051,s*.491,2.157),(.361,s*.315,1.913),(.451,.0,1.621),(.367,-.238*s,1.389)],silk,.08,8)
        stripe([(.136,s*.463,2.181),(.413,s*.351,1.937),(.479,.0,1.623)],gold,.027,6)
        plume([(.042,s*.391,2.112,.121),(.059,s*.726,2.129,.273),(-.13,s*.996,2.197,.178),
               (-.443,s*1.161,2.383,.012)],(0,.17,1),gold,bronze)
        pennon([(.419,.21*s,1.341,.093),(.662,.376*s,1.119,.137),(.589,.464*s,.755,.17),
                (.691,.366*s,.296,.001)],ruby,gold,(1,.0,0))
    piece('mantle',(0,0,1.375))
    # Lacquer veil with calligraphic eye slits and articulated jade crown.
    oval((-.087,0,2.418),(.403,.412,.427),ink,16,11)
    oval((.194,0,2.444),(.258,.339,.374),pearl,18,13)
    for s in sides:
        stripe([(.443,.032*s,2.459),(.423,.114*s,2.513),(.333,.242*s,2.554)],midnight,.052)
        oval((.438,.136*s,2.503),(.038,.068,.038),ruby)
        stroke([(.36,.223*s,2.442),(.393,.154*s,2.323),(.353,.111*s,2.218)],ruby,.023)
        stroke([(.011,.29*s,2.419,.144),(-.145,.411*s,2.05,.154),(-.491,.432*s,1.58,.077),(-.885,.474*s,1.372,.007)],ink)
        spike((-.031,.366*s,2.768),(-.241,1.049*s,2.994),.092,gold)
        tassel((-.187,.908*s,2.982),.88,-1)
    skirt([(0,0,2.69,.428,.429),(0,0,2.861,.463,.41),(-.107,0,3.177,.31,.252)],ink)
    ring((0,0,2.773),.46,.441,.061,gold)
    spike((.317,0,2.81),(.237,0,3.449),.114,sun)
    oval((.471,0,2.849),(.082,.118,.118),ruby)
    piece('head',(.0,0,2.204),'mantle')
    # Sighting ring with alternating ivory and ink Go stones.
    for r,c,thick in [(1.428,bronze,.081),(1.32,sun,.027),(1.121,gold,.043),(.927,lilac,.025)]:
        ring((-.635,0,2.032),r,r,thick,c,'yz',48)
    for i in range(16):
        a=i*tau/16.; y=cos(a);z=sin(a)
        stripe([(-.64,y*.89,2.032+.89*z),(-.64,y*1.51,2.032+1.51*z)],gold,.024)
        if not i%2:
            oval((-.64,y*1.416,2.032+z*1.416),(.086,.148,.148),gold)
            oval((-.568,y*1.416,2.032+z*1.416),(.078,.115,.115),chalk if i%4 else ink)
        else:
            spike((-.635,1.415*y,2.032+1.415*z),(-.635,1.703*y,2.032+1.703*z),.097,sun)
    piece('wheel',(-.635,.0,2.032),'mantle')
    for s in sides:
        stroke([(.0,.517*s,1.93,.282),(.259,.768*s,1.647,.371),(.686,.91*s,1.737,.423)],slate,.2,14,3)
        ring((.643,.889*s,1.719),.398,.41,.072,gold,'yz')
        for j in range(3):
            y=s*(.634+.18*j)
            pennon([(.356,y,1.682,.127),(.23,y,1.161,.179),(-.134,y,.914,.102),
                    (-.409,y,.617+j*.06,.007)],lilac if j==1 else midnight,bronze,(1,0,0))
        oval((.852,.942*s,1.811),(.259,.172,.109),chalk)
        for j in range(4):
            y=.944*s+(j-1.5)*.073
            stripe([(.951,y,1.807),(1.095,y,1.861),(1.187,y,1.966)],pearl,.037)
        piece('sleeve'+str(s),(.094,.531*s,1.916),'mantle')
        oval((1.022,.942*s,2.184),(.239,.239,.196),chalk if s>0 else ink,20,12)
        ring((1.022,.942*s,2.186),.251,.251,.029,bronze if s>0 else sun)
        ring((1.022,.942*s,2.229),.229,.229,.023,gold)
        piece('pearl'+str(s),(1.022,.942*s,2.184),'sleeve'+str(s))
