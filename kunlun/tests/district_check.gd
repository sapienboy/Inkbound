extends SceneTree
## Season resources and the ownership of battle-plane coordinates.
const Banks=preload("res://scripts/revetment.gd")
const Valley=preload("res://scripts/valley.gd")
const Grove=preload("res://scripts/grove.gd")
const Seasons=preload("res://scripts/seasons.gd")
const INK=preload("res://shaders/foliage.gdshader")
const SITES=[Vector2.ZERO,Vector2(0,36),Vector2(48,36),Vector2(48,-12),Vector2(12,-48),Vector2(-36,-36),Vector2(-48,12),Vector2(-36,48)]

func _initialize():
	var valley=Valley.new()
	var grove=Grove.new()
	var sky=Seasons.new()
	grove.setup()
	sky.setup()
	var sprites={}
	for key in grove.faces:
		var mat=ShaderMaterial.new()
		mat.shader=INK
		grove.install(key,mat,QuadMesh.new())
		sprites[key]=mat
	for key in grove.pictures:
		var page=grove.sheets[key]
		var image=grove.pictures[key]
		var frames=4 if key=="watermill" else 1
		assert(Vector2(page[0],page[1])*frames==image.get_size(),key)
		assert(page[2]>0 and page[2]<=page[1],key)
	# Collision and landmark data do not get rebuilt on chapter transitions.
	assert(valley.high_rocks.size()==4)
	assert(valley.gates.size()==3)
	var largest=.0
	for origin in valley.high_rocks:
		var blocks=Banks.cylinders(valley,origin)
		assert(blocks.size()==7)
		for j in Banks.SEGMENTS:
			var a=Banks.edge(origin[1],TAU*j/Banks.SEGMENTS,blocks)
			var b=Banks.edge(origin[1],TAU*(j+1)/Banks.SEGMENTS,blocks)
			for k in 4:
				var p=a.lerp(b,k*.25)
				var margin=INF
				for o in blocks:margin=minf(margin,p.distance_to(o.p)-o.radius)
				largest=maxf(largest,absf(margin))
	print("Maximum terrace boundary error ",snapped(largest,.0001)," m")
	assert(largest<.095)
	for j in SITES.size():assert(valley.sites[j]==SITES[j])
	var obstacles=valley.pillars.duplicate()
	var placements=valley.props.duplicate(true)
	for i in 13:
		var at=i*301.041
		var zone=i%6
		assert(sky.adjust(i,at,false,false))
		assert(sky.zone==zone)
		grove.season(zone,sprites)
		for key in Grove.SURFACES:
			var name=Grove.SURFACES[key][zone]
			var size=grove.sheets[name]
			assert(grove.faces[key]==size and grove.meshes[key].size==Vector2(size[0],size[1])/20.)
			assert(sprites[key].get_shader_parameter("art")==grove.pictures[name])
			assert(sprites[key].get_shader_parameter("turning")==(name=="watermill"))
		for m in valley.props:
			var key=grove.variant(m[0],zone,m[1],m[2],m[3])
			assert(grove.faces.has(key) or key in ["gate","bridge"])
		sky.adjust(i,at+1.131,true,false)
		assert(sky.light==0. and sky.fade==0. and sky.time==0. and sky.wind==0.)
	assert(valley.pillars==obstacles and valley.props==placements)
	print("Districts OK: ",grove.pictures.size()," pieces, ",valley.props.size()," placements, ",obstacles.size()," colliders, 13 switches.")
	quit()
