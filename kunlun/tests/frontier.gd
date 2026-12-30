extends SceneTree
## Sweep both ways using the same strides, body radius and rail correction
## as a real player. No camera teleports substitute for missed contacts.
const Land=preload("res://scripts/valley.gd")
const Batch=preload("res://scripts/batches.gd")
var world=Land.new()
var steps=0
var length_travelled=.0
var blocked=0

func run_lane(a:Vector2,z:Vector2):
	var p=a
	var dir=a.direction_to(z)
	var d=a.distance_to(z)
	while d>.0001:
		var delta=dir*minf(d,.09768)
		var q=world.stride(p,delta,false)
		steps+=1
		if q.distance_squared_to(p+delta)>.0001 or world.block(q):
			var ob=world.block(p+delta)
			print("contact ",a," -> ",z," at ",p," ",ob.kind if ob else "?", " ",ob.p if ob else q)
			blocked+=1
			return
		length_travelled+=delta.length()
		d-=delta.length()
		p=q
	assert(p.distance_to(z)<.042)

func lane(a:Vector2,z:Vector2,width:float):
	var u=a.direction_to(z).orthogonal()*width
	for sign_ in [-1.,.0,1.]:
		run_lane(a+u*sign_,z+u*sign_)
		run_lane(z+u*sign_,a+u*sign_)

func _initialize():
	assert(Batch.HALF>=Land.LIMIT+32.)
	for r in [world.OUTER_ROAD,world.RIDGE]:
		for side in 4:
			var axis=Vector2.from_angle(side*PI*.5).round()
			lane((axis-axis.orthogonal())*r,(axis+axis.orthogonal())*r,1.74)
	for i in world.SHRINES.size():
		lane(world.TRAILS[i],world.SHRINES[i],1.56)
		var pt=world.SHRINES[i]
		for j in 48:
			var end=pt+Vector2.from_angle(j*TAU/48.)*9.3
			run_lane(pt,end)
	for i in world.RINGS.size():
		var start=world.BRANCHES[i]
		if i==0:
			lane(start,world.BEND,1.33)
			start=world.BEND
		lane(start,world.RINGS[i],1.33)
	for axis in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		lane(axis*world.OUTER_ROAD,axis*world.RIDGE,1.4)
	for i in world.SHELTERS:lane(i+Vector2(0,2.1),i-Vector2(0,2.1),.6)
	for v in world.sites:assert(not world.block(v))
	for side in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		var p=side*world.LIMIT
		assert(not world.block(p))
		assert(world.stride(p-side,side*2.,false).is_equal_approx(p))
		assert(world.stride(p-side,side*10.,true).is_equal_approx(p))
	print("PASS frontier " if blocked==0 else "FAIL frontier ",steps," strides, ",roundi(length_travelled)," metres. Blocked ",blocked)
	quit(int(blocked>0))
