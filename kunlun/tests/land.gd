extends SceneTree
const World=preload("res://scripts/valley.gd")
func _initialize():
	var world=World.new()
	print(world.props.size()," meshes, ",world.pillars.size()," colliders")
	for row in world.gates:
		var p=row[1]
		var v=Vector2.from_angle(row[2])
		var w=v.orthogonal()
		assert(world.cast(p-2.5*w,p+2.5*w,.342)==1.)
		for s in [-1.,1.]:
			var at=p+v*(s*2.67*row[3])
			for f in [-1.,1.]:
				var end=world.walk(at+2.2*w*f,-w*4.4*f)
				assert((end-at).dot(w*f)>.94)
				assert(not world.block(end))
	var p=Vector2.ZERO
	for i in 390:
		var next=world.walk(p,Vector2(0,.093))
		if next.is_equal_approx(p):
			print("blocked on path at ",p," underneath ",world.block(p+Vector2(0,.093)).kind)
			quit(1)
			return
		assert(absf(world.terrain(next)-world.terrain(p))<.048)
		p=next
	print("Walk ",p," bridge height ",world.terrain(World.BRIDGE)," both rail tests")
	for s in [-1.,1.]:
		var end=world.walk(World.BRIDGE,Vector2(s*6.3,0.))
		assert(absf(end.x-World.BRIDGE.x)<3.1)
	print("LAND OK")
	quit()
