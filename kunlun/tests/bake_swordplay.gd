extends SceneTree
## Battle cels use all 16 weapon bearings. Menu cels have their own view and
## contour density, without asking the game to draw an animated 3D character.
const Rig=preload("res://tests/swordplay_rig.gd")
const DYE=preload("res://shaders/swordplay_cel.gdshader")
const EDGE=preload("res://shaders/sprite_edge.gdshader")
const OUT="res://assets/swordplay/"
const REVIEW="res://../review/"
var rig=Rig.new()
var lens
var composite
var objects={}
var cell:Vector2i
var dirs=16
var base=20.
var foot:int
var top:Vector3
var side:Vector3
var preview=OS.get_cmdline_user_args().has("proof")

func _initialize():call_deferred("run")

func category(key):
	if key.begins_with("arm"):return 1
	if key.begins_with("sash"):return 2
	if key.begins_with("hair"):return 3
	if key.begins_with("skirt"):return 4
	if key=="head":return 5
	if key in ["gripR","gripL","signL","palm","pinch"]:return 6
	if key=="blade":return 7
	if key=="hat":return 8
	if key=="scroll":return 9
	return 0

func setup(width:float,columns:int,slope:float):
	dirs=columns
	base=width
	cell=Vector2i(ceili(base*8.1)*2,ceili(base*8.6)) if dirs==1 else Vector2i(218,186)
	foot=roundi(cell.y*.738)
	lens=SubViewport.new()
	var target=Vector2i(cell.x*dirs,cell.y)
	lens.own_world_3d=true
	lens.transparent_bg=true
	lens.size=target*3
	lens.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(lens)
	var camera=Camera3D.new()
	lens.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=cell.y/base
	camera.look_at_from_position(Vector3(0.,slope,sqrt(1.-slope*slope))*64.,Vector3.ZERO)
	camera.current=true
	side=camera.transform.basis.x
	top=camera.transform.basis.y
	for key in rig.parts:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=rig.parts[key].mesh
		mm.instance_count=dirs
		mm.custom_aabb=AABB(Vector3(-512,-128,-128),Vector3(1024,256,256))
		var node=MultiMeshInstance3D.new()
		lens.add_child(node)
		var dye=ShaderMaterial.new()
		dye.shader=DYE
		dye.set_shader_parameter("part",category(key))
		rig.mats[key]=dye
		node.material_override=dye
		node.multimesh=mm
		objects[key]=mm
	composite=SubViewport.new()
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
	var edge=ShaderMaterial.new()
	edge.shader=EDGE
	panel.material=edge

func frame(clip,f,angle=.0):
	var local=rig.animate(clip,f)
	for i in dirs:
		var yaw=Rig.turn(angle+i*TAU/dirs).scaled(Vector3.ONE*Rig.SCALE)
		var offset=side*((i-(dirs-1)*.5)*cell.x/base)+top*((cell.y*.5-foot)/base)
		var view=Transform3D(yaw,offset)
		for key in objects:objects[key].set_instance_transform(i,view*local[key])
	await RenderingServer.frame_post_draw
	var row=composite.get_texture().get_image()
	row.convert(Image.FORMAT_RGBA8)
	for i in dirs:
		var rect=row.get_region(Rect2i(i*cell.x,0,cell.x,cell.y)).get_used_rect()
		assert(rect.has_area() and Rect2i(1,1,cell.x-2,cell.y-2).encloses(rect),"Hero clipped "+str([clip,f,i,rect]))
	return row

func clear():
	lens.queue_free()
	composite.queue_free()
	objects.clear()
	rig.mats.clear()

func candidates():
	var view=preload("res://scripts/ink_view.gd").new()
	var world=preload("res://scripts/valley.gd").new()
	root.size=Vector2i(1600,900)
	root.add_child(view)
	view.setup(world)
	var stage=view.stage
	view.lens.set_shader_parameter("closeup",true)
	var mat=stage.pigment(stage.CAST,false)
	mat.set_shader_parameter("frame_size",Vector2.ONE)
	stage.garments.append(mat)
	var quad=QuadMesh.new()
	stage.groups.create(stage,"candidate",quad,mat,1)
	var near=dirs==1
	var pos=Vector2(-1.26,-2.68) if near else Vector2.ZERO
	var zoom=15.697 if near else 32.
	var slope=.416 if near else .478
	var size=1.63 if near else 1.
	var at=pos-Vector2(280.,-246./slope)*zoom/1600.
	if not near:
		at=pos+Vector2(.0,1.517)
		view.lens.set_shader_parameter("closeup",false)
	stage.banner=near
	stage.look(at,zoom,slope,world.terrain(pos))
	for q in ["menu","idle"]:
		var sample=await frame(q,.101,-.48)
		if not near:
			var grid=Image.create(cell.x*4,cell.y*4,false,Image.FORMAT_RGBA8)
			grid.fill(Color("8ea6aa"))
			for k in 16:
				grid.blend_rect(sample,Rect2i(k*cell.x,0,cell.x,cell.y),Vector2i(k%4, k/4)*cell)
			grid.resize(cell.x*8,cell.y*8,Image.INTERPOLATE_NEAREST)
			grid.save_png(ProjectSettings.globalize_path(REVIEW+"sword-"+q+"-dirs.png"))
			sample=sample.get_region(Rect2i(0,0,cell.x,cell.y))
			q+="-far"
		var rect=sample.get_used_rect().grow(2)
		var visual=sample.get_region(rect)
		print("Candidate ",q," ",rect," image at ",base," px/m")
		visual.save_png(ProjectSettings.globalize_path(REVIEW+"sword-"+q+"-raw.png"))
		var up=Vector3(.0,stage.root,-stage.slope)
		var uv=Vector2(rect.position)+Vector2(rect.size)*.5
		var shift=Vector2(uv.x-.5*cell.x,foot-uv.y)*size/base
		var origin=world.xyz(pos,.037)+up*shift.y+Vector3.RIGHT*shift.x
		var axis=Basis(Vector3.RIGHT,up,Vector3(0.,stage.slope,stage.root))
		origin+=axis.z*maxf(.0,(rect.end.y-foot)*size/base*1.864)
		quad.size=Vector2(rect.size)*size/base
		mat.set_shader_parameter("sheet",ImageTexture.create_from_image(visual))
		for i in 3:
			stage.begin(1.55,pos,near)
			if not near:
				for k in 8:
					stage.sprite("hound",pos+Vector2.from_angle(.713*k)*(4.783+.081*k),PI+.713*k,"run",k*.113)
			stage.groups.place("candidate",Transform3D(axis,origin),Color(.0,.0,.0,.0))
			stage.mark(pos,Vector2(1.097,.556)*size,.113,.479)
			stage.groups.end()
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(REVIEW+"sword-"+q+".png"))
	view.queue_free()

const BATTLE=[
	[["idle",12],["walk",14],["run",18],["turnL",8],["turnR",8]],
	[["draw",16],["back",16],["break",20],["cast",16],["dash",9],["hurt",6]],
	[["spear",15],["palm",17],["seal",17]],
]
const MENU=[["menu",100]]
const AZIMUTH=-.48
const DENSITY=24.
const CLOSE_DENSITY=96.
const DECK="deck.json"
const SAMPLES=[.0,.17,.249,.387,.491,.59,.731,.921]
var cells={}
var total=0

func metadata(info:Dictionary,key:String,data:Array):
	var offset=0
	for j in data:
		info.clips[j[0]]=[offset,j[1]]
		offset+=j[1]
	info["sheet"]=OUT+key+".webp"
	info["dir"]=dirs
	info["rows"]=offset
	info["density"]=base
	info["pivot"]=[cell.x/2,foot]

# Rows of similar height share a shelf. Keep one blank pixel between each
# cut-out and the neighbouring image for the edge-light texture lookups.
func pack(items:Array,meta:Dictionary):
	items.sort_custom(func(a,b):
		if a.h!=b.h:return a.h>b.h
		if a.w!=b.w:return a.w>b.w
		return a.index<b.index)
	var atlas_size=Vector2i(4097,4097)
	var best=0
	for width in range(1024,4097,32):
		var x=0
		var y=0
		var height=0
		var w=0
		for it in items:
			if x+it.w>width:
				x=0
				y+=height
				height=0
			height=maxi(height,it.h)
			x+=it.w
			w=maxi(w,x)
		if y+height>4096 or w*(y+height)>=atlas_size.x*atlas_size.y:continue
		atlas_size=Vector2i(w,y+height)
		best=width
	assert(best)
	var image=Image.create(atlas_size.x,atlas_size.y,false,Image.FORMAT_RGBA8)
	var data=PackedByteArray()
	data.resize(12*items.size())
	var x=0
	var y=0
	var height=0
	for it in items:
		if x+it.w>best:
			x=0
			y+=height
			height=0
		height=maxi(height,it.h)
		var pos=Vector2i(x,y)
		image.blit_rect(it.image,Rect2i(0,0,it.w,it.h),pos)
		var source=Rect2i(pos,Vector2i(it.w,it.h))
		assert(image.get_region(source).get_data()==it.image.get_data())
		var offset=it.index*12
		for n in [x,y,it.w,it.h,it.dx,it.dy]:
			data.encode_u16(offset,n)
			offset+=2
		x+=it.w
	meta["regions"]=Marshalls.raw_to_base64(data)
	return image

func render(label:String,clips:Array):
	var info={"clips":{}}
	metadata(info,label,clips)
	var bounds=Rect2i(cell.x/2,foot,1,1)
	var entries=[]
	var contacts=PackedByteArray()
	var tile=Vector2i(604,388) if dirs==1 else Vector2i(192,162)
	var grid=Image.create(tile.x*(4 if dirs==1 else SAMPLES.size()),tile.y*(5 if dirs==1 else clips.size()),false,Image.FORMAT_RGBA8)
	grid.fill(Color("7f9ba1"))
	for row in clips.size():
		var clip=clips[row][0]
		var n=clips[row][1]
		rig.reach_max=.0
		for i in n:
			var f=float(i)/(n if clip in Rig.LOOP else n-1)
			var im=await frame(clip,f,AZIMUTH if dirs==1 else .0)
			for foot_key in Rig.FEET:
				var pad=rig.contact[foot_key]
				var at=Vector2(pad[0],pad[1]).rotated(AZIMUTH if dirs==1 else .0)*Rig.SCALE
				for value in [at.x,at.y,pad[2]+(AZIMUTH if dirs==1 else .0),pad[3]]:
					var n8=roundi(value*100.)+128
					assert(n8>=0 and n8<=255)
					contacts.append(n8)
			for k in dirs:
				var local=im.get_region(Rect2i(k*cell.x,0,cell.x,cell.y))
				var rect=local.get_used_rect().grow(1)
				assert(Rect2i(Vector2i.ZERO,cell).encloses(rect))
				bounds=bounds.merge(rect)
				entries.append({"image":local.get_region(rect),"dx":rect.position.x,"dy":rect.position.y,
					"index":entries.size(),"w":rect.size.x,"h":rect.size.y})
				if dirs==1:
					for slot in 20:
						if floori(slot*n/20.)==i:
							var crop=Rect2i(Vector2i(cell.x/2-273,foot-323),tile)
							grid.blend_rect(local,crop,Vector2i(slot%4,slot/4)*tile)
				elif k==0:
					for slot in SAMPLES.size():
						if roundi(SAMPLES[slot]*(n-1))==i:
							var crop=Rect2i(Vector2i(cell.x/2-96,foot-121),tile)
							grid.blend_rect(local,crop,Vector2i(slot,row)*tile)
		print("Prepared ",clip," ",n," × ",dirs,", max reach ",snapped(rig.reach_max,.001))
	if dirs>1:grid.resize(grid.get_width()*2,grid.get_height()*2,Image.INTERPOLATE_NEAREST)
	grid.save_png(ProjectSettings.globalize_path(REVIEW+"sword-"+label+"-moves.png"))
	var atlas=pack(entries,info)
	var err=atlas.save_webp(info.sheet,false)
	assert(err==OK)
	var decoded=Image.new()
	var result=decoded.load_webp_from_buffer(FileAccess.get_file_as_bytes(info.sheet))
	assert(result==OK and decoded.get_data()==atlas.get_data())
	info["contacts"]=Marshalls.raw_to_base64(contacts)
	total+=entries.size()
	cells[label]=info
	var delta=Vector2(bounds.position-Vector2i(cell.x/2,foot))/base
	print("Packed ",label," ",atlas.get_size()," projected extents ",delta," to ",delta+Vector2(bounds.size)/base)

func run():
	if preview:
		setup(CLOSE_DENSITY,1,.416)
		await candidates()
		clear()
		await process_frame
		setup(DENSITY,16,.478)
		await candidates()
		clear()
		await process_frame
		print("PASS previews")
	else:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
		setup(DENSITY,16,.478)
		for i in BATTLE.size():await render("silk"+str(i),BATTLE[i])
		clear()
		await process_frame
		setup(CLOSE_DENSITY,1,.416)
		await render("silk_moon",MENU)
		clear()
		await process_frame
		var file=FileAccess.open(OUT+DECK,FileAccess.WRITE)
		file.store_string(JSON.stringify(cells))
		file.close()
		assert(rig.grip_error<.00001 and rig.ground_error<.00001)
		print("Baked ",total," poses / max grip offset ",rig.grip_error," / sole offset ",rig.ground_error)
	quit()
