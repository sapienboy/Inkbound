extends RefCounted
## A ring or fan is fixed in the world from the instant the warning appears.
## Sample the same obstacle test as Bestiary._can_land once, then reproject
## when the camera moves. Nothing is written back to the combat object.
const Layer=preload("res://scripts/ember.gd")
const Land=preload("res://scripts/valley.gd")
const SPACING=.66
const Incursion=preload("res://scripts/incursion.gd")
const OFFSET=Incursion.RADIAL_WIDTH
const HEIGHT=Incursion.RADIAL_HEIGHT

var origin:Vector2
var radius:float
var gap:float
var arc:float
var yaw:float
var flat=false
var clipped=false
var run=-1
var groups=[]
var outer=PackedVector2Array()
var inner=PackedVector2Array()

func matches(a)->bool:
	return origin==a.start and radius==a.radius and gap==a.gap and arc==a.half_arc and yaw==a.heading

# Reject directions that miss every obstacle's bounding disk. This is
# only a broad phase: the same Valley.cast as the damage test decides
# each candidate ray. A large ring on open ground casts no extra rays.
func covered(world:Land,start:float,spread:float,n:int,z:float)->PackedByteArray:
	var mask=PackedByteArray()
	mask.resize(n+1)
	var bounds=Vector2.ONE*(radius+OFFSET)
	var lo=Vector2i(((origin-bounds)*.25).floor())
	var hi=Vector2i(((origin+bounds)*.25).floor())
	var seen={}
	for col in range(lo.x,hi.x+1):
		for row in range(lo.y,hi.y+1):
			for o:Land.Pillar in world.grid.get(Vector2i(col,row),Land.EMPTY):
				if o.high<z or o in seen:continue
				seen[o]=true
				var delta=o.p-origin
				var d=delta.length()
				var safe=o.radius+OFFSET+.003
				if d>radius+safe:continue
				if d<=safe:
					mask.fill(1)
					return mask
				var center=fposmod(delta.angle()-start,TAU)
				var half=asin(safe/d)+.00004
				for turn in [center-TAU,center,center+TAU]:
					var first=maxi(0,ceili((turn-half)*n/spread))
					var last=mini(n,floori((turn+half)*n/spread))
					for i in range(first,last+1):mask[i]=1
	return mask

func _init(world:Land,a):
	origin=a.start
	radius=a.radius
	gap=a.gap
	arc=a.half_arc
	yaw=a.heading
	var spread=TAU if arc==.0 else 2.*arc
	var start=.0 if arc==.0 else yaw-arc
	var n=clampi(ceili(spread*radius/SPACING),32 if arc==.0 else 14,128)
	var z=world.terrain(origin)+HEIGHT
	var mask=covered(world,start,spread,n,z) if a.damage>0 else PackedByteArray()
	var bridge=(origin-Land.BRIDGE).abs()
	flat=bridge.x>radius+3.44 or bridge.y>radius+6.
	var previous=start
	var length=radius
	# A hidden part of an annulus is an actual break in its outline. Never
	# connect the two open ends across a safe hole or fill the ring centre.
	for j in n+1:
		# Keep projected sector edges just inside the tested angle.
		# Large map coordinates can quantise the shortest spokes.
		var angle=start+spread*j/n
		if arc>.0:angle=clampf(angle,start+.00006,start+spread-.00006)
		var dir=Vector2.from_angle(angle)
		var reach=radius
		if mask and mask[j]:
			reach=Incursion.radial_reach(world,origin,dir,radius)
			if reach<radius:clipped=true
		if j>0 and absf(length-reach)>1.14:
			refine(world,previous,angle,length,reach,3)
		append(dir,reach)
		previous=angle
		length=reach
	finish()

# Spend extra angular resolution only on an abrupt shadow boundary, so a
# short pier cannot paint a long diagonal across a clear escape lane.
func refine(world:Land,low:float,high:float,a:float,b:float,steps:int):
	if steps<=0 or maxf(a,b)<=gap:return
	var mid=lerpf(low,high,.5)
	var dir=Vector2.from_angle(mid)
	var dist=Incursion.radial_reach(world,origin,dir,radius)
	if absf(a-dist)>1.14:refine(world,low,mid,a,dist,steps-1)
	append(dir,dist)
	if absf(b-dist)>1.14:refine(world,mid,high,dist,b,steps-1)

func append(dir:Vector2,reach:float):
	if reach-gap<=.011:
		finish()
		return
	if run<0:run=outer.size()
	outer.append(origin+dir*reach)
	inner.append(origin+dir*gap)

func finish():
	if run<0:return
	if outer.size()-run>=2:groups.append(Vector2i(run,outer.size()))
	run=-1

func plane(e:Layer,ratio:float=1.)->Transform2D:
	var scale=e.pp*ratio
	var basis=Transform2D(Vector2(scale,.0),Vector2(.0,-e.d*scale),Vector2.ZERO)
	basis.origin=e.project(origin)-basis.basis_xform(origin)
	return basis

func projected(e:Layer,group:Vector2i)->Array:
	if flat:
		var m=plane(e)
		if group.x==0 and group.y==outer.size():return [m*inner,m*outer]
		return [m*inner.slice(group.x,group.y),m*outer.slice(group.x,group.y)]
	var hi=PackedVector2Array()
	var lo=PackedVector2Array()
	var n=group.y-group.x
	hi.resize(n)
	lo.resize(n)
	if gap==.0:lo.fill(e.project(origin))
	for i in n:
		hi[i]=e.project(outer[group.x+i])
		if gap>.0:lo[i]=e.project(inner[group.x+i])
	return [lo,hi]

func progress(e:Layer,group:Vector2i,fraction:float)->PackedVector2Array:
	if flat and (gap==.0 or not clipped):
		var ratio=lerpf(gap/radius,1.,fraction)
		var curve=outer if group.x==0 and group.y==outer.size() else outer.slice(group.x,group.y)
		return plane(e,ratio)*curve
	var pts=PackedVector2Array()
	pts.resize(group.y-group.x)
	for j in pts.size():
		var i=group.x+j
		pts[j]=e.project(inner[i].lerp(outer[i],fraction))
	return pts

func radial(fraction:float,index:int)->Vector2:
	return inner[index].lerp(outer[index],fraction)
