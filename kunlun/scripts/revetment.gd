extends RefCounted
## Terrain geometry beneath the four large landmarks. Follow the exact union
## of the original seven cylinders without rebuilding or enlarging collision.
const SHADER=preload("res://shaders/revetment.gdshader")
const SECTIONS=36
const STEPS=4
const SEGMENTS=SECTIONS*STEPS
const MILL_BREAKS=[0,1,5,6,7,8,12,13,14,15,16,19,20,25,26,27,31,32,33]
const LANDING_BREAKS=[1,2,3,7,8,9,10,11,12,16,17,18]
var body=MeshInstance3D.new()
var variants={}
var rings=[]
var sizes=[]
var vertices=PackedVector3Array()
var normals=PackedVector3Array()
var profile=PackedVector2Array()
var index=PackedVector2Array()

static func cylinders(world,site)->Array:
	var group=[]
	for ob in world.pillars:
		if ob.kind=="deity" and ob.p.distance_to(site[1])<site[3]*5.561:group.append(ob)
	return group

static func edge(origin:Vector2,angle:float,blocks:Array)->Vector2:
	var dir=Vector2.from_angle(angle)
	var bound=.0
	for ob in blocks:
		var d=ob.p-origin
		var parallel=d.dot(dir)
		var reach=ob.radius*ob.radius-d.length_squared()+parallel*parallel
		if reach>=.0:bound=maxf(bound,parallel+sqrt(reach))
	return origin+bound*dir

func setup(stage):
	for row in stage.world.high_rocks:
		var pillars=cylinders(stage.world,row)
		assert(pillars.size()==7)
		var rim=PackedVector2Array()
		for i in SEGMENTS:rim.append(edge(row[1],TAU*i/SEGMENTS,pillars))
		rings.append(rim)
		sizes.append(row[3])
	body.name="Banks"
	body.material_override=stage.pigment(SHADER)
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(body)

func show(stage):
	body.visible=not stage.banner
	if stage.banner:return
	var key=stage.climate.zone
	if not variants.has(key):variants[key]=build(stage.world,key)
	if body.mesh!=variants[key]:body.mesh=variants[key]

func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,shade:float,row:float,begin:float,end:float):
	var normal=(b-a).cross(c-a).normalized()
	if normal.y<-.025:normal=-normal
	for pt in [a,b,c,c,d,a]:
		vertices.append(pt)
		normals.append(normal)
		index.append(Vector2(shade,row))
	for st in [Vector2(begin,0.),Vector2(end,0.),Vector2(end,1.),Vector2(end,1.),Vector2(begin,1.),Vector2(begin,0.)]:
		profile.append(st)

func paving(a:Vector3,b:Vector3,centre:Vector3,span:float):
	# All sections meet on a level floor. Let the inlay cross triangles
	# in monument space, instead of restarting on every masonry joint.
	for pt in [a,b,centre]:
		vertices.append(pt)
		normals.append(Vector3.UP)
		index.append(Vector2(.5,5.))
		profile.append(Vector2(pt.x-centre.x,pt.z-centre.z)/span)

func beam(a:Vector3,b:Vector3,r:float,shade:float,layer:int):
	var axis=(b-a).normalized()
	var side=axis.cross(Vector3.UP)
	if side.length_squared()<.0001:side=Vector3.RIGHT
	side=side.normalized()
	var across=axis.cross(side).normalized()
	const N=6
	for k in N:
		var angle=TAU*k/N
		var dx=(side*cos(angle)+across*sin(angle))*r
		var dy=(side*cos(angle+TAU/N)+across*sin(angle+TAU/N))*r
		face(a+dx,a+dy,b+dy,b+dx,shade,layer,.0,1.)

func cleat(start:Vector3,s:float,shade:float,zone:int):
	var h=.879 if zone==3 else .646
	start.y=.003
	var tip=start+Vector3.UP*h*s
	var r=.126*s
	beam(start,tip,r,shade,6)
	for lift in [.13,.26]:
		var at=tip-Vector3.UP*s*lift
		beam(at,at+Vector3.UP*s*.084,r*1.145,shade,7)
	face(tip+Vector3(-r,0.,-r),tip+Vector3(-r,0.,r),tip+Vector3(r,0.,r),tip+Vector3(r,0.,-r),shade,7,.0,1.)

func build(world,zone:int)->ArrayMesh:
	for j in rings.size():
		var origin=world.high_rocks[j][1]
		var scale=sizes[j]
		var deck=zone==3
		var mill=zone==1
		var depth=[.146,.226,.302,.178,.276,.183][zone]*scale
		for section in SECTIONS:
			var seed=section*3.691+j*4.398
			var tone=sin(seed)*.5+.5
			var cap=depth*(.823+tone*.331)
			var inset=[.57,.89,1.084,.837,.969,.677][zone]+tone*.178
			var across=clampf(sin(seed*4.714),-.52,.52)
			var stone_width=scale*(inset+across*.274)
			for k in STEPS:
				var i=section*STEPS+k
				var side_a=rings[j][i]
				var side_b=rings[j][(i+1)%SEGMENTS]
				var cuts=[]
				for p in [side_a,side_b]:
					var toward=(origin-p).normalized()
					var edge_pos=Vector3(p.x,.005,-p.y)
					var dir=Vector3(toward.x,0.,-toward.y)
					var rise=Vector3.UP*cap
					cuts.append([edge_pos,edge_pos+rise*.812+dir*.016,
						edge_pos+rise+dir*.108,edge_pos+rise+dir*stone_width,
						edge_pos+rise*.774+dir*(stone_width+.054),
						edge_pos+Vector3.UP*depth*.695+dir*(stone_width+(.278 if deck else .881)*scale)])
				var first=cuts[0]
				var second=cuts[1]
				var slot=(mill and section in MILL_BREAKS) or (deck and section in LANDING_BREAKS)
				if not slot:
					for layer in 5:
						face(first[layer],second[layer],second[layer+1],first[layer+1],tone,layer,k/float(STEPS),(k+1.)/STEPS)
				if not deck and not mill:
					var core=Vector3(origin.x,.005+depth*.695,-origin.y)
					paving(first[5],second[5],core,scale)
				elif k==0 and section%3==0:
					var start=first[0]
					cleat(start,scale,tone,zone)
					var station=rings[j][(i+STEPS*3)%SEGMENTS]
					var span=(.682 if deck else .493)*scale
					var from=start+Vector3.UP*span
					var to=Vector3(station.x,span, -station.y)
					var dock=from
					for t in range(1,8):
						var f=float(t)/7.
						var top=from.lerp(to,f)-Vector3.UP*(.247*scale*sin(f*PI))
						beam(dock,top,.047*scale,tone,7)
						dock=top
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=profile
	arrays[Mesh.ARRAY_TEX_UV2]=index
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	vertices.clear()
	normals.clear()
	profile.clear()
	index.clear()
	return mesh
