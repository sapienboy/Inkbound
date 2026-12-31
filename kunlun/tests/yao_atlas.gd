extends SceneTree
## Raw PNG audit for authoring and regression. Assertions compare the practical
## texture limits, every packed region, optional emitter origins and all turns.
const Cast=preload("res://scripts/yao_cast.gd")
const Bestiary=preload("res://scripts/bestiary.gd")

func _initialize():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string(Cast.MANIFEST))
	assert(manifest.size()==Bestiary.Incursion.LAST)
	var encoded=0
	var directions=0
	var base_texels=0
	var lord_texels=0
	for i in 16:
		assert(Cast.sector((i-4)*PI/8.)==i)
	for id in range(1,manifest.size()+1):
		var entry=manifest[str(id)]
		var density=float(entry.get("density",20.))
		for distance in [32.,29.3,36.]:
			var shift=Cast.socket_delta(Vector2(density,-density),1.37,distance,density)
			assert(shift.is_equal_approx(Vector2(1.,-1.)*1.37*640./distance))
		var lord=id in Cast.GUARDIANS
		var cols=int(entry.dir)
		var rows=0
		assert(cols in [9,16] and (id not in [13,14,15] or cols==16))
		var icon=load("res://assets/yao/icon_%02d.png"%id).get_image()
		assert(icon.get_size()==Vector2i(112,96))
		var content=icon.get_used_rect()
		assert(content.has_area() and Rect2i(1,1,110,94).encloses(content))
		var tex=load(entry.sheet).get_image()
		assert(tex.get_width()<=4096 and tex.get_height()<=4096)
		if lord:lord_texels=maxi(lord_texels,tex.get_width()*tex.get_height())
		else:base_texels+=tex.get_width()*tex.get_height()
		var modes=["run","wind","act","hurt"]
		if id in [13,14,15]:modes.append_array(["wind2","act2","wind3","act3"])
		elif id>=Bestiary.Incursion.ROYAL:modes.append_array(["wind2","act2","wind3","act3","flare"])
		elif id in [31,32,33]:modes.append_array(["wind2","act2","flare"])
		if id==30:modes.append_array(["wind2","act2"])
		for mode in modes:
			var slot=entry.clips[mode]
			assert(slot[0]==rows and slot[1]>=2)
			rows+=int(slot[1])
		var data=Marshalls.base64_to_raw(entry.regions)
		assert(data.size()==rows*cols*8)
		if entry.has("sockets"):assert(Marshalls.base64_to_raw(entry.sockets).size()==rows*cols*2)
		for frame in rows*cols:
			var k=frame*8
			var cell=Rect2i(data[k]*256+data[k+1],data[k+2]*256+data[k+3],data[k+4],data[k+5])
			assert(cell.has_area() and Rect2i(Vector2i.ZERO,tex.get_size()).encloses(cell))
			assert(data[k+6]+cell.size.x<=int(entry.w) and data[k+7]+cell.size.y<=int(entry.h))
			var inner=tex.get_region(cell).get_used_rect()
			assert(inner.position==Vector2i.ONE and inner.end+Vector2i.ONE==cell.size)
		encoded+=rows*cols
		directions+=rows*16
	print("PASS ",manifest.size()," illustrations, ",encoded," packed poses, ",directions,
		" directed poses, peak RGBA8 sheets ",snapped((base_texels+lord_texels)*4./1048576.,.01)," MiB")
	quit()
