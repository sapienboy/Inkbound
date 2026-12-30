extends SceneTree
## Reads Blender parts directly from the authoring scratch file. Only cel sheets,
## thumbnails and pose metadata end up in the game; no extra 3D content is shipped.
const Rig=preload("res://tests/yao_rig.gd")
const DYE=preload("res://shaders/cel.gdshader")
const EDGE=preload("res://shaders/sprite_edge.gdshader")
const OUT="res://assets/yao/"
const Y=.478
const FULL_TURN=[5,10,13,14,15,27]
var rigs={}
var metadata={}
var focus=[]
var texels=0
var count=0

# Keep the common ink value steps and outlines, tint only the midtones. This
# gives worn malachite, reed green and a warm heartwood their own local colours.
const WASHES={
	5:["183644","214c51","276c65","4c9584","82bba3"],
	7:["23333b","384d4a","526959","7f9172","abb793"],
	11:["2d3033","503e34","795642","946e54","bf9e77"],
	15:["183248","1c4759","286479","418c97","79b5ad"],
	16:["1b3337","354b46","586a58","829277","a8bba0"],
	17:["25283e","433349","704052","924d61","ba886a"],
	22:["1f3539","325249","527262","79957e","aebe99"],
	26:["133142","1a4157","2e6378","548499","85b8ba"]
}
const INK_RAMP=["223440","374d56","516c73","728d8f","97afad"]

func stain(image:Image,id:int):
	if not WASHES.has(id):return
	var inks={}
	for j in INK_RAMP.size():
		inks[Color(INK_RAMP[j]).to_rgba32()]=Color(WASHES[id][j])
	inks[Color("718d8f").to_rgba32()]=Color(WASHES[id][3])
	for y in image.get_height():
		for x in image.get_width():
			var pix=image.get_pixel(x,y)
			if pix.a==.0:continue
			var key=pix.to_rgba32()
			if inks.has(key):image.set_pixel(x,y,inks[key])

# Local points in Blender space. Project the real nock or jaw joint into each
# cel. Combat marks use these origins while the danger shapes stay on the floor.
const SOCKETS={
	4:["core",Vector3(.418,.0,.016)],
	5:["head",Vector3(.627,.0,1.033)],
	6:["head",Vector3(.679,.0,.252)],
	7:["drum",Vector3(-.344,.0,1.157)],
	8:["core",Vector3(.394,.0,.049)],
	10:["bow",Vector3(1.237,.107,1.582)],
	14:["head",Vector3(1.638,.0,2.018)],
	15:["head",Vector3(2.287,.0,2.36)],
	17:["head",Vector3(.729,.0,.654)],
	19:["head",Vector3(1.163,.0,1.176)],
	22:["head",Vector3(.812,.0,.721)],
	23:["core",Vector3(.0,.0,.0)],
	25:["core",Vector3(.221,.0,1.754)],
	26:["core",Vector3(.286,.0,.683)],
	29:["head",Vector3(1.233,.0,.144)],
	31:["head",Vector3(2.188,.0,1.064)]
}

func socket_at(id:int,rig,pose:Dictionary,side:Vector3,top:Vector3,base:float)->Vector2i:
	var joint=SOCKETS[id][0]
	var p=SOCKETS[id][1]
	var origin=Vector3(p.x,p.z,-p.y)-rig.parts[joint].pivot
	var placed:Vector3=pose[joint]*origin
	return Vector2i(roundi(placed.dot(side)*base),roundi(-placed.dot(top)*base))

func _initialize():
	call_deferred("_go")

func read_binary():
	var input=FileAccess.open(ProjectSettings.globalize_path("res://../review/yao.klm"),FileAccess.READ)
	assert(input and input.get_buffer(4).get_string_from_ascii()=="YAO1")
	for i in input.get_32():
		var raw=input.get_buffer(input.get_16()).get_string_from_utf8()
		var parent=input.get_buffer(input.get_16()).get_string_from_utf8()
		var id=int(raw.substr(1,2))
		var key=raw.substr(4)
		var pivot=Vector3(input.get_float(),input.get_float(),input.get_float())
		var n=input.get_32()
		var index_count=input.get_32()
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=input.get_buffer(n*12).to_vector3_array()
		data[Mesh.ARRAY_NORMAL]=input.get_buffer(n*12).to_vector3_array()
		data[Mesh.ARRAY_COLOR]=input.get_buffer(n*16).to_color_array()
		data[Mesh.ARRAY_INDEX]=input.get_buffer(index_count*4).to_int32_array()
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		if not rigs.has(id):rigs[id]=Rig.new(id)
		var rig=rigs[id]
		rig.parts[key]={"pivot":pivot,"parent":parent.substr(4) if parent!="" else "","mesh":mesh}
		rig.floor_points(key,data[Mesh.ARRAY_VERTEX])
	assert(input.get_position()==input.get_length())
	input.close()

func _go():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	read_binary()
	if FileAccess.file_exists(OUT+"manifest.json"):
		metadata=JSON.parse_string(FileAccess.get_file_as_string(OUT+"manifest.json"))
	for arg in OS.get_cmdline_user_args():
		if arg.is_valid_int():focus.append(int(arg))
	for id in rigs:
		if focus and id not in focus:continue
		await render(id)
	var info=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE)
	info.store_string(JSON.stringify(metadata,"\t"))
	info.close()
	catalog()
	print("Baked ",count," poses, ",snapped(texels*4./1048576.,.01)," MB texture footprint")
	quit()

# A square cell wastes most of the room around a tilting dragon or a closing
# claw. Pack opaque extents on shelves. The second texel records the old local
# origin, so that a changed silhouette never changes the contact point.
func pack(sheet:Image,meta:Dictionary)->Image:
	var w=int(meta.w)
	var h=int(meta.h)
	var columns=int(meta.dir)
	var rows=sheet.get_height()/h
	var items=[]
	for row in rows:
		for column in columns:
			var cell=Rect2i(column*w,row*h,w,h)
			var rect=sheet.get_region(cell).get_used_rect().grow(1)
			assert(Rect2i(0,0,w,h).encloses(rect))
			assert(rect.end.x<256 and rect.end.y<256)
			items.append([column,row,rect])
	items.sort_custom(func(a,b):
		if a[2].size.y!=b[2].size.y:return a[2].size.y>b[2].size.y
		if a[1]!=b[1]:return a[1]<b[1]
		return a[0]<b[0])
	var smallest=Vector2i(4097,4097)
	var layout=[]
	for width in range(768,4097,32):
		var x=0
		var y=0
		var step=0
		var right=0
		var plan=[]
		for item in items:
			var size:Vector2i=item[2].size
			if x+size.x>width:
				x=0
				y+=step
				step=0
			plan.append(Vector2i(x,y))
			x+=size.x
			step=maxi(step,size.y)
			right=maxi(right,x)
		var extent=Vector2i(right,y+step)
		if extent.y>4096:continue
		if extent.x*extent.y<smallest.x*smallest.y:
			smallest=extent
			layout=plan
	assert(layout.size()==items.size(),"Atlas larger than 4096")
	var output=Image.create(smallest.x,smallest.y,false,Image.FORMAT_RGBA8)
	var rects=Image.create(columns*2,rows,false,Image.FORMAT_RGBA8)
	for i in items.size():
		var item=items[i]
		var pos:Vector2i=layout[i]
		var local:Rect2i=item[2]
		var source=Rect2i(Vector2i(item[0]*w,item[1]*h)+local.position,local.size)
		output.blit_rect(sheet,source,pos)
		rects.set_pixel(item[0]*2,item[1],Color8(pos.x>>8,pos.x&255,pos.y>>8,pos.y&255))
		rects.set_pixel(item[0]*2+1,item[1],Color8(local.size.x,local.size.y,local.position.x,local.position.y))
		assert(sheet.get_region(source).get_data()==output.get_region(Rect2i(pos,source.size)).get_data())
	meta["regions"]=Marshalls.raw_to_base64(rects.get_data())
	return output

func render(id:int):
	var rig=rigs[id]
	var directions=16 if id in FULL_TURN else 9
	var base=27. if id>=34 else 20.
	var lord=id in [13,14,15,31,32,33]
	var elite=id in [9,10,11,12] or id>=24
	var cell=Vector2i(226,216) if id>=34 else Vector2i(310,280) if id==33 else Vector2i(276,240) if lord else Vector2i(160,144) if elite else Vector2i(112,112)
	var foot=cell.y/2 if id in [4,8,21,23,29,31] else roundi(cell.y*.735)
	var layout=[10,5,4,3,4,4,4,4] if lord else [10,5,3,3] if elite else [8,4,3,2]
	if id in [28,29]:layout=[12,5,5,3]
	if id==30:layout=[10,5,5,3,5,4]
	if id>=31:layout=[10,6,5,3,6,5,4]
	if id>=34:layout=[12,7,7,4]
	var lens=SubViewport.new()
	var target=Vector2i(cell.x*directions,cell.y)
	lens.own_world_3d=true
	lens.transparent_bg=true
	lens.size=target*3
	lens.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(lens)
	var camera=Camera3D.new()
	lens.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=cell.y/base
	camera.look_at_from_position(Vector3(0.,Y,sqrt(1.-Y*Y))*64.,Vector3.ZERO)
	camera.current=true
	var side=camera.transform.basis.x
	var top=camera.transform.basis.y
	var objects={}
	var material=ShaderMaterial.new()
	material.shader=DYE
	material.set_shader_parameter("species",1)
	for key in rig.parts:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=rig.parts[key].mesh
		mm.instance_count=directions
		mm.custom_aabb=AABB(Vector3(-512,-128,-128),Vector3(1024,256,256))
		var node=MultiMeshInstance3D.new()
		lens.add_child(node)
		node.material_override=material
		node.multimesh=mm
		objects[key]=mm
	var composite=SubViewport.new()
	composite.transparent_bg=true
	composite.disable_3d=true
	composite.size=target
	composite.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(composite)
	var panel=TextureRect.new()
	composite.add_child(panel)
	panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panel.size=target
	panel.texture=lens.get_texture()
	panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var brush=ShaderMaterial.new()
	brush.shader=EDGE
	panel.material=brush
	var bounds=Rect2i(cell.x/2,foot,1,1)
	var images=[]
	var table={}
	var sockets=PackedByteArray()
	for mode in layout.size():
		var n=layout[mode]
		var clip="flare" if mode==6 and id>=31 else ["run","wind","act","hurt","wind2","act2","wind3","act3"][mode]
		table[clip]=[images.size(),n]
		for j in n:
			var phase=float(j)/(n if mode==0 else n-1.)
			for i in directions:
				var a=(i-4)*PI/8.
				var pose=rig.animate(a,clip,phase)
				if SOCKETS.has(id):
					var knot=socket_at(id,rig,pose,side,top,base)
					assert(absi(knot.x)<128 and absi(knot.y)<128)
					sockets.append(128+knot.x)
					sockets.append(128+knot.y)
				var offset=side*((i-(directions-1)*.5)*cell.x/base)+top*((cell.y*.5-foot)/base)
				for key in objects:
					var xf:Transform3D=pose[key]
					xf.origin+=offset
					objects[key].set_instance_transform(i,xf)
			await RenderingServer.frame_post_draw
			var row=composite.get_texture().get_image()
			row.convert(Image.FORMAT_RGBA8)
			for i in directions:
				var rect=row.get_region(Rect2i(i*cell.x,0,cell.x,cell.y)).get_used_rect()
				if not rect.has_area() or rect.position.x<1 or rect.end.x>=cell.x or rect.position.y<1 or rect.end.y>=cell.y:
					push_error("Clipping "+str([id,clip,j,i,rect]))
				bounds=bounds.merge(rect)
			images.append(row)
			count+=directions
	var half=maxi(cell.x/2-bounds.position.x,bounds.end.x-cell.x/2)+2
	var width=half*2
	var height=bounds.size.y+4
	var sheet=Image.create(width*directions,height*images.size(),false,Image.FORMAT_RGBA8)
	var pivot=foot-bounds.position.y+2
	for j in images.size():
		for i in directions:
			sheet.blit_rect(images[j],Rect2i(i*cell.x+cell.x/2-half,bounds.position.y-2,width,height),Vector2i(i*width,j*height))
	stain(sheet,id)
	var file=OUT+"yao_%02d.png"%id
	var meta={"sheet":file,"w":width,"h":height,"foot":pivot,"clips":table,"dir":directions}
	if id>=34:meta.density=base
	if not sockets.is_empty():meta["sockets"]=Marshalls.raw_to_base64(sockets)
	var atlas=pack(sheet,meta)
	var error=atlas.save_png(file)
	assert(error==OK)
	texels+=atlas.get_width()*atlas.get_height()
	metadata[str(id)]=meta
	print("Cell ",id," ",width," × ",height,", foot ",pivot,", sheet ",atlas.get_size())
	await icon(id,rig,sheet,objects,lens,composite,camera,side,top,base)
	var proof=Image.create(5*width,layout.size()*height,false,Image.FORMAT_RGBA8)
	proof.fill(Color("9bb3bc"))
	for j in layout.size():
		for i in 5:
			var clip=table.keys()[j]
			var row=table[clip][0]+(layout[j]-1 if clip.begins_with("wind") else 1)
			var col=[0,2,4,6,8][i]
			proof.blend_rect(sheet,Rect2i(col*width,row*height,width,height),Vector2i(i*width,j*height))
	proof.resize(proof.get_width()*2,proof.get_height()*2,Image.INTERPOLATE_NEAREST)
	proof.save_png(ProjectSettings.globalize_path("res://../review/poses-%02d.png"%id))
	composite.queue_free()
	lens.queue_free()
	await process_frame

func icon(id,rig,sheet,objects,lens,composite,camera,side,top,base):
	var meta=metadata[str(id)]
	var w=int(meta.w)
	var h=int(meta.h)
	var selected=1 if id in [8,14,17] else 3 if id in [15,27] else 2
	var selected_row=6 if id==8 else 1
	if id in [1,3,4,10,12,14,15,22,23,24,25,27,28,30]:selected_row=int(meta.clips.wind[0])+1
	if id in [26,27]:selected_row=int(meta.clips.act[0])+1
	var sample=sheet.get_region(Rect2i(selected*w,selected_row*h,w,h)).get_used_rect()
	var clip="act" if id in [26,27] else "run" if selected_row<meta.clips.wind[0] else "wind"
	var cycles=meta.clips[clip][1]
	var f=selected_row/float(cycles) if clip=="run" else 1./float(cycles-1)
	var pose=rig.animate((selected-4)*PI/8.,clip,f)
	var altitude=(meta.foot-sample.get_center().y)/base
	var xoff=(sample.get_center().x-w*.5)/base
	var size=maxf(sample.size.x/101.,sample.size.y/86.)*96./base
	camera.size=size
	lens.size=Vector2i(112,96)*3
	composite.get_child(0).size=Vector2(112,96)
	composite.size=Vector2i(112,96)
	for key in objects:
		objects[key].visible_instance_count=1
		var xf:Transform3D=pose[key]
		xf.origin-=top*altitude+side*xoff
		objects[key].set_instance_transform(0,xf)
	for i in 2:await RenderingServer.frame_post_draw
	var shot=composite.get_texture().get_image()
	shot.convert(Image.FORMAT_RGBA8)
	stain(shot,id)
	var region=shot.get_used_rect()
	if region.position.x<=0 or region.end.x>=112 or region.position.y<=0 or region.end.y>=96:
		push_error("Icon bounds "+str([id,region]))
	var error=shot.save_png(OUT+"icon_%02d.png"%id)
	assert(error==OK)

# The preview should also retain the other collection when just the regional
# models are rebaked. Use the freshly written PNGs rather than the import cache.
func catalog():
	var cols=11 if metadata.size()>30 else 10 if metadata.size()>27 else 9 if metadata.size()>15 else 5
	var proof=Image.create(cols*224,ceilf(metadata.size()/float(cols))*192,false,Image.FORMAT_RGBA8)
	proof.fill(Color("8ca3ad"))
	var index=0
	for id in range(1,37):
		if str(id) not in metadata:continue
		var path=ProjectSettings.globalize_path(OUT+"icon_%02d.png"%id)
		var shot=Image.load_from_file(path)
		shot.convert(Image.FORMAT_RGBA8)
		shot.resize(224,192,Image.INTERPOLATE_NEAREST)
		proof.blend_rect(shot,Rect2i(0,0,224,192),Vector2i(index%cols*224,floori(index/float(cols))*192))
		index+=1
	proof.save_png(ProjectSettings.globalize_path("res://../review/yao-cast.png"))
