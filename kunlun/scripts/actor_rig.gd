extends RefCounted
## Local transforms for the editable Blender parts. X is the hand's forward axis.
## Directions use a right-handed XZ map, looking north is -Z.
const BODY=["hero","thighR","footR","armR","skirtR","hairR","sashR","thighL","footL","armL","skirtL","hairL","sashL","blade","spear","scroll"]
const BEAST=["hound","leg-1a-1","leg-1a1","leg1a-1","leg1a1","tail"]
const BIRD=["bird","wing-1","wing1"]
const KING=["king","fist-1","fist1"]
var pivot={}
var parents={}
var pieces={}
var handedness=1
var tip=Vector3.ZERO

func _init(parts: Array):
	for key in parts:
		var part=load("res://assets/mesh/"+key+".res") as ArrayMesh
		assert(part!=null)
		pieces[key]=part
		pivot[key]=part.get_meta("pivot")
		parents[key]=part.get_meta("parent_part")

static func turn(a:float, tilt:float=0., roll:float=0.)->Basis:
	return Basis(Vector3.UP,a)*Basis(Vector3.FORWARD,tilt)*Basis(Vector3.RIGHT,roll)

func child(out:Dictionary,k:String,angle:float=0.,lean:float=0.,bank:float=0.)->void:
	var p=parents[k]
	out[k]=out[p]*Transform3D(turn(angle,lean,bank),pivot[k]-pivot[p])

static func curve(arr:Array,f:float)->float:
	var t=clampf(f,0.,1.)*float(arr.size()-1)
	var i=mini(arr.size()-2,floori(t))
	return lerpf(arr[i],arr[i+1],smoothstep(0.,1.,t-i))

func swordsman(a:float,clip:String,f:float,scale:float=1.34)->Dictionary:
	var t=f*TAU
	var effort=0.0
	var roll=0.
	var twist=0.
	var lean=.027
	var lift=.058+.052*sin(t)
	var sw=-.429
	var counter=.0
	var follow=.0
	var run=0.
	var stride=.0
	var dip=.0
	var turn_speed=.0
	var guard=.0
	match clip:
		"run":
			run=1.
			stride=sin(t)
			lift=-.22+.123*cos(t)
			sw=-.667+.18*stride
			counter=.13*stride
			lean=.246
			twist=-.154*stride
			dip=.038*sin(t*2.)
		"draw","back":
			var s=1. if clip=="draw" else -1.
			sw=-.235+s*curve([-.65,-.94,-1.13,-.91,.19,1.04,1.22,.953,.436,-.061],f)
			lift=curve([.15,.36,.553,.49,.16,-.164,-.29,-.219,.015,.07],f)*(1. if s>0 else -.66)
			twist=s*curve([-.09,-.34,-.46,-.415,.03,.433,.54,.424,.13,.0],f)
			turn_speed=s*curve([-.1,-.24,-.44,-.38,-.06,.54,.49,.341,.123,.0],f)
			effort=curve([.08,.15,.32,.66,1.,.985,.715,.426,.17,.04],f)
			lean=.048+.182*effort
			guard=-turn_speed*.59
			follow=sin(t-1.8)*.24
			dip=.092*effort
		"break":
			sw=curve([-.342,-.615,-.93,-1.07,-1.28,-1.52,-.215,.448,1.03,1.25,.913,.265,-.417],f)
			lift=curve([.091,.27,.568,.92,1.066,.984,.381,-.311,-.49,-.33,-.052,.038,.08],f)
			twist=curve([-.266,-.276,-.44,-.64,-.71,-.622,-.092,.513,.63,.516,.3,.13,0.],f)
			effort=curve([.08,.12,.22,.41,.45,.4,.815,1.,1.,.852,.68,.27,.09],f)
			lean=curve([.091,.16,.203,.0,-.22,-.287,.3,.36,.32,.29,.16,.067,.04],f)
			turn_speed=twist*.94
			follow=.321*sin(t-1.7)
			dip=curve([.0,.12,.19,.115,.02,-.02,.133,.226,.174,.129,.036,.018,0.],f)
		"cast":
			sw=curve([-.29,-.739,-1.14,-1.33,-.591,-.241,.025,.35,.427,.217,-.03,-.397],f)
			lift=curve([.071,.166,.45,.91,1.047,.997,.927,.84,.653,.46,.146,.053],f)
			twist=curve([-.12,-.27,-.536,-.399,.052,.267,.264,.106,.049,.034,.01,.0],f)
			guard=.57*sin(t*.5)
			turn_speed=.42*sin(t+.85)
			effort=.134+.4*sin(t*.5)
			lean=.079+.218*cos(t)
			dip=.102*cos(t)
		"spear":
			effort=curve([.03,.06,.19,.614,1.,1.,.876,.681,.278,.037],f)
			sw=curve([-.28,-.62,-.74,-.54,-.286,-.272,-.31,-.412,-.43,-.351],f)
			twist=curve([-.07,-.26,-.54,-.34,.179,.216,.167,.013,-.09,0.],f)
			lift=curve([-.098,-.216,-.014,.033,.109,.073,.047,-.029,-.121,-.086],f)
			lean=-.068+.381*effort
			guard=-1.046*effort
			follow=.329*effort
			dip=.153*effort
			turn_speed=twist*.699
		"palm":
			effort=curve([.078,.088,.302,.786,1.,.976,.957,.663,.219,.042],f)
			lift=curve([.074,.362,.611,.36,.173,.071,.072,.1,.09,.027],f)
			twist=curve([-.12,-.386,-.61,-.439,.28,.39,.31,.184,-.08,.0],f)
			sw=-1.513+effort*1.069
			lean=-.157+.447*effort
			guard=-1.411*(1.-effort)-.123
			counter=-.31*effort
			follow=.383*effort
			dip=.237*effort
			turn_speed=twist*.943
		"seal":
			effort=curve([.103,.133,.331,.597,.846,.861,.752,.526,.304,.04],f)
			twist=curve([-.05,-.15,-.393,-.25,.053,.191,.377,.269,.092,.0],f)
			lift=curve([.16,.89,1.362,1.14,.638,.374,.164,.066,.01,-.06],f)
			sw=curve([-.374,-.65,-1.18,-.776,-.256,.089,.346,.311,-.167,-.317],f)
			lean=-.093+.221*effort
			guard=.33*effort
			follow=.246*effort
			turn_speed=twist*1.28
		"dash":
			effort=.9
			sw=-1.53+.623*f
			lean=.37+.248*sin(t*.5)
			guard=.42
			lift=-.27+.19*f
			run=.973
			stride=.794-.284*f
			dip=.145
			follow=.481
		"hurt":
			lean=-sin(t*.5)*.34
			sw=-.49-.453*sin(t*.5)
			roll=.22*sin(t*.5)
			dip=.12*sin(t*.5)
	var out={}
	var base=turn(a+twist,lean,roll).scaled(Vector3.ONE*scale)
	var origin=turn(a)*Vector3(.132*effort,0,0)
	out.hero=Transform3D(base,origin)
	var floor_y=999.
	for j in [-1.,1.]:
		var w="L" if j>0. else "R"
		child(out,"thigh"+w,.102*j-twist*.54,-j*stride*.601+effort*(-.456 if j>0. else .309)-.055-.5*dip,j*(.115+effort*.093))
		child(out,"foot"+w,.087*j,maxf(0.,j*cos(t)*run)*.78+.07+dip*.9)
		var tr=out["foot"+w]
		floor_y=minf(floor_y,minf((tr*Vector3(.112,-.499,0)).y,(tr*Vector3(-.183,-.495,0)).y))
	for k in out:
		var tr:Transform3D=out[k]
		tr.origin.y-=floor_y
		out[k]=tr
	for j in [-1.,1.]:
		var w="L" if j>0. else "R"
		var arm=sw*.82+.25 if j<0. else 1.754+.246*sw+.27*stride+guard
		var shoulder=-.136-.642*lift-.208*effort if j<0. else .28-.6*lift+counter
		child(out,"arm"+w,arm,shoulder,j*(.136+.11*effort))
		if j<0:
			child(out,"blade",sw*.569+.062,-.097-lift*.732+effort*.153,.196)
			tip=out.blade*Vector3(1.708,0.,0.)
		child(out,"skirt"+w,-.185*j-.32*twist,.152+.39*run+.157*j*stride+effort*.19,.131*j+turn_speed*.41)
		child(out,"hair"+w,.089*sin(t+j*.18)-turn_speed*.555,.136+.28*run+.056*sin(t*2.)+follow*.468,.082*j+turn_speed*.263)
		child(out,"sash"+w,.268*sin(t+j)+.23*j-.429*turn_speed,.098+.202*run+.089*j*sin(t*2.+j*2.)+follow,.822*j+.429*sin(t)+.35*turn_speed)
	var unused=Transform3D(Basis.IDENTITY,Vector3(0.,-90.,0.))
	out.spear=unused
	out.scroll=unused
	if clip in ["spear","palm","seal"]:
		var grip:Vector3=out.blade.origin
		out.blade=unused
		if clip=="spear":
			out.spear=Transform3D(turn(a+.18*twist,-.15*lift+.018,.436).scaled(Vector3(.887,1.,1.)*scale),grip)
		elif clip=="seal" and f<.57:
			out.scroll=Transform3D(turn(a+.17*twist,-lift,.324).scaled(Vector3.ONE*scale),grip)
	return out

func crowned(bird:bool,a:float,clip:String,f:float)->Dictionary:
	var out=beast(bird,a,clip,f)
	var m="sun_crown" if bird else "moon_crown"
	out[m]=out["bird" if bird else "hound"]
	var transform=Transform3D(Basis().scaled(Vector3.ONE*(1.374 if bird else 1.523)),Vector3.ZERO)
	for id in out:out[id]=transform*out[id]
	return out

func guardian(a:float,clip:String,f:float)->Dictionary:
	var k=sin(TAU*f)
	var wind=curve([.0,.126,.313,.69,.874,.956,1.,.976,.915,.18,.054,.0],f) if clip=="slam" else .0
	var h=curve([.0,.04,.077,.164,.132,.21,.31,.324,.145,-.125,-.09,.0],f) if clip=="slam" else .039+.071*absf(k)
	var lean=.023*k-.131*wind+(.264*smoothstep(.652,.822,f) if clip=="slam" else 0.)
	var out={"king":Transform3D(turn(a,lean,.024*k+.052*wind),Vector3(.0,h,0.))}
	for j in [-1,1]:
		child(out,"fist"+str(j),j*(.12-.27*wind),-.066-.131*sin(f*TAU+j)-2.223*wind,.0)
	return out

func beast(bird:bool,a:float,clip:String,f:float)->Dictionary:
	var out={}
	var t=f*TAU
	var k=sin(t)
	var crouch=sin(f*PI*.5) if clip=="stalk" else 0.
	var fly=sin(f*PI) if clip=="leap" else 0.
	var hurt=sin(f*PI) if clip=="hurt" else 0.
	if bird:
		out.bird=Transform3D(turn(a,-.108-.14*crouch-.176*fly,.431*hurt),Vector3(0.,.108*cos(t-.76),0.))
		for j in [-1,1]:
			child(out,"wing"+str(j),.114*fly,.08*k,(k*.943-.38*crouch+.65*fly)*j)
		return out
	out.hound=Transform3D(turn(a,.032*k+.114*crouch-.125*fly-.197*hurt,hurt*.16),Vector3(0.,.032*absf(k)-.151*crouch+.126*fly,0.))
	for i in [-1,1]:
		for j in [-1,1]:
			var hip=.668*sin(t+.72*i+1.434*j)*(1.-crouch)*(1.-fly)+.045-.363*fly*j
			child(out,"leg"+str(i)+"a"+str(j),0.,hip,.06*i)
	child(out,"tail",.453*sin(t-.431),.252*cos(t)+.316*crouch)
	return out
