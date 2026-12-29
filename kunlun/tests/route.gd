extends RefCounted
## Test-only route. Search against actual walls, then move using the same input vector as the game.
var world
var grid=AStarGrid2D.new()
var points:Array[Vector2]=[]
var path=[]
var reached=[]
var failures=0
var target_index=1
var previous=Vector2.ZERO
var no_motion=0
var at_boss=false
var prefer=-1
var plan=0

func _init(map):
	world=map
	grid.region=Rect2i(-140,-140,281,281)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.cell_size=Vector2(.5,.5)
	grid.update()
	for x in range(-140,141):
		for y in range(-140,141):
			var p=Vector2(x,y)*.5
			if world.block(p,.481):grid.set_point_solid(Vector2i(x,y),true)
func start():
	path.clear()
	points.clear()
	reached.clear()
	failures=0
	previous=Vector2.ZERO
	no_motion=0
	target_index=1

func new_segment(origin:Vector2,target:Vector2):
	points.clear()
	var from=Vector2i((origin*2.).round())
	if grid.is_point_solid(from):
		for delta in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i(1,1),Vector2i(-1,1),Vector2i(-1,-1),Vector2i(1,-1)]:
			if not grid.is_point_solid(from+delta):
				from+=delta
				break
		var c=Vector2(from)*.5
		if world.cast(origin,c,.342)<.999:failures+=1
	var run=grid.get_point_path(from,Vector2i((target*2.).round()))
	assert(run.size()>0)
	var p=origin
	var n=0
	while n+1<run.size():
		var j=run.size()-1
		while j>n+1 and world.cast(p,run[j],.442)<.999:j-=1
		points.append(run[j])
		path.append(run[j])
		p=run[j]
		n=j

func steer(b)->Vector2:
	var p=b.p
	while target_index<8 and target_index in b.kit.visits:
		reached.append(snapped(b.time,.1))
		target_index+=1
		points.clear()
	if target_index<8:
		if points.is_empty():new_segment(p,world.sites[target_index])
		if points.is_empty():return Vector2.ZERO
		if p.distance_to(previous)<.018:no_motion+=1
		else:no_motion=0
		previous=p
		if no_motion>20:
			no_motion=0
			points.clear()
			return Vector2.ZERO
		if points.size()>1 and p.distance_to(points[0])<.16:points.pop_front()
		return p.direction_to(points[0])
	var centre=world.sites[7]
	var diff=p-centre
	return Vector2.from_angle(diff.angle()+PI*.5+atan((diff.length()-5.417)*.78))

func equip(b):
	var k=b.kit
	if k.gate>=0:b.boon(plan%3)
	if k.pending and b.ultimate<=.0:
		k.draw_insight()
		b.study(0)
	if k.boxes:
		k.draw_items()
		var index=0
		for i in k.reserve.size():
			var id=k.reserve[i]
			if id==prefer:
				index=i
				break
			if not k.level[id] and k.level[k.reserve[index]]:index=i
		var item=b.claim(index)
		if item==prefer and item!=k.highlighted:k.lead(item)

func move(b,dt:float):
	equip(b)
	if b.energy>=100.:b.burst()
	b.tick(dt,steer(b))
