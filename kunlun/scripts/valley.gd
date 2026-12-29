extends RefCounted
## The 2.5-D battle plane uses x east and y north. 3-D placement is (x, height, -y).
## Collisions are evaluated in the same coordinates by every fixed step.
const LIMIT=71.
const BRIDGE=Vector2(-.94,19.5)
const RAIL=3.36
const PETAL=Vector2(48.,-12.)
const SHELTERS=[Vector2(43.,-4.6), Vector2(-28.,50.),Vector2(18.,-41.)]
const GIFTS=["听雪台","出招速度 +10%","伤害 +12%","脱险三秒后每秒回血 1 点","绝式蓄气 +20%","受伤减免 10%","招式范围 +12%","移速 +12%"]
const EMPTY=[]
class Pillar:
	var kind:String
	var p:Vector2
	var size:Vector2
	var high:float
	var circle:bool
	var side:Vector2
	var forward:Vector2
	var radius:float
	var a:float
	func _init(tag:String,centre:Vector2,extents:Vector2,angle:float,height:float,is_round:bool):
		kind=tag
		p=centre
		size=extents
		a=angle
		high=height
		circle=is_round
		side=Vector2.from_angle(angle)
		forward=Vector2(-side.y,side.x)
		radius=size.x if circle else size.length()

	func correction(point:Vector2,r:float)->Vector2:
		var diff=point-p
		var d=diff.length_squared()
		if d>=(radius+r)*(radius+r)-.0000001:
			return Vector2.ZERO
		if circle:
			return diff*((r+radius+.0003)/sqrt(d)-1.) if d>.0000001 else side*(r+radius+.0003)
		var x=diff.dot(side)
		var y=diff.dot(forward)
		var v=Vector2(x-clampf(x,-size.x,size.x),y-clampf(y,-size.y,size.y))
		d=v.length_squared()
		if d>=r*r-.0000001:
			return Vector2.ZERO
		if d<.0000001:
			if size.x-absf(x)<size.y-absf(y):
				return side*((size.x+r+.0003)*(1. if x>=0 else -1.)-x)
			return forward*((size.y+r+.0003)*(1. if y>=0 else -1.)-y)
		return (side*v.x+forward*v.y)*((r+.0003)/sqrt(d)-1.)
var names=[]
var sites:Array[Vector2]=[]
var props=[]
var pillars:Array[Pillar]=[]
var grid={}
var sections={}
var gates=[]
var high_rocks=[]
var lamps:Array[Vector2]=[]
var thinned=[]
var nearest=0

func terrain(pos:Vector2)->float:
	var d=pos-BRIDGE
	if absf(d.x)<=3.44 and absf(d.y)<6.:
		return 1.38*(1.-d.y*d.y/36.)
	return 0.

func xyz(pos:Vector2,lift:float=0.)->Vector3:
	return Vector3(pos.x,terrain(pos)+lift,-pos.y)

func _clearance(p:Vector2,tag:String)->bool:
	var d=(p-BRIDGE).abs()
	if d.x<5.12 and d.y<6.37 and tag!="gate":
		return true
	if tag in ["cedar","plum","canopy"]:
		for tree in thinned:
			if tree.distance_squared_to(p)<.16:return true
	for at in SHELTERS:
		if p.distance_squared_to(at)<13.8:
			return true
	return false

func _init():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://assets/valley.json"))
	for row in data.sites:
		names.append(row[2])
		sites.append(Vector2(row[0],row[1]))
	var grove=[]
	for item in data.props:
		var p=Vector2(item[1],item[2])
		if item[0] in ["cedar","plum","canopy"]:
			var skip=false
			for q in grove:
				if p.distance_squared_to(q)<47.0: skip=true
			for q in SHELTERS:
				if p.distance_squared_to(q)<49.:skip=true
			if skip:thinned.append(p)
			else:grove.append(p)
	for item in data.props:
		var p=Vector2(item[1],item[2])
		if not _clearance(p,item[0]):
			add_prop(item[0],p,item[3],item[4])
	for o in data.blocks:
		var p=Vector2(o.x,o.y)
		if not _clearance(p,o.kind):
			add_block(Pillar.new(o.kind,p,Vector2(o.w,o.d),atan2(o.sin,o.cos),o.h,o.round))
	add_prop("bridge",BRIDGE,0.,1.)
	for s in [-1.,1.]:
		var loc=BRIDGE+Vector2(s*RAIL,0.)
		for j in range(-5,6):
			var p=loc+Vector2(0,j)
			add_block(Pillar.new("rail",p,Vector2(.184,.501),0.,1.131+terrain(p),false))
		for j in [-1.,1.]:
			var p=loc+Vector2(0.,6.*j)
			add_block(Pillar.new("lamp",p,Vector2(.231,.462),0.,2.491,false))
			lamps.append(p)
	for loc in SHELTERS:
		add_prop("pavilion",loc,PI/6,1.)
		add_block(Pillar.new("pavilion",loc,Vector2(2.37,2.37),0.,5.64,true))
		lamps.append(loc+Vector2(1.6,-1.75))
		lamps.append(loc+Vector2(-1.6,-1.75))

func add_prop(tag:String,p:Vector2,a:float,s:float):
	var row=[tag,p,a,s]
	props.append(row)
	if tag=="gate":
		gates.append(row)
	if tag=="lamp":
		lamps.append(p)
	if tag=="deity":
		high_rocks.append(row)
	var k=Vector2i((p/8.).floor())
	if not sections.has(k):
		sections[k]=[]
	sections[k].append(row)

func add_block(ob:Pillar):
	pillars.append(ob)
	var r=Vector2.ONE*(ob.radius+1.72)
	var lo=Vector2i(((ob.p-r)/4.).floor())
	var hi=Vector2i(((ob.p+r)/4.).floor())
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			var idx=Vector2i(x,y)
			if not grid.has(idx):
				grid[idx]=[]
			grid[idx].append(ob)

func block(p:Vector2,r:float=.342,z:float=.0)->Pillar:
	for o:Pillar in grid.get(Vector2i((p*.25).floor()),EMPTY):
		if o.high>=z and o.correction(p,r)!=Vector2.ZERO:
			return o
	return null

func free_point(p:Vector2,r:float,z:float=0.)->Vector2:
	var orig=p
	for i in 5:
		var good=true
		for o:Pillar in grid.get(Vector2i((p*.25).floor()),EMPTY):
			if o.high<z:continue
			var step=o.correction(p,r)
			if step!=Vector2.ZERO:
				good=false
				p+=step
		if good:return p
	if not block(p,r,z):return p
	for i in range(1,37):
		for j in 12:
			var next=orig+Vector2.from_angle(j*PI/6.+i*.265)*.236*i
			if not block(next,r,z):return next
	return p

func walk(p:Vector2,delta:Vector2,r:float=.342,z:float=.0,confine:bool=false)->Vector2:
	var steps=maxi(1,ceili(maxf(absf(delta.x),absf(delta.y))/.219))
	for i in steps:
		var out=free_point(p+delta/steps,r,z)
		if confine:
			out=out.clampf(-LIMIT,LIMIT)
			if block(out,r,z):return p
		p=out
	return p

func cast(a:Vector2,b:Vector2,r:float=.06,z:float=.0)->float:
	var n=maxi(1,ceili(a.distance_to(b)/.151))
	for k in range(n+1):
		if block(a.lerp(b,float(k)/n),r,z):
			return maxf(0.,(k-1.)/n)
	return 1.

func closest(p:Vector2,visited:Array=[],allow_center:bool=false)->int:
	var best=-1
	var dist=INF
	for i in range(0 if allow_center else 1,sites.size()):
		if visited.has(i):continue
		var d=sites[i].distance_squared_to(p)
		if d<dist:
			dist=d
			best=i
	return best
