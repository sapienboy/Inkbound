extends RefCounted
## Offline joint solver for the 15 Blender constructions. The core rotates about
## its own pivot. Every other transform is evaluated in its parent joint's space.
var type:int
var parts={}
var pose={}
var angles={}
var contacts={}
var variant=0
var progress=.0
var phase=.0
var stride=.0
var sway=.0
var wind=.0
var strike=.0
var hurt=.0
var leap=.0
var lo=.0
var root_shift=Vector3.ZERO
const SIDES=[-1,1]

func _init(id:int):
	type=id

static func orient(a:float,raise:float,roll:float)->Basis:
	return Basis(Vector3.UP,a)*Basis(Vector3.BACK,raise)*Basis(Vector3.RIGHT,roll)

func control(id:String,a:float=.0,raise:float=.0,roll:float=.0,offset:Vector3=Vector3.ZERO,scale_factor:Vector3=Vector3.ONE):
	angles[id]=Transform3D(orient(a,raise,roll).scaled_local(scale_factor),offset)

func joint(id:String)->Transform3D:
	if pose.has(id):return pose[id]
	var part=parts[id]
	var xf:Transform3D=angles.get(id,Transform3D.IDENTITY)
	if part.parent=="":
		xf.origin+=part.pivot+root_shift
	else:
		xf.origin+=part.pivot-parts[part.parent].pivot
		xf=joint(part.parent)*xf
	if contacts.has(id):
		for pt in contacts[id]:
			lo=minf(lo,(xf*pt).y)
	pose[id]=xf
	return xf

func floor_points(id:String,verts:PackedVector3Array):
	var best=INF
	for pt in verts:best=minf(best,pt.y+parts[id].pivot.y)
	if best>.23 or type in [4,8,15,21,23]:return
	var points=[]
	var limits={}
	for pt in verts:
		var h=pt.y+parts[id].pivot.y
		if h>best+.153:continue
		var key=Vector2i(Vector2(pt.x,pt.z)*12.)
		if not limits.has(key) or limits[key].y>pt.y:limits[key]=pt
	for pt in limits.values():points.append(pt)
	contacts[id]=points

func animate(a:float,clip:String,u:float)->Dictionary:
	pose={}
	angles.clear()
	variant=1 if clip.ends_with("2") else 2 if clip.ends_with("3") else 0
	if variant:clip=clip.left(-1)
	progress=u
	phase=u*TAU if clip=="run" else .0
	stride=sin(phase)
	sway=cos(phase)
	wind=smoothstep(.0,.842,u) if clip=="wind" else lerpf(.578,.0,smoothstep(.0,.243,u)) if clip=="act" else .0
	strike=sin((.117+.881*u)*PI) if clip=="act" else .0
	hurt=sin(PI*(.17+.751*u)) if clip=="hurt" else .0
	leap=.0
	lo=INF
	root_shift=Vector3(-.117*hurt,.0,.0)
	match type:
		1:hare()
		2:turtle()
		3:mantis()
		4:lantern()
		5:viper()
		6:spider()
		7:toad()
		8:moth()
		9:rhino()
		10:archer()
		11:treant()
		12:fox()
		13:crab()
		14:vixen()
		15:wyrm()
		16:stele()
		17:leech()
		18:marten()
		19:egret()
		20:wax()
		21:bat()
		22:civet()
		23:beacon()
		24:monk()
		25:scabbard()
		26:clam()
		27:huntsman()
	var spin=orient(a,.0,.0)
	for id in parts:joint(id)
	if is_inf(lo):lo=.0
	for id in pose:
		var xf:Transform3D=pose[id]
		xf.origin.y+=leap-lo
		pose[id]=Transform3D(spin*xf.basis,spin*xf.origin)
	return pose

func hare():
	var hop=maxf(.0,-sway)
	leap=hop*.152
	control("core",.029*stride,.137*stride-.211*wind+.176*strike+.342*hurt,.202*hurt)
	control("head",.082*stride,.116*wind-.14*strike-.071*stride)
	for j in SIDES:
		var ix=str(j)
		control("ear"+ix,.15*j*stride,.237*sin(phase-.76)+.514*wind-.286*strike,.175*j*sway)
		control("heel"+ix,.0,.559*sin(phase+j*.193)+.647*wind-.872*strike,.124*j*wind)
		control("foot"+ix,.0,-.612*sin(phase+.637+j*.16)-.372*wind+.87*strike)
func turtle():
	control("core",.047*stride,.019*sway+.146*wind-.177*strike,.071*stride+.286*hurt)
	control("head",.167*sin(phase-.38),.19*wind+.068*sway+.29*hurt,.0,Vector3(-.286*wind+.214*strike,.0,.0))
	control("tail",.347*sin(phase-.671),-.12*sway)
	for j in SIDES:
		for s in SIDES:
			var f=stride*j*s
			control("foot%d_%d"%[j,s],-.16*f,.382*f+.117*wind,.071*j*f)
func mantis():
	control("core",.097*stride+.259*strike,.051*sway+.19*wind-.331*strike+.241*hurt,.244*hurt)
	control("head",-.167*stride-.377*strike,.134*sway-.198*wind+.221*strike)
	for j in SIDES:
		var ix=str(j)
		var r=strike*(1. if j<0 else .718)
		control("arm"+ix,.213*stride-j*.549*wind+j*.413*r,.188*sway+.812*wind-.349*r,-j*.137*wind)
		control("blade"+ix,.176*j*stride,-.047*stride+.167*wind+.695*r,.235*j*r)
		for s in SIDES:
			control("foot%d_%d"%[j,s],.216*s*stride,.126*stride*j*s,.067*sway*s)
func lantern():
	var k=1.-wind*.118+.117*strike
	control("core",.215*stride,.197*stride-.102*wind,.103*sway+.612*hurt,Vector3.ZERO,Vector3(k,2.-k,k))
	control("silk",.173*stride,-.429*sin(phase-.45)-.531*strike,.301*sway)
	for j in SIDES:
		control("paper"+str(j),.147*sin(phase+j),-.36*sway-.811*strike,.168*stride*j)

func viper():
	control("core",.173*stride-.071*wind,.038*sway,.118*hurt)
	control("neck",-.29*stride,.125*sway+.306*wind-.612*strike+.213*hurt,.117*stride)
	control("head",.238*stride,.115*wind-.049*sway+.196*strike)
	control("tail",-.489*sin(phase+.86),.03*stride+.224*wind)
	control("jaw",.0,-.04-.487*wind-.37*strike+.041*sway)

func spider():
	control("core",.063*stride,-.037*sway-.413*wind+.234*strike,.071*stride+.292*hurt)
	control("head",-.097*stride,.093*sway+.429*wind-.117*strike)
	for s in SIDES:
		for j in 4:
			var q=phase+j*2.84+s*PI*.5
			var k=(1. if j<2 else -1.)
			var f=sin(q)
			var h=maxf(.0,cos(q))
			control("leg%d_%d"%[s,j],s*(.219*f+.113*k*wind),.098*k*h-.037*strike,s*(.162*h+.059*wind-.127*strike))

func toad():
	leap=.119*maxf(.0,-sway)
	control("core",.037*stride,.148*stride-.229*wind+.312*strike,.058*sway+.143*hurt)
	control("head",.036*stride,.269*wind+.112*sway+.238*hurt)
	control("drum",.052*stride,-.183*stride+.25*wind-.411*strike,.09*strike)
	var puff=1.+.073*sway+.586*wind-.163*strike
	control("sac",.0,.152*wind,.0,Vector3.ZERO,Vector3(puff,puff,1.+(puff-1.)*.665))
	for j in SIDES:
		control("rear"+str(j),-.173*j*stride,-.562*stride+.391*wind-.38*strike)
		control("arm"+str(j),.199*j*wind,.641*stride-.131*wind+.348*strike)

func moth():
	control("core",.069*stride,.137*sway+.32*wind-.495*strike,.099*stride+.581*hurt)
	for s in SIDES:
		control("wing"+str(s),s*(.181*stride-.271*wind),.193*sway,s*(.275+1.032*stride+.81*wind-1.243*strike))
		control("lower"+str(s),s*(.142*stride+.398*wind),-.113*sway,s*(.071+.904*sin(phase-.71)+.893*wind-.753*strike))

func rhino():
	control("core",.041*stride,.097*sway-.166*wind+.138*strike+.112*hurt,.055*stride+.202*hurt)
	control("head",.092*sin(phase-.427),.086*stride-.294*wind+.089*strike+.331*hurt)
	control("tail",-.644*stride,.207*sway-.732*strike)
	for j in SIDES:
		for s in SIDES:
			var q=phase+(PI if j*s<0 else .0)+.219*j
			control("foot%d_%d"%[j,s],.034*sin(q),.466*sin(q)-.14*wind+.274*strike*s,.046*cos(q)*j,Vector3(0.,.084*maxf(.0,cos(q)),.0))

# Transport one joint and scale only along its bone. A wrist and two string tips
# meet the same nock, even when the bow tilts or the elbows recoil.
func connect_bone(id:String,rest:Vector3,goal:Vector3,shift:Vector3=Vector3.ZERO):
	var axis=rest.normalized()
	var rotate=Basis(Quaternion(axis,goal.normalized()))
	var stretch=axis*(goal.length()/rest.length()-1.)
	var along=Basis(Vector3.RIGHT+stretch*axis.x,Vector3.UP+stretch*axis.y,Vector3.BACK+stretch*axis.z)
	angles[id]=Transform3D(rotate*along,shift)

func archer():
	control("core",.062*stride,-.054*sway-.017*wind+.075*strike+.125*hurt,.069*stride+.243*hurt)
	control("head",-.118*stride,.038*sway-.092*wind+.123*strike)
	for j in SIDES:
		control("foot"+str(j),-.117*j*stride,.496*j*stride+.218*j*wind)
		control("ribbon"+str(j),.134*sin(phase+.5*j),.131*sway-.193*wind+.363*strike,.193*j*stride)
	var draw=.567*wind+.047
	var pitch=(-.204-.051*sway)*(1.-wind)+.224*strike
	control("arm",.058*stride,pitch,.22*stride-.19*wind-.179*strike)
	var joint0:Vector3=parts.arm.pivot
	var rest:Vector3=parts.hand.pivot
	var wrist=joint0+angles.arm.basis*(rest-Vector3.RIGHT*draw-joint0)
	var elbow:Vector3=parts.forearm.pivot
	var origin:Vector3=parts.sleeve.pivot
	var follow=Vector3(-.722*draw-.228*strike,.144*wind-.091*sway,.122*wind)
	connect_bone("sleeve",elbow-origin,elbow+follow-origin)
	connect_bone("forearm",rest-elbow,wrist-elbow-follow,follow)
	control("hand",.223*wind,.0,.231*stride,wrist-rest)
	for s in SIDES:
		var key="string"+str(s)
		var thread=rest-parts[key].pivot
		connect_bone(key,thread,thread-Vector3.RIGHT*draw)
	var visible=1. if strike<=.0 else .001
	control("arrow",.0,.0,.0,-Vector3.RIGHT*draw,Vector3.ONE*visible)

func treant():
	control("core",.129*stride,.076*sway+.163*wind-.273*strike+.179*hurt,.065*stride+.183*hurt)
	control("crown",-.138*stride,-.062*sway-.188*wind+.367*strike,.068*sway)
	for s in SIDES:
		control("arm"+str(s),s*(.143*sway+.176*wind-.223*strike),s*.486*stride+1.212*wind-.417*strike,s*.375*wind)
		control("claw"+str(s),s*.23*stride,.43*sway-.23*wind-.341*strike)
		for j in SIDES:
			var h=s*j*stride
			control("root%d_%d"%[s,j],-.169*h,.271*h+.173*strike,.065*s*wind,Vector3(.103*h,.161*maxf(.0,s*j*sway),.0))

func fox():
	leap=.162*maxf(.0,-sway)+.26*strike
	control("core",.091*stride+.226*strike,.183*stride-.163*wind+.179*strike+.297*hurt,.086*sway+.274*hurt)
	control("head",-.154*stride-.355*strike,.139*sway+.276*wind-.114*strike,.179*wind)
	control("tail",.431*sin(phase-.572),-.247*sway-.39*wind+.558*strike,.213*stride)
	for s in SIDES:
		control("ear"+str(s),s*.145*stride,-.176*sin(phase+.37)+.207*wind-.341*strike)
		control("ribbon"+str(s),.133*sin(phase+.64*s),-.337*sway-.487*strike,.182*stride)
		control("foot"+str(s),s*.089*stride,.694*sin(phase+.388*s)+.467*strike-.406*wind)
		control("rear"+str(s),s*.086*sway,-.694*sin(phase+.388*s)-.636*strike+.399*wind)

func crab():
	var swell=wind if variant==1 else .0
	var tide=strike if variant==1 else .0
	var shear=wind if variant==2 else .0
	var cross=strike if variant==2 else .0
	control("core",.043*stride-.42*shear+.487*cross,.049*sway-.139*wind+.278*swell+.107*strike-.273*tide,.068*stride+.196*hurt)
	for s in SIDES:
		var side=str(s)
		var delay=s*.197
		var cut=strike if variant==0 else .0
		if variant==0 and strike>.0:
			cut=sin(PI*clampf(.095+.984*progress-delay,.0,1.))
		control("arm"+side,s*(.168*sway+.303*wind-.737*cut-.248*cross+.207*swell),s*.139*stride+.624*wind-.473*cut-.711*tide-.493*cross+.371*swell,.238*s*swell)
		control("palm"+side,-.153*s*stride-.171*s*wind-.401*s*cut,.121*sway+.177*wind-.142*strike,-s*(.147*stride+.591*shear+.384*cut))
		control("pinch"+side,.0,.29+.163*sin(phase+.475*s)+.384*wind-.468*cut-.327*tide-.421*cross)
		control("antler"+side,.074*sway,-.068*stride-.108*strike)
		control("bell"+side,.182*sway,-.453*wind+.404*strike+.384*sin(phase+s),.266*stride)
		for j in 4:
			var q=phase+(PI if s==-1 else .0)+j*2.584
			control("leg%d_%d"%[s,j],.19*sin(q)*s,.093*cos(q),s*(.149*maxf(.0,cos(q))+.072*wind-.074*tide))

func vixen():
	var spiral=wind if variant==0 else .0
	var whirl=strike if variant==0 else .0
	var lotus=wind if variant==1 else .0
	var fire=strike if variant==1 else .0
	var volley=wind if variant==2 else .0
	var dart=strike if variant==2 else .0
	leap=.126*maxf(.0,-sway)+.209*whirl+.273*fire
	control("core",.074*stride-.396*spiral+.498*whirl,.071*stride-.188*spiral+.172*lotus-.136*volley-.22*dart,.048*sway+.162*hurt)
	control("head",-.119*stride+.613*spiral-.388*whirl,.061*sway+.227*lotus-.229*fire+.377*volley-.237*dart,.183*wind)
	for s in SIDES:
		control("ear"+str(s),s*.131*stride,.176*sway+.341*wind-.143*strike)
		control("sash"+str(s),.17*sin(phase+.631*s),-.276*sway-.341*strike,.189*stride+s*.129*wind)
		control("foot"+str(s),s*.145*stride,.568*sin(phase+.284*s)+.241*lotus+.376*whirl-.321*volley)
		control("rear"+str(s),s*.123*sway,-.479*sin(phase+.388*s)-.372*whirl+.223*wind)
	for j in range(-4,5):
		var curl=sin(phase+j*.66)
		var side=j*.25
		var wag=.187*curl-.209*spiral+.189*whirl+.25*side*volley-.215*side*dart
		var sway_angle=.072*sin(phase+.36*j)+.231*spiral-.343*whirl-.269*lotus+.367*fire-.214*volley+.453*dart
		var fold=.039*curl+side*(.226*wind-.194*strike)+.222*spiral-.316*whirl
		control("tail"+str(j),wag,sway_angle,fold)

func wyrm():
	var inhaling=wind if variant==0 else .0
	var breath=strike if variant==0 else .0
	var gather=wind if variant==1 else .0
	var dive=strike if variant==1 else .0
	var coil=wind if variant==2 else .0
	var blaze=strike if variant==2 else .0
	leap=.231+.192*stride+.26*gather-.163*dive+.41*coil-.123*blaze
	control("core",.099*stride-.327*coil+.433*blaze,.07*sway+.111*inhaling-.113*breath+.138*gather-.197*dive,.086*stride+.191*hurt)
	control("neck",-.168*sin(phase-.449)+.263*gather-.231*coil,.114*stride+.246*inhaling-.337*breath+.42*gather-.496*dive+.309*coil-.244*blaze,.176*sway-.265*coil)
	control("head",.178*stride+.251*coil-.184*gather,.074*sway-.142*inhaling+.179*breath-.477*gather+.358*dive+.123*coil+.222*hurt)
	control("jaw",.0,.054+.061*sin(phase+.389)-.204*inhaling-.486*breath-.213*blaze)
	control("tail",.238*sin(phase+.494)+.246*wind-.315*strike,.111*sway+.087*strike,.117*stride-.274*coil)
	control("tailfan",.378*sin(phase+.984)+.462*coil-.363*blaze,.151*sin(phase-.791)+.22*wind,.231*stride)
	for s in SIDES:
		control("whisker"+str(s),.174*sin(phase+s*.623)+.131*s*wind,-.277*sway+.341*breath,.092*stride)
		for j in 2:
			var wave=sin(phase+s*.911+j*PI)
			control("arm%d_%d"%[s,j],.213*s*wave,.314*wave+.611*inhaling-.541*breath+.23*coil-.537*dive,s*(.146*stride+.249*wind))
			control("paw%d_%d"%[s,j],-.182*s*wave,.266*wave-.576*wind+.217*strike,.183*stride)

func stele():
	control("core",.058*stride,.036*sway-.113*wind+.114*strike,.061*stride+.215*hurt)
	control("head",.118*stride,.136*sway-.204*wind+.339*strike)
	control("slab",.043*sway,-.074*stride+.226*wind-.163*strike,.077*stride)
	control("tail",.38*sin(phase+.634),-.122*sway)
	for s in SIDES:
		for j in SIDES:
			control("foot%d_%d"%[s,j],.115*j*stride,.388*j*s*stride-.143*wind,.126*s*sway)

func leech():
	var ripple=.213*stride-.146*wind+.189*strike
	control("core",.169*sway,.078*stride+.049*wind,.173*hurt,Vector3.ZERO,Vector3(1.+ripple,1.-ripple*.754,1.))
	var gape=1.+.296*wind-.19*strike
	control("head",-.19*sway,.141*stride+.41*wind-.613*strike,.184*stride,Vector3.ZERO,Vector3(1.,gape,gape))
	for s in SIDES:
		control("tendril"+str(s),.26*s*stride,.322*sway+.296*wind-.319*strike,s*.361*wind)

func marten():
	leap=.118*maxf(.0,-sway)+.37*strike
	control("core",.061*stride,.224*stride-.416*wind+.331*strike,.215*hurt)
	control("head",-.129*stride,.107*sway-.242*wind+.134*strike)
	control("tail",.415*sin(phase-.413),-.354*stride+.112*wind+.576*strike)
	for s in SIDES:
		control("foot"+str(s),.127*stride,.614*sin(phase+.387*s)+.841*wind+.472*strike)
		control("rear"+str(s),.101*sway,-.654*sin(phase+.341*s)-.416*strike)

func egret():
	control("core",.082*stride,.082*sway+.115*wind-.154*strike,.111*sway+.287*hurt)
	control("neck",-.149*stride,.146*sway+.193*wind-.436*strike)
	control("head",.161*stride,-.195*sway+.165*wind+.267*strike)
	for s in SIDES:
		control("foot"+str(s),.051*s*stride,.625*stride*s-.16*wind,.061*sway)
		control("wing"+str(s),s*(.073*sway-.511*wind),.212*sway,s*(-.85+.275*stride+1.468*wind-.568*strike))

func wax():
	var k=1.+.089*stride+.194*wind-.239*strike
	control("core",.16*stride,.0,.084*stride+.216*hurt,Vector3.ZERO,Vector3(k,2.-k,k))
	control("head",-.161*sway,.084*stride-.412*wind+.191*strike)
	control("wick",.167*stride,.281*sway-.257*wind,.244*stride)
	for s in SIDES:
		control("arm"+str(s),.394*s*sway,.411*s*stride+.946*wind-.281*strike,s*.22*wind)

func bat():
	control("core",.118*stride,.254*sway+.391*wind-.573*strike,.186*stride+.572*hurt)
	for s in SIDES:
		control("wing"+str(s),s*(.281*stride+.227*wind),.176*sway,s*(1.059*stride+.955*wind-1.11*strike))

func civet():
	control("core",.073*stride,.086*sway+.219*wind-.318*strike,.124*stride+.273*hurt)
	control("head",.109*stride,.147*sway-.039*wind-.218*strike)
	control("tail",.313*sin(phase-.376),.144*stride-.311*wind+.415*strike)
	var puff=1.+.076*sway+.413*wind-.317*strike
	control("bag",.0,.041*stride,.173*stride,Vector3.ZERO,Vector3(puff,puff,1.))
	for s in SIDES:
		control("cheek"+str(s),.0,.0,.0,Vector3.ZERO,Vector3.ONE*puff)
		for j in SIDES:
			control("foot%d_%d"%[s,j],.089*j*stride,.517*s*j*stride-.245*wind,.039*j*sway)

func beacon():
	control("core",.441*stride,.152*sway+.182*wind-.313*strike,.137*stride+.449*hurt)
	control("pendant",.261*stride,-.437*sway-.327*strike,.296*stride)
	for j in 6:
		var a=j*TAU/6.
		var open=.123+.162*sin(phase+j*.733)+.547*wind+.872*strike
		angles["petal"+str(j)]=Transform3D(Basis(Vector3.UP,a)*Basis(Vector3.BACK,-open)*Basis(Vector3.UP,-a),Vector3.ZERO)

func monk():pass
func scabbard():pass
func clam():pass
func huntsman():pass
