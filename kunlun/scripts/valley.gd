extends RefCounted
## The 2.5-D battle plane uses x east and y north. 3-D placement is (x, height, -y).
## Collisions are evaluated in the same coordinates by every fixed step.
const LIMIT=144.
const RIDGE=119.
const SHRINES=[Vector2(119.,55.),Vector2(-119.,31.),Vector2(17.,-119.)]
const TRAILS=[Vector2(80.,53.),Vector2(-80.,12.),Vector2(12.,-80.)]
const WATCH=["沉钟岭","掠月台","星罗渡"]
const BEND=Vector2(5.1,43.)
const OUTER_ROAD=80.
const RINGS=[Vector2(12,80),Vector2(-80,12),Vector2(80,-12),Vector2(12,-80),Vector2(-51,80),Vector2(80,53)]
const FIELDS=["雪照关","竹风渡","赤叶坂","听潮矶","天鼓崖","接星台"]
const BRANCHES=[Vector2(0,36),Vector2(-48,12),Vector2(48,-12),Vector2(12,-48),Vector2(-36,48),Vector2(48,36)]
const SKIRT=["lamp","stele","cedar","plum","canopy","rock","relic"]
const BRIDGE=Vector2(-.94,19.5)
const RAIL=3.36
const PETAL=Vector2(48.,-12.)
const SHELTERS=[Vector2(43.,-4.6), Vector2(-28.,50.),Vector2(18.,-41.)]
const GIFTS=["听雪台","出招速度 +10%","伤害 +12%","脱险六秒后每四秒回血 1 点","绝式蓄气 +20%","受伤减免 10%","招式范围 +12%","移速 +12%"]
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
	return height_at(pos)

static func height_at(pos:Vector2)->float:
	var d=pos-BRIDGE
	if absf(d.x)<=3.44 and absf(d.y)<6.:
		return 1.38*(1.-d.y*d.y/36.)
	return 0.

func xyz(pos:Vector2,lift:float=0.)->Vector3:
	return Vector3(pos.x,terrain(pos)+lift,-pos.y)

func _clearance(p:Vector2,tag:String)->bool:
	var edge=maxf(absf(p.x),absf(p.y))
	if edge>=LIMIT-1.:return true
	if edge>=OUTER_ROAD:
		if absf(edge-RIDGE)<4.7:return true
		if edge<=RIDGE and minf(absf(p.x),absf(p.y))<3.41:return true
		for i in SHRINES.size():
			if p.distance_squared_to(SHRINES[i])<182.:return true
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,TRAILS[i],SHRINES[i]))<3.14:return true
	if absf(edge-OUTER_ROAD)<4.16:return true
	if edge>31. and tag in SKIRT:
		# Cover the whole approach, including its first stretch among the
		# original decorations. Originating a path inside a stele is a trap.
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,BRANCHES[0],BEND))<2.83:return true
		for i in RINGS.size():
			if p.distance_squared_to(RINGS[i])<119.:return true
			var start=BEND if i==0 else BRANCHES[i]
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,start,RINGS[i]))<3.42:return true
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
			footing(item[0],p,item[4])
	# Only the gate piers and the masonry plinths use the old model
	# contacts. Every upright prop now owns exactly its visible base.
	for o in data.blocks:
		var p=Vector2(o.x,o.y)
		if o.kind=="gate":
			add_block(Pillar.new("gate",p,Vector2(o.w,o.d),atan2(o.sin,o.cos),o.h,false))
		elif o.kind=="deity":
			var hub=p
			var closest_sq=INF
			for rock in high_rocks:
				var d=p.distance_squared_to(rock[1])
				if d<closest_sq:
					closest_sq=d
					hub=rock[1]
			var radius=o.w*.73
			add_block(Pillar.new("deity",hub.lerp(p,.743),Vector2.ONE*radius,0.,o.h,true))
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
		for direction in [-1.,1.]:
			add_block(Pillar.new("pavilion",loc+Vector2(direction*1.912,0.),Vector2(.276,.271),0.,4.92,false))
		lamps.append(loc+Vector2(1.6,-1.75))
		lamps.append(loc+Vector2(-1.6,-1.75))

	frontier()

func footing(kind:String,p:Vector2,s:float):
	var width=.0
	var depth=.0
	var high=.0
	match kind:
		"cedar","canopy","plum":
			width=clampf(s*.226,.156,.37)
			high=4.42*s
		"stele":
			width=.379*s
			depth=.211*s
			high=2.48*s
		"lamp":
			width=.207*s
			high=2.23*s
		"relic":
			width=.476*s
			high=3.14*s
		"rock":
			# Flat scree is a ground detail. Only large stones stop a step.
			if s<.91:return
			width=.713*s
			depth=.375*s
			high=1.194*s
		_:return
	add_block(Pillar.new(kind,p,Vector2(width,width if depth==.0 else depth),.0,high,depth==.0))

func frontier():
	# Keep the new road open. The outer grove is deterministic, carries no
	# hidden triggers and never consumes encounter or reward randomness.
	var r=RandomNumberGenerator.new()
	r.seed=731009
	for side in 4:
		var axis=Vector2.from_angle(side*PI*.5).round()
		var along=axis.orthogonal()
		for j in 22:
			var at=axis*r.randf_range(86.,90.)+along*(-84.+j*7.94+r.randf_range(-1.,1.))
			if _clearance(at,"cedar"):continue
			var kind=["plum","cedar","rock","canopy","lamp"][(j+side)%5]
			var scale=r.randf_range(.827,1.213)
			add_prop(kind,at,r.randf()*TAU,scale)
			footing(kind,at,scale)
			for i in 3:add_prop("reed",at+along*(1.16+i*.61)-axis*.877,r.randf()*TAU,.84)
		# Rock gardens, spirit woods and boundary lights beyond the old pass.
		for j in 25:
			var center=axis*(102. if j%3 else 133.)+along*(-133.+j*11.16)
			for k in 4:
				var at=center+along*(k-1.5)*2.327+axis*r.randf_range(-5.8,5.8)
				if _clearance(at,"plum"):continue
				var kind=["rock","cedar","stele","reed","plum","canopy","rock","relic","lamp"][(side*6+j*4+k)%9]
				var scale=r.randf_range(.74,1.28)
				add_prop(kind,at,r.randf()*TAU,scale)
				footing(kind,at,scale)
				add_prop("reed",at+along*1.24,r.randf()*TAU,.95)
		for j in 15:
			var point=axis*141.5+along*(-129.5+j*18.5)
			add_prop("lamp",point,.0,1.19)
			footing("lamp",point,1.19)
	for point in SHRINES:
		for s in [-1.,1.]:
			for f in [-1.,1.]:
				var pillar=point+Vector2(s*9.8,f*8.4)
				add_prop("stele",pillar,.0,1.34)
				footing("stele",pillar,1.34)
	for hub in RINGS:
		var normal=Vector2(0,signf(hub.y)) if absf(hub.y)>absf(hub.x) else Vector2(signf(hub.x),0)
		for side in [-1.,1.]:
			var lamp=hub+normal*5.24+normal.orthogonal()*side*5.17
			add_prop("lamp",lamp,.0,1.128)
			footing("lamp",lamp,1.128)

# When walking into a thin obstruction, carry the remaining stride around
# its nearer flank. A dash still stops at a solid wall or bridge railing.
func stride(p:Vector2,delta:Vector2,jump:bool)->Vector2:
	var at=walk(p,delta,.342,.0,true)
	if jump or delta.length_squared()<.000005:return at
	var step=delta.length()
	var axis=delta/step
	if (at-p).dot(axis)>=step*.77:return at
	var obstacle=block(p+delta)
	if not obstacle or obstacle.kind not in SKIRT:return at
	var tangent=axis.orthogonal()
	if tangent.dot(p-obstacle.p)<.0:tangent=-tangent
	var slide=walk(p,axis*step*.36+tangent*step*.856,.342,.0,true)
	if (slide-p).dot(tangent)>.18*step and (slide-p).dot(axis)>-step*.16:return slide
	return at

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
	var span=b-a
	var length=span.length()
	var n=maxi(1,ceili(length/.151))
	if n<4 or r>.4:
		for k in range(n+1):
			if block(a.lerp(b,float(k)/n),r,z):return maxf(0.,(k-1.)/n)
		return 1.
	# The collision grid extends 1.72 m beyond each pillar. At most 16
	# intervals from first to last means even a .4 m projectile stays
	# within .151*8+.4 m of the midpoint. Empty spans cost one lookup.
	# A bounding disc only narrows the search. The final contact is still
	# tested at precisely the same sample points on the original shape.
	var stride=length/n
	var direction=span/length
	for first in range(0,n+1,17):
		var end=mini(first+16,n)
		var mid=a.lerp(b,.5*(first+end)/n)
		var hit=end+1
		for o:Pillar in grid.get(Vector2i((mid*.25).floor()),EMPTY):
			if o.high<z:continue
			var rel=o.p-a
			var reach=o.radius+r+.001
			var side=rel.cross(direction)
			if absf(side)>reach:continue
			var distance=rel.dot(direction)
			var half=sqrt(maxf(.0,reach*reach-side*side))
			var start=maxi(first,floori((distance-half)/stride))
			var through=mini(hit-1,ceili((distance+half)/stride))
			for k in range(start,through+1):
				if o.correction(a.lerp(b,float(k)/n),r)!=Vector2.ZERO:
					hit=k
					break
		if hit<=end:return maxf(0.,(hit-1.)/n)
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
