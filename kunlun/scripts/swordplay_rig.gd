extends RefCounted
## Animated in authoring space, X forward and +Y to the swordsman's left.
## One local pose renders all independent angles. No mirrored weapon hands.
var parts={}
var joints={}
var mats={}
const SCALE=1.34

static func p(x,y,z):return Vector3(x,z,-y)

static func turn(yaw=.0,pitch=.0,roll=.0):
	return Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,pitch)*Basis(Vector3.RIGHT,roll)

func root_at(key,basis,where):
	joints[key]=Transform3D(basis,where)
	return joints[key]

func nested(parent,child_key,basis=Basis.IDENTITY):
	var pose=joints[parent]*Transform3D(basis,parts[child_key].pivot-parts[parent].pivot)
	joints[child_key]=pose
	return pose

func at(parent,point):
	return joints[parent]*(point-parts[parent].pivot)

# Solve the two bone chain in the pole plane. The slight extension near impact
# is taken up along the true bone axis, leaving the boot and pommel rigid.
static func hinge(a:Vector3,b:Vector3,pole:Vector3,upper:float,lower:float)->Vector3:
	var d=a.distance_to(b)
	var f=(b-a)/d
	var base=(d*d+upper*upper-lower*lower)/(2.*d)
	var height=sqrt(maxf(.0029,upper*upper-base*base))
	var outward=(pole-f*pole.dot(f)).normalized()
	return a+f*base+outward*height

static func bone(rest:Vector3,reach:Vector3):
	var a=rest.normalized()
	var q=Quaternion(a,reach.normalized())
	var e=reach.length()/rest.length()-1.
	return Basis(q)*Basis(Vector3.RIGHT+a*(a.x*e),Vector3.UP+a*(a.y*e),Vector3.BACK+a*(a.z*e))

func leg(side,s,x,y,z,angle,pitch):
	var thigh="thigh"+side
	var shin="shin"+side
	var foot="foot"+side
	var leg_origin=at("waist",parts[thigh].pivot)
	var boot=turn(angle,pitch)
	var depth=.0
	for q in parts[foot].sole:depth=maxf(depth,-(boot*q).y)
	var ankle=p(x,y*s,depth+z)
	var f=parts[shin].pivot-parts[thigh].pivot
	var g=parts[foot].pivot-parts[shin].pivot
	var knee=hinge(leg_origin,ankle,p(1.,.48*s,.01),.436,.468)
	root_at(thigh,bone(f,knee-leg_origin),leg_origin)
	root_at(shin,bone(g,ankle-knee),knee)
	root_at(foot,boot,ankle)
	if live:return
	var minimum=INF
	for v in parts[foot].sole:minimum=minf(minimum,(joints[foot]*v).y)
	ground_error=maxf(ground_error,absf(minimum-z))

# Use a vertical pole to keep the hanging cuff below the elbow when bringing
# a hand behind the body. A shortest-arc rotation here flips the cuff inside out.
static func drape(rest:Vector3,reach:Vector3):
	var a=rest.normalized()
	var b=reach.normalized()
	var side_a=a.cross(Vector3.UP).normalized()
	var side_b=b.cross(Vector3.UP).normalized()
	return Basis(reach/rest.length(),side_b.cross(b),side_b)*Basis(a,side_a.cross(a),side_a).transposed()

func arm(side,s,wrist,grip_basis,hand):
	var arm_key="arm"+side
	var shoulder=at("chest",parts[arm_key].pivot)
	var f=p(.318,.13*s,-.284)
	var g=p(.706,.222*s,-.093)-f
	reach_max=maxf(reach_max,shoulder.distance_to(wrist))
	var elbow=hinge(shoulder,wrist,p(-.153,.568*s,-1.),.403,.406)
	var upper=drape(f,elbow-shoulder)
	var lower=drape(g,wrist-elbow)
	var flex=upper.inverse()*lower
	mats[arm_key].set_shader_parameter("forearm",flex)
	mats[arm_key].set_shader_parameter("elbow",f)
	root_at(arm_key,upper,shoulder)
	root_at(hand,grip_basis,wrist)

const Form=preload("res://scripts/swordplay_form.gd")
const TRAVEL=1./(.379*SCALE)
const FEET=["R","L"]
const LOOP=["idle","run","walk","turnL","turnR","menu"]
var contact={}
var grip_error=.0
var ground_error=.0
var reach_max=.0

static func sculpt(v:Vector3):
	return Vector3(v.x,v.z,-v.y)

static func orient(v:Vector3):
	return turn(v.x,v.y,v.z)

# On the planted half of each step, the boot travels back by exactly the
# distance added to Battle.gait, irrespective of speed buffs. Then it lifts,
# rolls through the toe and folds at the knee before the next heel strike.
static func gait(f,s,sprint,bank):
	var phase=fposmod(f+(.5 if s<0 else .0),1.)
	var support=.379 if sprint else .514
	var u=clampf((phase-support)/(1.-support),.0,1.)
	var x=(support*.5-phase+u*u*(3.-2.*u))*TRAVEL
	var up=sin(PI*u)
	var z=up*up*(.316 if sprint else .157)*(1.+.452*cos(PI*u))
	var toe=up*(-.991 if sprint else -.623)*sin(PI*1.46*u)
	var y=.124+bank*s*.037*sin(phase*TAU)+.041*up
	return [x,y,z,s*.091+bank*.119,toe]

func movement(pose,phase,sprint,bank):
	var s=cos(phase*TAU-.317)
	var c=sin(phase*TAU-.317)
	var lift=cos(phase*TAU*2.+.67)
	var swing=1. if sprint else .683
	pose[0]=Vector3(.047,-.027*c+bank*.041,(.898 if sprint else .91)+lift*(.046 if sprint else .021))
	pose[1]=Vector3(-.331+.379*s*swing,-(.253 if sprint else .093)+.042*c,.063*c-bank*.194)
	pose[2]=Vector3((.248 if sprint else .369)+s*.321*swing,-.537-.063*c,1.136+.131*s*swing-.047*c)
	pose[3]=Vector3((-.438 if sprint else -.212)+s*.217,(-.362 if sprint else -.201)+.109*s,.833+.163*c)
	pose[4]=Vector3(.231-.478*s*swing,.413+.099*c,1.154-.195*s*swing-.063*c)
	pose[5]=Vector3(.982+.921*s,-.382-.318*s,.632-.138*c)

# Blend the waist, torso, wrists and boot targets BEFORE solving the arms
# and legs. The weapon and guide hand therefore keep a single common axis.
var live=false
var phase_clock=.0
var stride_cycle=.0
var stride_weight=.0
var course=.0
var transition=1.
var prior=[]
var boot_from={}
var channels=[]
var boots={}
var old_spin=.0
var old_trail=.0
var spin_now=.0
var trail_now=.0
var bank_amount=.0

func begin_change(reset:bool=false):
	prior=[] if reset else channels.duplicate()
	boot_from={} if reset else boots.duplicate()
	old_spin=spin_now
	old_trail=trail_now

func stride_target(side:int,boot:Array)->Array:
	if stride_weight<=.0:return boot
	var step=gait(stride_cycle,side,true,0.)
	var side_speed=sin(course)
	var forward=cos(course)
	var fore=step[0]*forward
	var side_pad=maxf(.061,step[1]+step[0]*side_speed*side*.36)
	var walk=[fore,side_pad,step[2],side*.1+.382*side_speed,step[4]*forward]
	for i in 5:boot[i]=lerpf(boot[i],walk[i],stride_weight)
	return boot

func animate(mode,f):
	joints.clear()
	contact.clear()
	var menu=mode=="menu"
	var running=mode in ["run","walk","turnL","turnR"]
	var sprint=running and mode!="walk"
	var bank=bank_amount if live and running else 1. if mode=="turnL" else -1. if mode=="turnR" else .0
	var pose=Form.sample(mode,f)
	var t=f*TAU
	var breeze=t*(3. if menu else 1.)
	var breath=sin(t*(2. if menu else 1.))
	var effort=.0 if mode in LOOP else sin(PI*f)
	var effort_late=.0 if mode in LOOP else pow(sin(PI*f),2.)
	if running:movement(pose,f,sprint,bank)
	if menu:
		pose[0].z+=.011*breath
		pose[1].x+=.021*breath
		pose[2].z+=.013*sin(t*2.+.53)
		pose[3].y+=.027*sin(t*2.+.16)
		pose[4].z+=.013*sin(t*2.-.23)
		pose[5].z+=.038*sin(breeze+.824)
	elif mode=="idle":
		pose[0].z+=.013*breath
		pose[1].x+=.039*breath
		pose[2].z+=.021*breath
		pose[3].y+=.061*sin(t-.393)
		pose[4].z+=.031*sin(t+.41)
		pose[5].z+=.067*sin(t+.76)
	var lag=Form.sample(mode,fposmod(f-.037,1.) if menu else maxf(.0,f-.127))
	var sweep=clampf(pose[1].x-lag[1].x,-1.,1.)
	var trail=(1. if sprint or mode=="dash" else .53 if running else .68*effort_late)
	var spin=.39*bank+.11*sin(t) if running else sweep
	if menu:trail=.314*absf(sweep)
	if live and not menu:
		# The cloth wave never restarts on a strike or a change of weapon.
		breeze=phase_clock
		breath=sin(phase_clock*.667)
		if transition<1. and not prior.is_empty():
			for channel in 6:
				var start:Vector3=prior[channel]
				var target:Vector3=pose[channel]
				if channel%2==1:
					for axis in 3:target[axis]=start[axis]+angle_difference(start[axis],target[axis])
				pose[channel]=start.lerp(target,transition)
			spin=lerpf(old_spin,spin,transition)
			trail=lerpf(old_trail,trail,transition)
		channels=pose
		spin_now=spin
		trail_now=trail
	var hip=sculpt(pose[0])
	var heading=pose[1].x
	var waist=.479*heading if not running else -.14*cos(t-.317)
	if live and not menu:waist=lerpf(.479*heading,-.14*cos(stride_cycle*TAU-.317),stride_weight)
	var neck_lift=(.083 if menu else .039)+.016*breath-.076*trail
	var head_dir=(-.303+.108*(heading+.84) if menu else .205*heading+.267*bank)
	var hat_tilt=(.114 if menu else .068)-.054*trail
	var right=sculpt(pose[2])
	var left=sculpt(pose[4])
	var weapon=orient(pose[3])
	var support=orient(pose[5])
	var grip="gripR"
	var offhand="signL"
	var tool="blade"
	if mode=="spear":
		# The guide hand slides along the shaft, never off its axis.
		support=weapon*turn(.0,.0,-.88)
		offhand="gripL"
		tool="spear"
		left=right+weapon.x*(.688-.193*effort_late)
	elif mode=="palm":
		tool=""
		grip="palm"
	elif mode=="seal":
		mats.scroll.set_shader_parameter("flow",Vector3(breeze,.0,trail))
		grip="pinch" if f<.373 else "palm"
		tool="scroll" if f<.373 else ""
	root_at("waist",turn(waist),hip)
	root_at("chest",orient(pose[1]),hip+p(.0,.0,.08))
	root_at("head",turn(head_dir,neck_lift),at("chest",parts.head.pivot))
	nested("head","hat",turn(.0,hat_tilt+.009*breath,.033-.078*spin))
	nested("chest","sheath",turn(.0,-.029*breath+.073*spin))
	nested("waist","charm",turn(.0,-.191*trail+.093*breath-.117*spin,.222-.146*spin))
	for i in 2:
		var s=2*i-1
		var side=FEET[i]
		var fore=.296 if menu else .253
		var gap=.188 if menu else .17
		var advance=smoothstep(.439,.539,f) if menu else smoothstep(.064,.342,f)
		var recover=smoothstep(.787,.937,f) if menu else smoothstep(.73,.984,f)
		var lunge=advance-recover if s>0 and (menu or mode not in LOOP and mode not in ["hurt","cast"]) else .0
		var delta=(.147 if menu else .267)*lunge
		var lift=.077*sin(PI*lunge)
		var pitch=.094*sin(TAU*lunge)
		var boot=[fore*s+delta,gap+.031*lunge,lift,s*.31,pitch]
		if running:boot=gait(f,s,sprint,bank)
		elif mode=="dash":boot=[.491*s-.113,.179,.174 if s<0 else .071,.13*s,-.49 if s<0 else .079]
		if live and not menu:
			if mode not in ["dash","hurt"]:boot=stride_target(s,boot)
			if transition<1. and boot_from.has(side):
				for j in 5:boot[j]=lerpf(boot_from[side][j],boot[j],transition)
			boots[side]=boot
		leg(side,s,boot[0],boot[1],boot[2],boot[3],boot[4])
		var sole=at("foot"+side,parts["foot"+side].pivot+p(.051,.0,-.124))
		contact[side]=[sole.x,-sole.z,boot[3],boot[2]]
		var pleat=clampf(.916*boot[0]+.54*boot[2],-.289,.58)
		nested("waist","pleat"+str(s),turn(-.14*s,pleat-.093-.13*trail,.073*s))
		nested("hat","cord"+str(s),turn(.0,-.19-.121*breath-.64*trail,.098*s-.238*spin))
		var kick=.126*boot[0]-.289*boot[2]
		nested("waist","skirt"+side,turn(-.273*heading-.072*s-.211*spin,-.088-.284*trail+kick+.063*sin(breeze+.226*s),.119*s-.173*spin))
		var scarf=turn(.237*s+.093*sin(breeze-.86*s)-.383*spin,-.092*s-.043-.167*trail,.613*s+.178*breath)
		root_at("sash"+side,scarf,at("chest",parts["sash"+side].pivot))
		var hair=turn(.062*s+.063*sin(breeze-1.08*s)-.308*spin,.038-.127*trail+.032*sin(breeze+.411*s),.039*s)
		root_at("hair"+side,hair,at("head",parts["hair"+side].pivot))
		for kind in ["sash","hair","skirt"]:
			mats[kind+side].set_shader_parameter("flow",Vector3(breeze+.281*s,trail,s))
	arm("R",-1,right,weapon,grip)
	arm("L",1,left,support,offhand)
	if tool!="":
		root_at(tool,weapon,right)
		grip_error=maxf(grip_error,joints[tool].origin.distance_to(joints[grip].origin))
	if tool=="spear":
		grip_error=maxf(grip_error,(left-right).cross(weapon.x).length())
	if tool=="blade":
		var swing=turn(.102*sin(breeze),-.257-.163*sin(breeze-.68)-.479*trail,.092-.391*spin)
		root_at("sword_knot",swing,at("blade",parts.sword_knot.pivot))
		mats.blade.set_shader_parameter("flow",Vector3(f,1. if menu else .0,trail))
	for key in parts:
		if not joints.has(key):joints[key]=Transform3D(Basis.IDENTITY,Vector3(0.,-150.,.0))
	return joints
