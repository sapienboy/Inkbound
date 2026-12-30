extends SceneTree
## Export the original authored parts to a shared, portable runtime resource.
## First run Blender on authoring/swordplay.py -- source.
const Source=preload("res://tests/swordplay_rig.gd")
const OUT="res://assets/swordplay/duelist.res"

func _initialize():
	var rig=Source.new()
	var faces=0
	var pads=0
	assert(rig.parts.size()==33)
	for key in rig.parts:
		var shape=rig.parts[key]
		faces+=shape.mesh.surface_get_array_index_len(0)/3
		# Planting depends only on x/y. Keep the support polygon, so we
		# need not visit every triangle in both boots on every frame.
		if shape.has("sole"):
			var points=PackedVector2Array()
			for v in shape.sole:points.append(Vector2(v.x,v.y))
			var hull=Geometry2D.convex_hull(points)
			assert(hull.size()>2)
			var reduced=PackedVector3Array()
			for i in hull.size()-1:reduced.append(Vector3(hull[i].x,hull[i].y,.0))
			shape.sole=reduced
			pads+=reduced.size()
	var record=Resource.new()
	record.set_meta("shapes",rig.parts)
	var code=ResourceSaver.save(record,OUT,ResourceSaver.FLAG_COMPRESS)
	if code!=OK:
		push_error("Could not pack duelist "+str(code))
		quit(1)
		return
	var check=ResourceLoader.load(OUT,"",ResourceLoader.CACHE_MODE_IGNORE)
	assert(check.get_meta("shapes").size()==33)
	print("Duelist ",rig.parts.size()," pieces, ",faces," triangles, ",pads," sole supports")
	quit()
