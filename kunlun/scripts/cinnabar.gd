extends RefCounted
## Ground and airborne ink use the same direction, scale, landing time and
## texel centres. This object owns no creatures, hit tests or gameplay RNG.
const Shapes=preload("res://scripts/splatter.gd")
const Land=preload("res://scripts/district_layout.gd")
const PAINT=preload("res://shaders/cinnabar.gdshader")
const ATLAS=preload("res://assets/swordplay/cinnabar.png")
const LIMIT=184
const FLIGHT=.292
const RED=0
const SOOT=1
const OFF=2

class Mark:
	var id:int
	var row:int
	var pos:Vector2
	var axis:Vector2
	var size:float
	var breadth:float
	var time:float
	var life:float
	var alpha:float
	var height:float
	var pose:Transform3D
	var strong:bool
	func end(i:int)->Vector2:
		var delta=Shapes.tip(row,i)*size
		return pos+axis*delta.x+axis.orthogonal()*delta.y*breadth

var stamps:Array[Mark]=[]
var air:Array[Mark]=[]
var fresh={}
var material:ShaderMaterial
var stained=[]
var step_due=-1.
var stain_left=0
var stain_at=-10.
var droplet:Mark
var style=RED
var last_style=-1

func install(stage):
	var canvas=PlaneMesh.new()
	canvas.size=Vector2(2.,2.)
	# Extra deck vertices keep the ink against the bridge's curved surface.
	canvas.subdivide_depth=3
	canvas.subdivide_width=5
	material=stage.pigment(PAINT,false)
	material.set_shader_parameter("pigment",ATLAS)
	material.set_shader_parameter("bridge",stage.world.BRIDGE)
	material.render_priority=-2
	stage.groups.create(stage,"splash",canvas,material,LIMIT,false)

func reset():
	stamps.clear()
	air.clear()
	fresh.clear()
	stained.clear()
	step_due=-1.
	stain_left=0
	stain_at=-10.
	droplet=null

# A glancing cut sheds only two airborne beads. Neither a guard nor a
# missed sweep should stain the ground. Reserve the trailing pool for kills.
func nick(b):
	if style==OFF or (droplet and b.time-droplet.time<.173):return
	for i in range(b.events.size()-1,-1,-1):
		var e:Dictionary=b.events[i]
		if e.age>.001:break
		if e.name!="hit" or not (e.big or e.id==b.BARE) or e.p.distance_squared_to(b.p)>94.:continue
		for v in b.active:
			if not v.alive or v.kind>=b.ELITE or v.pos!=e.p or v.plated or v.ward>.0:continue
			droplet=Mark.new()
			droplet.row=posmod(e.n,Shapes.ROWS)
			droplet.pos=e.p
			droplet.height=v.eye
			droplet.axis=Vector2.from_angle(e.a)
			droplet.size=.546
			droplet.breadth=.79
			droplet.time=b.time
			return
		break

# Read the existing foot contact. A wet step carries the stain for at most
# three further prints. Running through the river rinses it immediately.
func footprint(stage,b):
	if b.next_step==step_due or b.marks.is_empty():return
	step_due=b.next_step
	var foot=null
	for i in range(b.marks.size()-1,-1,-1):
		var m=b.marks[i]
		if m.age>.017:break
		if m.radius<.21:
			foot=m
			break
	if not foot:return
	var water=b.chapter%6 not in [0,5] and stage.layout.zone_at(b.chapter,foot.p) in [Land.SHALLOW,Land.RIVER]
	if water or b.time-stain_at>2.14:stain_left=0
	if style!=OFF and not water:
		for j in range(stamps.size()-1,-1,-1):
			var m:Mark=stamps[j]
			var age=b.time-m.time
			if age>1.42:break
			if age<.049 or foot.p.distance_squared_to(m.pos)>1.48:continue
			var from=foot.p-m.pos-m.axis*m.size*.129
			var local=Vector2(from.dot(m.axis),from.dot(m.axis.orthogonal())*1.49/m.breadth)
			if local.length_squared()<.21*m.size*m.size:
				stain_at=b.time
				stain_left=4
				break
	if stained.size()>=20:stained.pop_front()
	stained.append([b.time,foot.p,foot.a,stain_left])
	stain_left=maxi(0,stain_left-1)

func draw_steps(stage,now:float):
	for j in range(stained.size()-1,-1,-1):
		var step:Array=stained[j]
		var age=now-step[0]
		if age>=3.92:
			stained.remove_at(j)
			continue
		var p:Vector2=step[1]
		if p.distance_squared_to(stage.eye)>266.:continue
		var dir=Vector2.from_angle(step[2])
		var tint=step[3] if style!=OFF else 0
		var pigment=Color("711a24") if tint and style==RED else Color("112031")
		var k=(.267+.129*tint)*(1.-smoothstep(.72,3.92,age))
		stage.mark(p+dir*.056,Vector2(.182,.098),step[2],k,pigment)
		if tint:stage.mark(p-dir*.118,Vector2(.084,.071),step[2],k*.86,pigment)

func remember(stage,b,dt:float):
	if style==OFF:return
	# A kill event can be culled by the crowded-scene FX limit. The body's
	# exit speed and time survive. Count the death once, never a hit, a
	# decoy, or an enemy returning to the reserve offscreen.
	for v in b.mobs:
		if v.dying<=.0 or v.hp>0 or v.gone or v.kind==b.KING or v.dying>dt+.002 or fresh.has(v.id):continue
		if v.pos.distance_squared_to(b.p)>570.:continue
		var mark=Mark.new()
		var speed=v.velocity.length()
		mark.strong=v.kind==b.ELITE or v.elite_mark
		mark.id=v.id
		mark.row=posmod(5*v.id+roundi(v.phase*79.),Shapes.ROWS)
		mark.axis=v.velocity/speed if speed>.0001 else Vector2.from_angle(v.yaw+PI)
		var shift=maxf(.0,v.dying-.001)
		mark.pos=v.pos-v.velocity*shift
		mark.height=clampf(v.eye,.43,1.77)
		mark.time=b.time-shift
		var floor_kind=stage.layout.zone_at(b.chapter,mark.pos)
		var wet=floor_kind in [Land.RIVER,Land.SHALLOW] and b.chapter%6 not in [0,5]
		var dry=8.6 if b.chapter%6 in [0,5] else 6.7 if floor_kind==Land.ROAD else 5.76
		mark.life=(1.34 if wet else dry)*(.84+.037*(mark.row%7))
		var stroke=clampf((speed-4.4)/8.6,.0,1.)
		var body=clampf(v.size,.7,1.34)
		var grit=.61+.039*posmod(7*v.id+mark.row,11)
		mark.alpha=(.63 if wet else .95 if mark.strong else .904)*(.7+.3*grit)
		mark.size=.38+body*.22+stroke*.49+grit*.21
		mark.breadth=.74+grit*.39-stroke*.246
		if v.kind==b.CROW:
			mark.size*=.91
			mark.breadth*=.78
		if mark.strong:
			mark.size*=1.29
			mark.breadth*=1.19
		if floor_kind==Land.BRIDGE:mark.size*=.82
		var basis=Basis(Vector3.UP,mark.axis.angle()).scaled_local(Vector3(mark.size,1.,mark.size*mark.breadth))
		mark.pose=Transform3D(basis,Vector3(mark.pos.x,.044,-mark.pos.y))
		if stamps.size()>=LIMIT:
			var old:Mark=stamps.pop_front()
			fresh.erase(old.id)
		fresh[v.id]=true
		stamps.append(mark)

func draw(stage,now:float,mode:int):
	air.clear()
	if not stage.reduced:draw_steps(stage,now)
	if style==OFF:return
	if droplet and not stage.reduced and now-droplet.time<.211:air.append(droplet)
	if stamps.is_empty():return
	if last_style!=style:
		last_style=style
		material.set_shader_parameter("soot",style==SOOT)
	material.set_shader_parameter("feet",stage.motion.hero)
	var light=stage.reduced or mode==2
	var limit=41 if light else LIMIT if mode==1 else 116
	var spray=0 if stage.reduced else 4 if mode==2 else 17 if mode==1 else 10
	var shown=0
	for i in range(stamps.size()-1,-1,-1):
		var m:Mark=stamps[i]
		var age=maxf(.0,now-m.time)
		if age>m.life:
			fresh.erase(m.id)
			stamps.remove_at(i)
			continue
		if shown>=limit:continue
		var diff=m.pos-stage.eye
		if absf(diff.x)>22. or absf(diff.y)>26.:continue
		# Feather the oldest few marks when the budget fills rather than
		# leaving an abrupt trail of disappearing stains.
		var edge=clampf((limit-shown)*.08333,.0,1.)
		var reserve=1.-.34*smoothstep(.12,.8,age)*smoothstep(19.,73.,float(shown))
		var alpha=m.alpha*edge*reserve*(.73 if light else 1.)
		if age<FLIGHT and air.size()<spray:air.append(m)
		var elapsed=maxf(.32,age) if stage.reduced else age
		stage.groups.place("splash",m.pose,Color(m.row,elapsed,age/m.life,alpha))
		shown+=1

static func along(m:Mark,target:Vector2,t:float)->Vector2:
	return m.pos.lerp(target,t)

static func altitude(m:Mark,i:int,t:float)->float:
	var height=.184+.081*((m.row+i*3)%5)
	return (m.height+4.*height*t)*(1.-t)

func spray(f):
	if style==OFF or f.small or air.is_empty():return
	var soot=style==SOOT
	var stain=f.INK if soot else Color("42131d")
	var vein=f.LAGOON if soot else Color("9f2424")
	var glimmer=f.JADE if soot else Color("ec4b30")
	var remain=8 if f.urgent or f.simple else 52 if f.lavish else 21 if f.dense else 32
	var rays=2 if f.simple else 6 if f.lavish else 3 if f.dense or f.urgent else 5
	for m:Mark in air:
		var age=f.t-m.time
		if age<.0 or age>FLIGHT:continue
		var start=f.project(m.pos,m.height)
		if not f.visible_point(start,61.):continue
		for i in (2 if m==droplet else rays):
			var end=m.end(i)
			var u=age/Shapes.landing(m.row,i)
			if u<.0 or u>=1.:continue
			var tail=maxf(.0,u-(.353 if i<=1 else .22)*(1.34-.83*u))
			var a=f.project(along(m,end,tail),altitude(m,i,tail))
			var z=f.project(along(m,end,u),altitude(m,i,u))
			var dir=(z-a).normalized() if a!=z else Vector2(m.axis.x,-m.axis.y*f.d).normalized()
			var size=clampf(m.size*(2.23 if i==0 else 1.51 if i<3 else .89)*f.pp*.05,.74,3.1)
			var k=(.77 if f.dense else .958)*(.65 if f.urgent else 1.)
			var nose=z+dir*size*1.34
			if i==0 and not f.dense and not f.urgent:
				f.brush(a-dir*6.,nose,size*1.49,f.fade(stain,k*.92),m.row,2)
			f.splinter(a-dir*1.9,nose,size*1.138,f.fade(stain,k),.74)
			f.splinter(a,nose,size*.81,f.fade(vein,k),.79)
			if i<2 and not f.dense:
				var at=z-dir.orthogonal()*size*.49
				f.splinter(at-dir*(size*1.2),at+dir*size,size*.429,f.fade(glimmer,k),.69)
			remain-=1
			if remain<=0:return
